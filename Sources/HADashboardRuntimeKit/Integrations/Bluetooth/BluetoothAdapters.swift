import Foundation

/// The Bluetooth adapters, enabled and disabled (`getBluetoothAdapters`). An adapter is a device
/// with a Bluetooth connection that belongs to a `bluetooth` config entry. Entries without such a
/// device are not adapters, unless they are disabled, so they can still be enabled again.
public struct BluetoothAdapters: Equatable, Sendable {
    public var enabled: [BluetoothAdapter] = []
    public var disabled: [BluetoothAdapter] = []
    public var disabledEntriesWithoutDevice: [ConfigEntry] = []

    public init() {}

    /// - Parameters:
    ///   - devices: the device registry.
    ///   - entries: the `bluetooth` config entries.
    public init(devices: [ConfigDevice], entries: [ConfigEntry]) {
        let byId = Dictionary(entries.map { ($0.entryId, $0) }, uniquingKeysWith: { first, _ in first })
        var matched: Set<String> = []
        for device in devices {
            guard Self.bluetoothAddress(of: device) != nil,
                  let entry = device.configEntries.lazy.compactMap({ byId[$0] }).first else {
                continue
            }
            matched.insert(entry.entryId)
            if entry.isDisabled {
                disabled.append(BluetoothAdapter(device: device, entry: entry))
            } else {
                enabled.append(BluetoothAdapter(device: device, entry: entry))
            }
        }
        self.disabledEntriesWithoutDevice = entries.filter { $0.isDisabled && !matched.contains($0.entryId) }
    }

    /// The address of a device's Bluetooth connection, when it has one.
    public static func bluetoothAddress(of device: ConfigDevice) -> String? {
        device.connections.first { $0.first == "bluetooth" && $0.count > 1 }?[1]
    }

    /// The devices that have a Bluetooth connection, by its address (`_sourceDevices`).
    public static func devicesByAddress(_ devices: [ConfigDevice]) -> [String: ConfigDevice] {
        var result: [String: ConfigDevice] = [:]
        for device in devices {
            if let address = bluetoothAddress(of: device) {
                result[address] = device
            }
        }
        return result
    }
}
