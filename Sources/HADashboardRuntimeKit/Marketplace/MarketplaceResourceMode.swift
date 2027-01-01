import Foundation

/// Where the server keeps the dashboards' resources (`MarketplaceInfo.lovelace_mode`).
public enum MarketplaceResourceMode: String, CaseIterable, Sendable {
    /// The Marketplace adds the resource of what it installs.
    case storage
    /// Resources are written by hand, so the pages say what to write.
    case yaml
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceResourceMode.init(rawValue:)) ?? .unknown
    }

    /// Whether the person has to add a resource themselves: in every mode but `storage`, as in the
    /// frontend.
    public var needsManualResource: Bool {
        self != .storage
    }
}
