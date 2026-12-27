import Foundation
import Observation

/// The standard Bluetooth Heart Rate Measurement format (GATT 0x2A37). Pure so it can be tested without a radio.
enum HeartRateMeasurement {
    /// Beats per minute, or nil when the packet is malformed or the band reports it has lost skin contact.
    static func bpm(from data: Data) -> Double? {
        let bytes = [UInt8](data)
        guard bytes.count >= 2 else { return nil }
        let flags = bytes[0]
        let contactSupported = flags & 0b100 != 0
        let contactDetected = flags & 0b010 != 0
        if contactSupported && !contactDetected { return nil }
        let value: Int
        if flags & 0b1 == 0 {
            value = Int(bytes[1])
        } else {
            guard bytes.count >= 3 else { return nil }
            value = Int(bytes[1]) | Int(bytes[2]) << 8
        }
        return value > 0 ? Double(value) : nil
    }
}

/// Live heart rate from any band that broadcasts the standard Bluetooth heart-rate service: Garmin watches and
/// straps (Broadcast Heart Rate), Whoop (Heart Rate Broadcast), Polar, Wahoo, Coros, and most chest straps.
/// Remembers the band and reconnects by itself whenever it comes back in range.
///
/// All the decisions are here and none of the radio, which is behind `BandRadio`, so tests can play a band that drops
/// out, goes quiet or refuses to connect.
@Observable
@MainActor
final class BluetoothHeartRateMonitor {
    static let shared = BluetoothHeartRateMonitor(hub: .shared, radio: CoreBluetoothRadio())

    enum State: Equatable {
        case off
        case unauthorized
        case idle
        case connecting(String)
        case streaming(String)
        case waitingForBand(String)
        /// Connected, but it isn't sending heart rate: broadcast is off, or was turned off.
        case notBroadcasting(String)
        /// Sending, but it says it isn't touching skin.
        case noContact(String)
    }

    struct Device: Identifiable, Equatable {
        let id: UUID
        let name: String
        var rssi: Int
    }

    private(set) var state: State = .idle
    private(set) var discovered: [Device] = []
    /// The picker is open and looking for bands.
    private(set) var isPicking = false

    private static let savedDeviceKey = "live.bluetoothDeviceID"
    private static let savedNameKey = "live.bluetoothDeviceName"
    private static let endedKey = "live.bluetoothEndedAt"

    /// A connected band that sends nothing for this long isn't broadcasting.
    static let quietLimit: TimeInterval = 15
    /// Ending a workout means it, even if the app is reopened on the walk home.
    static let staysEndedFor: TimeInterval = 60 * 60
    static let longestRetryWait: TimeInterval = 30

    @ObservationIgnored private let hub: LiveHeartRateHub
    @ObservationIgnored private let radio: any BandRadio
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let clock: () -> Date
    @ObservationIgnored private let after: (TimeInterval, @escaping @MainActor () -> Void) -> Void

    /// The band we want. Anything arriving from another one is ignored.
    @ObservationIgnored private var target: UUID?
    @ObservationIgnored private var isConnected = false
    /// The saved band isn't known to iOS any more, so it has to be found by looking.
    @ObservationIgnored private var searchingForTarget = false
    /// Bands iOS brought back that nobody wants. They can only be let go once Bluetooth is on.
    @ObservationIgnored private var strays: Set<UUID> = []
    /// Set when the player ends a session, so a disconnect isn't treated as the band wandering out of range.
    @ObservationIgnored private var paused = false
    @ObservationIgnored private var lastPacket: Date?
    /// Connections in a row that ended without a single reading. Each one waits longer before the next.
    @ObservationIgnored private var fruitlessTries = 0
    /// Changes with every connection, so a timer set for an earlier one does nothing.
    @ObservationIgnored private var attempt = 0

