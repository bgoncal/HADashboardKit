import Foundation

/// What a discovery browser has been told so far, kept as the frontend's stores keep it
/// (`subscribeDHCPDiscoveryUpdates` and its SSDP and Zeroconf twins): a message's `add` replaces
/// the item it already knows or appends it, `change` replaces only what is known, and `remove`
/// drops it.
public struct DiscoveryList<Item: DiscoveryItem>: Equatable, Sendable {
    public private(set) var items: [Item]

    public init(items: [Item] = []) {
        self.items = items
    }

    /// Takes in a message of the subscription.
    public mutating func apply(_ message: HADashboardValue) {
        for entry in message["add"]?.arrayValue ?? [] {
            guard let item = Item(value: entry) else {
                continue
            }
            if let index = items.firstIndex(where: { $0.id == item.id }) {
                items[index] = item
            } else {
                items.append(item)
            }
        }
        for entry in message["change"]?.arrayValue ?? [] {
            guard let item = Item(value: entry), let index = items.firstIndex(where: { $0.id == item.id }) else {
                continue
            }
            items[index] = item
        }
        for entry in message["remove"]?.arrayValue ?? [] {
            guard let id = Item.id(in: entry) else {
                continue
            }
            items.removeAll { $0.id == id }
        }
    }
}
