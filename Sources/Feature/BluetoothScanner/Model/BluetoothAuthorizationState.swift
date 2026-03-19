import CoreBluetooth

enum BluetoothAuthorizationState: Equatable {
    case unknown
    case resetting
    case unsupported
    case unauthorized
    case poweredOff
    case poweredOn

    init(managerState: CBManagerState) {
        switch managerState {
        case .unknown:
            self = .unknown
        case .resetting:
            self = .resetting
        case .unsupported:
            self = .unsupported
        case .unauthorized:
            self = .unauthorized
        case .poweredOff:
            self = .poweredOff
        case .poweredOn:
            self = .poweredOn
        @unknown default:
            self = .unknown
        }
    }

    var canScan: Bool {
        self == .poweredOn
    }

    var userMessage: String {
        switch self {
        case .unknown:
            return "Bluetooth state is not yet available."
        case .resetting:
            return "Bluetooth is resetting. Please wait a moment."
        case .unsupported:
            return "This device does not support Bluetooth Low Energy scanning."
        case .unauthorized:
            return "Bluetooth access is denied. Enable it in Settings to continue."
        case .poweredOff:
            return "Bluetooth is turned off. Turn it on to scan nearby peripherals."
        case .poweredOn:
            return "Bluetooth is ready. Start scanning to discover nearby peripherals."
        }
    }
}
