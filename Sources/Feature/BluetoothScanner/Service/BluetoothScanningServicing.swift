import Foundation

protocol BluetoothScanningServicing: AnyObject {
    var stateDidChange: ((BluetoothAuthorizationState) -> Void)? { get set }
    var discoveriesDidChange: (([BluetoothPeripheral]) -> Void)? { get set }
    var errorDidOccur: ((String) -> Void)? { get set }

    func start()
    func startScanning()
    func stopScanning()
}
