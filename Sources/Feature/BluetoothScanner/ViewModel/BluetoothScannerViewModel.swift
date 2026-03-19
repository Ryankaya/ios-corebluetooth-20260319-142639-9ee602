import Foundation

@MainActor
final class BluetoothScannerViewModel: ObservableObject {
    @Published private(set) var authorizationState: BluetoothAuthorizationState = .unknown
    @Published private(set) var peripherals: [BluetoothPeripheral] = []
    @Published private(set) var isScanning = false
    @Published private(set) var lastUpdatedAt: Date?
    @Published var errorMessage: String?

    private let service: BluetoothScanningServicing
    private var hasStarted = false

    init(service: BluetoothScanningServicing) {
        self.service = service
        bindService()
    }

    func onAppear() {
        guard !hasStarted else { return }
        hasStarted = true
        service.start()
    }

    func toggleScanning() {
        if isScanning {
            stopScanning()
        } else {
            startScanning()
        }
    }

    func startScanning() {
        guard authorizationState.canScan else {
            errorMessage = authorizationState.userMessage
            return
        }

        peripherals.removeAll()
        lastUpdatedAt = nil
        errorMessage = nil

        service.startScanning()
        isScanning = true
    }

    func stopScanning() {
        service.stopScanning()
        isScanning = false
    }

    private func bindService() {
        service.stateDidChange = { [weak self] state in
            Task { @MainActor in
                guard let self else { return }
                self.authorizationState = state
                if !state.canScan {
                    self.isScanning = false
                }
                if state.canScan {
                    self.errorMessage = nil
                }
            }
        }

        service.discoveriesDidChange = { [weak self] peripherals in
            Task { @MainActor in
                guard let self else { return }
                self.peripherals = peripherals
                self.lastUpdatedAt = Date()
            }
        }

        service.errorDidOccur = { [weak self] message in
            Task { @MainActor in
                guard let self else { return }
                self.errorMessage = message
                self.isScanning = false
            }
        }
    }
}
