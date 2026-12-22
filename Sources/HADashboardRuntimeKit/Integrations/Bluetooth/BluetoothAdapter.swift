import Foundation

/// An adapter: a device with a Bluetooth connection, and the `bluetooth` config entry it belongs
/// to (`BluetoothAdapterDevice`).
public struct BluetoothAdapter: Equatable, Identifiable, Sendable {
    public var device: ConfigDevice
    public var entry: ConfigEntry

    public var id: String { device.id }

    public init(device: ConfigDevice, entry: ConfigEntry) {
        self.device = device
        self.entry = entry
    }

    /// The adapter's own Bluetooth address, which its scanner is known by.
    public var address: String? {
        BluetoothAdapters.bluetoothAddress(of: device)
    }

    /// `computeDeviceName(device) || entry.title`.
    public var name: String {
        device.displayName.flatMap { $0.isEmpty ? nil : $0 } ?? entry.title
    }
}
