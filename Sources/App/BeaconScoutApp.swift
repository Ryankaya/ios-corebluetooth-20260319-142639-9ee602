import SwiftUI

@main
struct BeaconScoutApp: App {
    @StateObject private var viewModel: BluetoothScannerViewModel

    init() {
        _viewModel = StateObject(
            wrappedValue: BluetoothScannerViewModel(service: LiveBluetoothScannerService())
        )
    }

    var body: some Scene {
        WindowGroup {
            BluetoothScannerView(viewModel: viewModel)
        }
    }
}
