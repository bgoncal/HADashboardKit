import Foundation

/// How a dashboard, or the resources, are kept (`mode`, `resource_mode`).
public enum DashboardConfigMode: String, CaseIterable, Sendable {
    /// By the server, changed from the interface.
    case storage
    /// In a YAML file, which the interface cannot change.
    case yaml
    case unknown

    public init(serverValue: String?) {
        self = serverValue.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
