import Foundation

/// The IP versions an interface is configured for, by the Supervisor's key.
public enum SupervisorIPVersion: String, CaseIterable, Sendable {
    case ipv4
    case ipv6

    /// "IPv4", "IPv6": the section's title, which the frontend does not translate.
    public var title: String {
        self == .ipv4 ? "IPv4" : "IPv6"
    }

    /// The address a new row starts with.
    public var newAddress: String {
        self == .ipv4 ? "0.0.0.0/24" : "::/64"
    }
}
