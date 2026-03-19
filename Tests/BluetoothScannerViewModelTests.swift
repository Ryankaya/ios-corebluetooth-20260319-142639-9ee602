import XCTest
@testable import BeaconScoutApp

@MainActor
final class BluetoothScannerViewModelTests: XCTestCase {
    func testStartScanningWhenBluetoothPoweredOn() {
        let service = MockBluetoothScannerService(state: .poweredOn)
        let viewModel = BluetoothScannerViewModel(service: service)

        viewModel.onAppear()
        viewModel.startScanning()

        XCTAssertTrue(service.startScanningCalled)
        XCTAssertTrue(viewModel.isScanning)
        XCTAssertNil(viewModel.errorMessage)
    }

    func testStartScanningWhenBluetoothPoweredOffShowsError() {
        let service = MockBluetoothScannerService(state: .poweredOff)
        let viewModel = BluetoothScannerViewModel(service: service)

        viewModel.onAppear()
        viewModel.startScanning()

        XCTAssertFalse(service.startScanningCalled)
        XCTAssertFalse(viewModel.isScanning)
        XCTAssertEqual(viewModel.errorMessage, BluetoothAuthorizationState.poweredOff.userMessage)
    }

    func testDiscoveryUpdatesPeripheralList() async {
        let service = MockBluetoothScannerService(state: .poweredOn)
        let viewModel = BluetoothScannerViewModel(service: service)

        viewModel.onAppear()

        let items = [
            BluetoothPeripheral(id: UUID(), name: "Sensor A", rssi: -48, lastSeenAt: .now),
            BluetoothPeripheral(id: UUID(), name: "Sensor B", rssi: -63, lastSeenAt: .now)
        ]
        service.emitDiscoveries(items)
        await Task.yield()

        XCTAssertEqual(viewModel.peripherals, items)
        XCTAssertNotNil(viewModel.lastUpdatedAt)
    }
}

private final class MockBluetoothScannerService: BluetoothScanningServicing {
    var stateDidChange: ((BluetoothAuthorizationState) -> Void)?
    var discoveriesDidChange: (([BluetoothPeripheral]) -> Void)?
    var errorDidOccur: ((String) -> Void)?

    private let state: BluetoothAuthorizationState

    var startScanningCalled = false
    var stopScanningCalled = false

    init(state: BluetoothAuthorizationState) {
        self.state = state
    }

    func start() {
        stateDidChange?(state)
    }

    func startScanning() {
        startScanningCalled = true
    }

    func stopScanning() {
        stopScanningCalled = true
    }

    func emitDiscoveries(_ peripherals: [BluetoothPeripheral]) {
        discoveriesDidChange?(peripherals)
    }
}
