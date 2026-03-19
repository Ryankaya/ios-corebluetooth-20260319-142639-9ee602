import SwiftUI

struct BluetoothScannerView: View {
    @ObservedObject var viewModel: BluetoothScannerViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    statusSection
                    controlsSection
                    peripheralsSection
                    if let errorMessage = viewModel.errorMessage {
                        errorSection(message: errorMessage)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Beacon Scout")
            .task {
                viewModel.onAppear()
            }
        }
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Bluetooth Status")
                .font(.headline)

            Text(viewModel.authorizationState.userMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let lastUpdatedAt = viewModel.lastUpdatedAt {
                Text("Last update: \(lastUpdatedAt.formatted(date: .abbreviated, time: .standard))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var controlsSection: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.toggleScanning()
            } label: {
                Text(viewModel.isScanning ? "Stop Scan" : "Start Scan")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.isScanning ? .red : .blue)

            Text("Scanning works best on physical iPhone or iPad hardware.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var peripheralsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Nearby Peripherals")
                .font(.headline)

            if viewModel.peripherals.isEmpty {
                Text("No peripherals discovered yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.peripherals) { peripheral in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(peripheral.displayName)
                                .font(.headline)

                            Text("ID: \(peripheral.id.uuidString)")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("RSSI: \(peripheral.rssi) dBm")
                                .font(.subheadline)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.separator), lineWidth: 1)
                        )
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func errorSection(message: String) -> some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
    }
}
