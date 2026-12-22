import Foundation

/// What the system's pages, the developer tools and the discovery browsers follow on the server
/// for as long as they are shown: one case per WebSocket subscription, with the fields it is
/// started with, as the frontend starts it.
public enum SystemPagesSubscription: Equatable, Sendable {
    // MARK: Backups

    /// What the backup manager does, step by step (`backup/subscribe_events`).
    case backupEvents

    // MARK: Core settings and logs

    /// The log lines an integration writes, as they come: first the recent ones, in batches
    /// (`system_log/subscribe_raw`).
    case integrationLog(integration: String)
    /// What each integration says of its health: everything known at once, then each check as it
    /// ends, then that there is no more (`system_health/info`).
    case systemHealth

    // MARK: Machine: network, storage, hardware

    /// How busy the processor and the memory are, every few seconds
    /// (`hardware/subscribe_system_status`).
    case systemStatus

    // MARK: Developer tools and discovery

    /// What DHCP and its kin saw on the network, as it is seen (`dhcp/subscribe_discovery`).
    case dhcpDiscovery
    /// What SSDP discovered, as it is discovered (`ssdp/subscribe_discovery`).
    case ssdpDiscovery
    /// What Zeroconf discovered, as it is discovered (`zeroconf/subscribe_discovery`).
    case zeroconfDiscovery

    /// The message that starts the subscription: a call that only reads.
    public var call: SystemPagesServerCall {
        switch self {
        case .backupEvents:
            .read("backup/subscribe_events")
        case .systemStatus:
            .read("hardware/subscribe_system_status")
        // Developer tools and discovery
        case .dhcpDiscovery:
            .read("dhcp/subscribe_discovery")
        case .ssdpDiscovery:
            .read("ssdp/subscribe_discovery")
        case .zeroconfDiscovery:
            .read("zeroconf/subscribe_discovery")
        case let .integrationLog(integration):
            .read("system_log/subscribe_raw", ["integration": .string(integration)])
        case .systemHealth:
            .read("system_health/info")
        }
    }
}
