import CoreBluetooth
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
@Observable
@MainActor
final class BluetoothHeartRateMonitor: NSObject {
    static let shared = BluetoothHeartRateMonitor(hub: .shared)

    enum State: Equatable {
        case off
        case unauthorized
        case idle
        case scanning
        case connecting(String)
        case streaming(String)
        case waitingForBand(String)
    }

    struct Device: Identifiable, Equatable {
        let id: UUID
        let name: String
        var rssi: Int
    }

    private(set) var state: State = .idle
    private(set) var discovered: [Device] = []

    static let heartRateService = CBUUID(string: "180D")
    static let measurementCharacteristic = CBUUID(string: "2A37")
    private static let savedDeviceKey = "live.bluetoothDeviceID"
    private static let savedNameKey = "live.bluetoothDeviceName"
    private static let restoreID = "com.hirschengineering.stoke.heartrate"

    private let hub: LiveHeartRateHub
    private let defaults: UserDefaults
    private var central: CBCentralManager?
    private var peripheral: CBPeripheral?
    private var peripheralsByID: [UUID: CBPeripheral] = [:]
    private var wantsScan = false
    /// Set when the player ends a session, so a disconnect isn't treated as the band wandering out of range.
    private var paused = false

    init(hub: LiveHeartRateHub, defaults: UserDefaults = .standard) {
        self.hub = hub
        self.defaults = defaults
        super.init()
    }

    var savedDeviceName: String? { defaults.string(forKey: Self.savedNameKey) }
    var hasSavedDevice: Bool { defaults.string(forKey: Self.savedDeviceKey) != nil }

    /// Reconnects a remembered band at launch. Never shows the Bluetooth permission prompt for a first-time user.
    func resumeIfRemembered() {
        guard hasSavedDevice else { return }
        ensureCentral()
    }

    func startScanning() {
        // The first call creates the manager, which isn't powered on yet; the state callback finishes the job.
        wantsScan = true
        ensureCentral()
        guard let central, central.state == .poweredOn else { return }
        wantsScan = false
        discovered = []
        // Bands already paired to this phone (or connected to another app) don't advertise, so list those too.
        for connected in central.retrieveConnectedPeripherals(withServices: [Self.heartRateService]) {
            remember(connected, rssi: 0)
        }
        central.scanForPeripherals(withServices: [Self.heartRateService], options: nil)
        state = .scanning
    }

    func stopScanning() {
        wantsScan = false
        central?.stopScan()
        if state == .scanning { state = .idle }
    }

    func connect(_ device: Device) {
        guard let central, let target = peripheralsByID[device.id] else { return }
        central.stopScan()
        paused = false
        defaults.set(device.id.uuidString, forKey: Self.savedDeviceKey)
        defaults.set(device.name, forKey: Self.savedNameKey)
        attach(target, using: central)
    }

    /// Ends streaming without forgetting the band. It reconnects on the next launch or `reconnect()`.
    func disconnect() {
        paused = true
        if let peripheral { central?.cancelPeripheralConnection(peripheral) }
        central?.stopScan()
        state = .idle
    }

    func reconnect() {
        paused = false
        ensureCentral()
        guard let central, central.state == .poweredOn else { return }
        reconnectSaved(central)
    }

    var isStreaming: Bool {
        if case .streaming = state { return true }
        return false
    }

    func forget() {
        if let peripheral { central?.cancelPeripheralConnection(peripheral) }
        peripheral = nil
        defaults.removeObject(forKey: Self.savedDeviceKey)
        defaults.removeObject(forKey: Self.savedNameKey)
        state = .idle
        hub.endSession()
    }

    // MARK: - Private

    private func ensureCentral() {
        guard central == nil else { return }
        central = CBCentralManager(
            delegate: self,
            queue: nil,
            options: [CBCentralManagerOptionRestoreIdentifierKey: Self.restoreID]
        )
    }

