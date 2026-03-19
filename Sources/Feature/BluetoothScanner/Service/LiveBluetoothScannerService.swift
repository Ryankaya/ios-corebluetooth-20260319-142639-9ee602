import CoreBluetooth
import Foundation

final class LiveBluetoothScannerService: NSObject, BluetoothScanningServicing {
    var stateDidChange: ((BluetoothAuthorizationState) -> Void)?
    var discoveriesDidChange: (([BluetoothPeripheral]) -> Void)?
    var errorDidOccur: ((String) -> Void)?

    private lazy var centralManager: CBCentralManager = {
        CBCentralManager(
            delegate: self,
            queue: queue,
            options: [CBCentralManagerOptionShowPowerAlertKey: true]
        )
    }()

    private let queue = DispatchQueue(label: "com.ryankaya.beaconscout.bluetooth")
    private var discoveredPeripherals: [UUID: BluetoothPeripheral] = [:]
    private var hasStarted = false

    func start() {
        guard !hasStarted else { return }
        hasStarted = true
        _ = centralManager
    }

    func startScanning() {
        guard centralManager.state == .poweredOn else {
            errorDidOccur?(BluetoothAuthorizationState(managerState: centralManager.state).userMessage)
            return
        }

        discoveredPeripherals.removeAll()
        discoveriesDidChange?([])

        centralManager.scanForPeripherals(
            withServices: nil,
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: true]
        )
    }

    func stopScanning() {
        guard centralManager.isScanning else { return }
        centralManager.stopScan()
    }

    private func publishDiscoveries() {
        let sorted = discoveredPeripherals.values.sorted { lhs, rhs in
            if lhs.rssi == rhs.rssi {
                return lhs.displayName.localizedCaseInsensitiveCompare(rhs.displayName) == .orderedAscending
            }
            return lhs.rssi > rhs.rssi
        }
        discoveriesDidChange?(sorted)
    }
}

extension LiveBluetoothScannerService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let state = BluetoothAuthorizationState(managerState: central.state)
        stateDidChange?(state)

        if state != .poweredOn, central.isScanning {
            central.stopScan()
        }
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String : Any],
        rssi RSSI: NSNumber
    ) {
        let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let peripheralName = peripheral.name ?? localName ?? ""

        let device = BluetoothPeripheral(
            id: peripheral.identifier,
            name: peripheralName,
            rssi: RSSI.intValue,
            lastSeenAt: Date()
        )

        discoveredPeripherals[device.id] = device
        publishDiscoveries()
    }
}