    init(
        hub: LiveHeartRateHub,
        radio: any BandRadio,
        defaults: UserDefaults = .standard,
        clock: @escaping () -> Date = { Date() },
        after: @escaping (TimeInterval, @escaping @MainActor () -> Void) -> Void = { seconds, work in
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(seconds))
                work()
            }
        }
    ) {
        self.hub = hub
        self.radio = radio
        self.defaults = defaults
        self.clock = clock
        self.after = after
        radio.onEvent = { [weak self] in self?.handle($0) }
    }

    var savedDeviceName: String? { defaults.string(forKey: Self.savedNameKey) }
    var hasSavedDevice: Bool { savedID != nil }
    private var savedID: UUID? { defaults.string(forKey: Self.savedDeviceKey).flatMap(UUID.init(uuidString:)) }
    private var bandName: String { savedDeviceName ?? "Band" }

    var isStreaming: Bool {
        if case .streaming = state { return true }
        return false
    }

    // MARK: - What the app asks for

    /// Reconnects a remembered band at launch. Never shows the Bluetooth permission prompt for a first-time user.
    func resumeIfRemembered() {
        guard hasSavedDevice else { return }
        if let ended = defaults.object(forKey: Self.endedKey) as? Date, clock() >= ended, clock().timeIntervalSince(ended) < Self.staysEndedFor {
            paused = true
            return
        }
        radio.powerUp()
        if radio.isReady { reconnectSaved() }
    }

    func startScanning() {
        // The first call creates the manager, which isn't powered on yet; the power event finishes the job.
        isPicking = true
        discovered = []
        radio.powerUp()
        lookAfresh()
        lookForBands()
    }

    func stopScanning() {
        isPicking = false
        updateScan()
    }

    func connect(_ device: Device) {
        defaults.set(device.id.uuidString, forKey: Self.savedDeviceKey)
        defaults.set(device.name, forKey: Self.savedNameKey)
        isPicking = false
        begin()
        attach(device.id)
    }

    func reconnect() {
        begin()
        radio.powerUp()
        guard radio.isReady, !isStreaming else { return }
        // Still connected, only silent: ask again rather than start over.
        if isConnected, let target, target == savedID { didConnect(target) } else { reconnectSaved() }
    }

    /// Ends streaming without forgetting the band. It reconnects with `reconnect()`, or at a launch an hour or more on.
    func disconnect() {
        paused = true
        if hasSavedDevice { defaults.set(clock(), forKey: Self.endedKey) }
        letGo()
        if state != .off, state != .unauthorized { state = .idle }
    }

    func forget() {
        letGo()
        defaults.removeObject(forKey: Self.savedDeviceKey)
        defaults.removeObject(forKey: Self.savedNameKey)
        defaults.removeObject(forKey: Self.endedKey)
        if state != .off, state != .unauthorized { state = .idle }
        // A session the Watch is running has nothing to do with this band.
        if case .bluetooth = hub.latest?.source { hub.endSession() }
    }

    // MARK: - Connecting

    private func begin() {
        paused = false
        fruitlessTries = 0
        defaults.removeObject(forKey: Self.endedKey)
        hub.expectBand()
    }

    private func attach(_ id: UUID) {
        if let target, target != id { radio.cancel(target) }
        attempt += 1
        target = id
        isConnected = false
        lastPacket = nil
        guard radio.isReady else { return } // The power event picks it up.
        searchingForTarget = !radio.canReach(id)
        state = searchingForTarget ? .waitingForBand(bandName) : .connecting(bandName)
        if searchingForTarget { lookAfresh() }
        updateScan()
        // A pending connect never times out: iOS completes it whenever the band is back in range.
        if !searchingForTarget { radio.connect(id) }
    }

    private func reconnectSaved() {
        guard let id = savedID else { state = .idle; return }
        attach(id)
    }

    private func letGo() {
        attempt += 1
        if let target { radio.cancel(target) }
        target = nil
        isConnected = false
        searchingForTarget = false
        lastPacket = nil
        updateScan()
    }

    private func lookForBands() {
        guard isPicking, radio.isReady else { return }
        // Bands already paired to this phone (or connected to another app) don't advertise, so list those too.
        for peer in radio.connectedBands() { remember(peer.id, name: peer.name, rssi: 0) }
        updateScan()
    }

    /// A scan reports each band once, so one already under way may have nothing left to say about the band we're after.
    private func lookAfresh() {
        if radio.isReady { radio.stopScan() }
    }

    /// One scan serves both the picker and the search for a saved band, and stops when neither needs it.
    private func updateScan() {
        guard radio.isReady else { return }
        if isPicking || searchingForTarget { radio.scan() } else { radio.stopScan() }
    }

    private func remember(_ id: UUID, name: String?, rssi: Int) {
        if let index = discovered.firstIndex(where: { $0.id == id }) {
            // The name often arrives a moment after the band does.
            discovered[index] = Device(id: id, name: name ?? discovered[index].name, rssi: rssi)
        } else {
            discovered.append(Device(id: id, name: name ?? "Heart-rate band", rssi: rssi))
        }
    }

    private func isCurrent(_ id: UUID) -> Bool { !paused && id == target }

    private func connectAgain(_ id: UUID) {
        isConnected = false
        attempt += 1
        guard radio.isReady else { return } // Bluetooth went off. The power event picks it up.
        state = .waitingForBand(bandName)
        // Usually a short dropout, so straight back. A band that keeps hanging up gets asked less and less often.
        guard fruitlessTries > 1 else { radio.connect(id); return }
        let current = attempt
        after(min(pow(2, Double(fruitlessTries - 1)), Self.longestRetryWait)) { [weak self] in
            guard let self, self.attempt == current, self.isCurrent(id), !self.isConnected, self.radio.isReady else { return }
            self.radio.connect(id)
        }
    }

    /// Being connected isn't the same as sending: Garmin and Whoop stay connected with broadcast turned off.
    private func watchForQuiet(_ id: UUID) {
        let current = attempt
        after(Self.quietLimit) { [weak self] in
            guard let self, self.attempt == current, self.isCurrent(id), self.isConnected, self.radio.isReady else { return }
            if self.lastPacket.map({ self.clock().timeIntervalSince($0) >= Self.quietLimit }) ?? true {
                self.state = .notBroadcasting(self.bandName)
                self.radio.listen(id)
            }
            self.watchForQuiet(id)
        }
    }

    // MARK: - What the radio reports

    private func handle(_ event: BandRadioEvent) {
        switch event {
        case .power(.on):
            for id in strays where id != target { radio.cancel(id) }
            strays = []
            if isConnected, let target { didConnect(target) }
            else if !paused, hasSavedDevice { reconnectSaved() }
            else if state == .off || state == .unauthorized { state = .idle }
            lookForBands()
        case .power(let power):
            // Every connection is gone, and iOS doesn't always say so for each.
            attempt += 1
            isConnected = false
            lastPacket = nil
            state = power == .unauthorized ? .unauthorized : .off
        case .restored(let id, let connected):
            guard !paused, id == savedID else { strays.insert(id); return }
            // Bluetooth isn't up yet. The power event that follows carries on from here.
            target = id
            isConnected = connected
        case .found(let id, let name, let rssi):
            if isPicking { remember(id, name: name, rssi: rssi) }
            guard searchingForTarget, isCurrent(id) else { return }
            searchingForTarget = false
            state = .connecting(bandName)
            updateScan()
            radio.connect(id)
        case .connected(let id):
            guard isCurrent(id) else { radio.cancel(id); return }
            didConnect(id)
        case .failed(let id):
            guard isCurrent(id) else { return }
            fruitlessTries = max(fruitlessTries, 1) + 1
            connectAgain(id)
        case .disconnected(let id):
            guard isCurrent(id) else { return }
            fruitlessTries = lastPacket == nil ? fruitlessTries + 1 : 0
            lastPacket = nil
            connectAgain(id)
        case .noHeartRate(let id):
            guard isCurrent(id), isConnected else { return }
            state = .notBroadcasting(bandName) // Asked again by `watchForQuiet`.
        case .measurement(let id, let data):
            guard isCurrent(id) else { return }
            lastPacket = clock()
            guard let bpm = HeartRateMeasurement.bpm(from: data) else {
                state = .noContact(bandName)
                return
            }
            state = .streaming(bandName)
            hub.ingest(bpm: bpm, at: clock(), source: .bluetooth(name: bandName))
        }
    }

    private func didConnect(_ id: UUID) {
        guard radio.isReady else { return } // Bluetooth went off as it connected.
        attempt += 1
        isConnected = true
        lastPacket = nil
        state = .connecting(bandName)
        radio.listen(id)
        watchForQuiet(id)
    }
}
