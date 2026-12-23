import Foundation

/// A container registry the Supervisor has a login for (`HassioDockerRegistries`). The server
/// never says its password.
public struct ContainerRegistry: Equatable, Sendable, Identifiable {
    /// The registry's host, `ghcr.io` for example.
    public var host: String
    public var username: String

    public var id: String { host }

    public init(host: String, username: String) {
        self.host = host
        self.username = username
    }

    /// The registries of an answer to `/docker/registries`, by host as the page's table sorts them.
    public static func list(from value: HADashboardValue) -> [ContainerRegistry] {
        (value["registries"]?.objectValue ?? [:])
            .map { ContainerRegistry(host: $0.key, username: $0.value["username"]?.stringValue ?? "") }
            .sorted { $0.host.lowercased() < $1.host.lowercased() }
    }
}
