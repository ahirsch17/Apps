import CoreBluetooth
import Foundation

enum BandRadioEvent: Equatable {
    enum Power { case on, off, unauthorized }
    case power(Power)
    /// iOS relaunched the app for a band it was already connected or connecting to.
    case restored(UUID, connected: Bool)
    case found(UUID, name: String?, rssi: Int)
    case connected(UUID)
    case failed(UUID)
    case disconnected(UUID)
    /// Connected, but there's no heart rate to listen to.
    case noHeartRate(UUID)
    case measurement(UUID, Data)
}

/// The Bluetooth radio, cut down to what a heart-rate band needs.
@MainActor
protocol BandRadio: AnyObject {
    var onEvent: ((BandRadioEvent) -> Void)? { get set }
    var isReady: Bool { get }
    /// Starts Bluetooth, which asks for permission the first time. A `.power` event follows.
    func powerUp()
    /// Heart-rate bands connected to this phone already, by any app.
    func connectedBands() -> [(id: UUID, name: String?)]
    func canReach(_ id: UUID) -> Bool
    func scan()
    func stopScan()
    func connect(_ id: UUID)
    func cancel(_ id: UUID)
    /// Asks a connected band for its heart rate.
    func listen(_ id: UUID)
}

/// Passes things along to CoreBluetooth and back. Anything worth deciding belongs in `BluetoothHeartRateMonitor`.
@MainActor
final class CoreBluetoothRadio: NSObject, BandRadio {
    var onEvent: ((BandRadioEvent) -> Void)?

    private static let heartRateService = CBUUID(string: "180D")
    private static let measurementCharacteristic = CBUUID(string: "2A37")
    private static let restoreID = "com.hirschengineering.stoke.heartrate"

    private var central: CBCentralManager?
    private var peripherals: [UUID: CBPeripheral] = [:]

    var isReady: Bool { central?.state == .poweredOn }

    func powerUp() {
        guard central == nil else { return }
        central = CBCentralManager(delegate: self, queue: nil, options: [CBCentralManagerOptionRestoreIdentifierKey: Self.restoreID])
    }

    func connectedBands() -> [(id: UUID, name: String?)] {
        (central?.retrieveConnectedPeripherals(withServices: [Self.heartRateService]) ?? []).map {
            keep($0)
            return ($0.identifier, $0.name)
        }
    }

    func canReach(_ id: UUID) -> Bool {
        if peripherals[id] != nil { return true }
        guard let known = central?.retrievePeripherals(withIdentifiers: [id]).first else { return false }
        keep(known)
        return true
    }

    func scan() { central?.scanForPeripherals(withServices: [Self.heartRateService], options: nil) }
    func stopScan() { central?.stopScan() }
    func connect(_ id: UUID) { peripherals[id].map { central?.connect($0, options: nil) } }
    func cancel(_ id: UUID) { peripherals[id].map { central?.cancelPeripheralConnection($0) } }
    func listen(_ id: UUID) {
        guard let peripheral = peripherals[id], peripheral.state == .connected else { return }
        peripheral.discoverServices([Self.heartRateService])
    }

    private func keep(_ peripheral: CBPeripheral) {
        peripherals[peripheral.identifier] = peripheral
        peripheral.delegate = self
    }
}

extension CoreBluetoothRadio: CBCentralManagerDelegate, CBPeripheralDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            switch central.state {
            case .poweredOn: onEvent?(.power(.on))
            case .unauthorized: onEvent?(.power(.unauthorized))
            case .unknown, .resetting: break // Still starting up; the next callback says where things stand.
            default: onEvent?(.power(.off))
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, willRestoreState dict: [String: Any]) {
        MainActor.assumeIsolated {
            for peripheral in dict[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral] ?? [] {
                keep(peripheral)
                onEvent?(.restored(peripheral.identifier, connected: peripheral.state == .connected))
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        MainActor.assumeIsolated {
            keep(peripheral)
            let name = peripheral.name ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String
            onEvent?(.found(peripheral.identifier, name: name, rssi: RSSI.intValue))
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        MainActor.assumeIsolated { onEvent?(.connected(peripheral.identifier)) }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        MainActor.assumeIsolated { onEvent?(.failed(peripheral.identifier)) }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        MainActor.assumeIsolated { onEvent?(.disconnected(peripheral.identifier)) }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        MainActor.assumeIsolated {
            guard let service = peripheral.services?.first(where: { $0.uuid == Self.heartRateService }) else {
                onEvent?(.noHeartRate(peripheral.identifier))
                return
            }
            peripheral.discoverCharacteristics([Self.measurementCharacteristic], for: service)
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        MainActor.assumeIsolated {
            guard let characteristic = service.characteristics?.first(where: { $0.uuid == Self.measurementCharacteristic }) else {
                onEvent?(.noHeartRate(peripheral.identifier))
                return
            }
            peripheral.setNotifyValue(true, for: characteristic)
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        guard error != nil else { return }
        MainActor.assumeIsolated { onEvent?(.noHeartRate(peripheral.identifier)) }
    }

    /// Turning broadcast on or off while connected adds or removes the heart-rate service.
    nonisolated func peripheral(_ peripheral: CBPeripheral, didModifyServices invalidatedServices: [CBService]) {
        MainActor.assumeIsolated { listen(peripheral.identifier) }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard error == nil, let value = characteristic.value else { return }
        MainActor.assumeIsolated { onEvent?(.measurement(peripheral.identifier, value)) }
    }
}