    private func remember(_ found: CBPeripheral, rssi: Int) {
        peripheralsByID[found.identifier] = found
        let name = found.name ?? "Heart-rate band"
        if let index = discovered.firstIndex(where: { $0.id == found.identifier }) {
            discovered[index].rssi = rssi
        } else {
            discovered.append(Device(id: found.identifier, name: name, rssi: rssi))
        }
    }

    private func attach(_ target: CBPeripheral, using central: CBCentralManager) {
        peripheral = target
        target.delegate = self
        state = .connecting(target.name ?? savedDeviceName ?? "Band")
        // A pending connect never times out: iOS completes it whenever the band is back in range.
        central.connect(target, options: nil)
    }

    private func reconnectSaved(_ central: CBCentralManager) {
        guard let raw = defaults.string(forKey: Self.savedDeviceKey), let id = UUID(uuidString: raw) else {
            state = .idle
            return
        }
        if let known = central.retrievePeripherals(withIdentifiers: [id]).first {
            attach(known, using: central)
        } else {
            state = .waitingForBand(savedDeviceName ?? "Band")
            central.scanForPeripherals(withServices: [Self.heartRateService], options: nil)
        }
    }

    private func handleStateChange(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            if let peripheral, peripheral.state == .connected {
                peripheral.discoverServices([Self.heartRateService])
            } else if wantsScan {
                startScanning()
            } else if hasSavedDevice {
                reconnectSaved(central)
            } else if state == .scanning || state == .idle || state == .off {
                state = .idle
            }
        case .unauthorized:
            state = .unauthorized
        case .unknown, .resetting:
            // Still starting up; the next callback says where things stand.
            break
        case .poweredOff, .unsupported:
            state = .off
        @unknown default:
            state = .off
        }
    }
}

extension BluetoothHeartRateMonitor: CBCentralManagerDelegate, CBPeripheralDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated { handleStateChange(central) }
    }

    nonisolated func centralManager(_ central: CBCentralManager, willRestoreState dict: [String: Any]) {
        MainActor.assumeIsolated {
            if let restored = (dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral])?.first {
                peripheral = restored
                restored.delegate = self
            }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        MainActor.assumeIsolated {
            remember(peripheral, rssi: RSSI.intValue)
            if case .waitingForBand = state, peripheral.identifier.uuidString == defaults.string(forKey: Self.savedDeviceKey) {
                central.stopScan()
                attach(peripheral, using: central)
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        MainActor.assumeIsolated {
            state = .connecting(peripheral.name ?? savedDeviceName ?? "Band")
            peripheral.discoverServices([Self.heartRateService])
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        MainActor.assumeIsolated {
            state = .waitingForBand(peripheral.name ?? savedDeviceName ?? "Band")
            central.connect(peripheral, options: nil)
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        MainActor.assumeIsolated {
            guard !paused, hasSavedDevice, peripheral.identifier == self.peripheral?.identifier else { return }
            // Usually a short dropout. The session keeps its time and points, and ends by itself if the band stays away.
            state = .waitingForBand(peripheral.name ?? savedDeviceName ?? "Band")
            central.connect(peripheral, options: nil)
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        MainActor.assumeIsolated {
            for service in peripheral.services ?? [] where service.uuid == Self.heartRateService {
                peripheral.discoverCharacteristics([Self.measurementCharacteristic], for: service)
            }
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        MainActor.assumeIsolated {
            for characteristic in service.characteristics ?? [] where characteristic.uuid == Self.measurementCharacteristic {
                peripheral.setNotifyValue(true, for: characteristic)
            }
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        let value = characteristic.value
        MainActor.assumeIsolated {
            guard !paused, let value, let bpm = HeartRateMeasurement.bpm(from: value) else { return }
            let name = peripheral.name ?? savedDeviceName ?? "Band"
            state = .streaming(name)
            hub.ingest(bpm: bpm, at: Date(), source: .bluetooth(name: name))
        }
    }
}
