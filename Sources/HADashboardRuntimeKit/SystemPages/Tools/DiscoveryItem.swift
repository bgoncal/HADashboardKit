import Foundation

/// Something a discovery browser lists, as the server's `…/subscribe_discovery` sends it: read
/// from a message's entry, and told from the others by what the frontend's store compares.
public protocol DiscoveryItem: Identifiable, Equatable, Sendable where ID == String {
    /// The item an entry of `add` or `change` describes; `nil` when it lacks what identifies it.
    init?(value: HADashboardValue)
    /// What identifies the item an entry describes, which an entry of `remove` holds too.
    static func id(in value: HADashboardValue) -> String?
    /// The item as the server sent it, for what copies it.
    var value: HADashboardValue { get }
}
