import Foundation

struct BluetoothPeripheral: Identifiable, Equatable {
    let id: UUID
    let name: String
    let rssi: Int
    let lastSeenAt: Date

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Unnamed Peripheral" : trimmed
    }
}
