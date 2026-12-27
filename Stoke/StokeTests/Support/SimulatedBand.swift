import Foundation
@testable import Stoke

/// A Garmin, Whoop, Polar or the like, with everything that goes wrong with one.
final class SimBand {
    let id = UUID()
    let name: String
    var inRange = true
    var broadcasting = true
    var skin = true
    var bpm = 135
    /// Accepts the connection and drops it straight away.
    var hangsUp = false

    init(_ name: String) { self.name = name }

    var packet: Data { Data([skin ? 0b110 : 0b100, UInt8(bpm)]) }
}

/// The phone's Bluetooth. Like the real one, answers come later, never from inside the call that asked.
@MainActor
final class SimRadio: BandRadio {
    var onEvent: ((BandRadioEvent) -> Void)?
    var bands: [SimBand] = []
    /// Bands iOS remembers, so it can connect without looking for them.
    var remembered: Set<UUID> = []
    /// What iOS hands back when it relaunches the app.
    var restoring: [(id: UUID, connected: Bool)] = []

    private(set) var power: BandRadioEvent.Power = .on
    private(set) var started = false
    private(set) var connected: Set<UUID> = []
    private(set) var pending: Set<UUID> = []
    private(set) var isScanning = false
    private(set) var connectCalls = 0
    /// Things asked of Bluetooth while it was off. iOS ignores them, so each one is a request that got lost.
    private(set) var ignoredCalls: [String] = []

    private var listening: Set<UUID> = []
    private var reported: Set<UUID> = []
    private var queue: [BandRadioEvent] = []

    var isReady: Bool { started && power == .on }

    init(_ bands: [SimBand] = []) { self.bands = bands }

    private func band(_ id: UUID) -> SimBand? { bands.first { $0.id == id } }
    private func ready(_ call: String) -> Bool {
        if !isReady { ignoredCalls.append(call) }
        return isReady
    }

    func setPower(_ new: BandRadioEvent.Power) {
        guard new != power else { return }
        if new != .on {
            // iOS says so for some connections and not for others.
            if let one = connected.first { queue.append(.disconnected(one)) }
            connected = []; pending = []; listening = []; isScanning = false
        }
        power = new
        if started { queue.append(.power(new)) }
    }

    func powerUp() {
        guard !started else { return }
        started = true
        for item in restoring {
            if item.connected { connected.insert(item.id) } else { pending.insert(item.id) }
            queue.append(.restored(item.id, connected: item.connected))
        }
        queue.append(.power(power))
    }

    func connectedBands() -> [(id: UUID, name: String?)] {
        connected.compactMap(band).filter(\.broadcasting).map { ($0.id, $0.name) }
    }

    func canReach(_ id: UUID) -> Bool { remembered.contains(id) }
    func scan() { if ready("scan"), !isScanning { isScanning = true; reported = [] } }
    func stopScan() { if ready("stopScan") { isScanning = false } }
    func connect(_ id: UUID) { if ready("connect") { connectCalls += 1; pending.insert(id) } }

    func cancel(_ id: UUID) {
        guard isReady else { return }
        pending.remove(id)
        listening.remove(id)
        if connected.remove(id) != nil { queue.append(.disconnected(id)) }
    }

    func listen(_ id: UUID) {
        guard ready("listen"), connected.contains(id) else { return }
        if band(id)?.broadcasting == true { listening.insert(id) } else { queue.append(.noHeartRate(id)) }
    }

    /// One second passes.
    func step() {
        let events = queue
        queue = []
        for event in events { onEvent?(event) }
        guard isReady else { return }
        if isScanning {
            for band in bands where band.inRange && band.broadcasting && !reported.contains(band.id) && !connected.contains(band.id) {
                reported.insert(band.id)
                remembered.insert(band.id)
                onEvent?(.found(band.id, name: band.name, rssi: -50))
            }
        }
        for id in connected where band(id)?.inRange != true {
            connected.remove(id); listening.remove(id)
            queue.append(.disconnected(id))
        }
        for id in pending where band(id)?.inRange == true {
            pending.remove(id)
            queue.append(.connected(id))
            if band(id)?.hangsUp == true { queue.append(.disconnected(id)) } else { connected.insert(id) }
        }
        for id in listening {
            guard let band = band(id), band.broadcasting else { listening.remove(id); continue }
            onEvent?(.measurement(id, band.packet))
        }
    }
}

/// A phone with the real `BluetoothHeartRateMonitor` and `LiveHeartRateHub`, and time that only moves when told to.
@MainActor
final class BandWorld {
    private(set) var now = Cal.date(2026, 1, 7, hour: 9)
    let suiteName = "stoke.tests.band.\(UUID().uuidString)"
    let defaults: UserDefaults
    let storeURL = FileManager.default.temporaryDirectory.appendingPathComponent("stoke.band.\(UUID().uuidString).json")
    private(set) var radio: SimRadio
    private(set) var hub: LiveHeartRateHub!
    private(set) var monitor: BluetoothHeartRateMonitor!
    private var timers: [(due: Date, work: @MainActor () -> Void)] = []
    var effortBpm = 100.0

    init(_ bands: SimBand...) {
        defaults = UserDefaults(suiteName: suiteName)!
        radio = SimRadio(bands)
        start()
    }

    private func start() {
        hub = LiveHeartRateHub(storeURL: storeURL, clock: { [unowned self] in now })
        hub.effortBpm = effortBpm
        monitor = BluetoothHeartRateMonitor(
            hub: hub, radio: radio, defaults: defaults,
            clock: { [unowned self] in now },
            after: { [unowned self] seconds, work in timers.append((now.addingTimeInterval(seconds), work)) }
        )
    }

    /// Killed and opened again. `restoring` is what iOS hands back for Bluetooth.
    func relaunch(restoring: [(id: UUID, connected: Bool)] = []) {
        hub.persist()
        timers = []
        let next = SimRadio(radio.bands)
        next.remembered = radio.remembered
        next.restoring = restoring
        radio = next
        start()
        monitor.resumeIfRemembered()
    }

    func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: storeURL)
    }

    /// Seconds go by. The app checks for finished sessions about once a second while one is running, as it does for real.
    func pass(_ seconds: Int) {
        for _ in 0..<seconds {
            now = now.addingTimeInterval(1)
            let due = timers.filter { $0.due <= now }
            timers.removeAll { $0.due <= now }
            for timer in due { timer.work() }
            radio.step()
            hub.endSessionIfAbandoned()
        }
    }

    /// Time with the app closed or suspended: nothing runs.
    func skip(_ seconds: TimeInterval) { now = now.addingTimeInterval(seconds) }

    /// Opens the picker, taps the band, and waits for it to stream.
    func pair(_ band: SimBand) {
        monitor.startScanning()
        pass(3)
        if let found = monitor.discovered.first(where: { $0.id == band.id }) { monitor.connect(found) }
        monitor.stopScanning()
        pass(5)
    }
}
