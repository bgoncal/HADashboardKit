import Foundation

/// The advertisements heard so far, kept as the frontend's collection keeps them from the
/// messages of `bluetooth/subscribe_advertisements`: in the order they were first heard.
public struct BluetoothAdvertisements: Equatable, Sendable {
    public private(set) var list: [BluetoothAdvertisement] = []

    public init() {}

    /// Takes a message in: `add` appends or replaces by address, `change` replaces what is
    /// known, `remove` drops.
    public mutating func apply(_ message: HADashboardValue) {
        for added in advertisements(message["add"]) {
            if let index = list.firstIndex(where: { $0.address == added.address }) {
                list[index] = added
            } else {
                list.append(added)
            }
        }
        for changed in advertisements(message["change"]) {
            if let index = list.firstIndex(where: { $0.address == changed.address }) {
                list[index] = changed
            }
        }
        for removed in message["remove"]?.arrayValue ?? [] {
            list.removeAll { $0.address == removed["address"]?.stringValue }
        }
    }

    /// The advertisement of an address.
    public subscript(address: String) -> BluetoothAdvertisement? {
        list.first { $0.address == address }
    }

    private func advertisements(_ value: HADashboardValue?) -> [BluetoothAdvertisement] {
        (value?.arrayValue ?? []).compactMap(BluetoothAdvertisement.init(value:))
    }
}
