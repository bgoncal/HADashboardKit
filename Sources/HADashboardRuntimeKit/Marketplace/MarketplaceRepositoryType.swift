import Foundation

/// What a repository of the Marketplace adds to Home Assistant (`RepositoryType`).
public enum MarketplaceRepositoryType: String, CaseIterable, Sendable {
    case integration
    /// A card or a strategy for dashboards; the frontend says "Dashboard".
    case plugin
    case template
    case theme
    /// A type this kit does not know.
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceRepositoryType.init(rawValue:)) ?? .unknown
    }

    /// The types of a list the server sends, without the ones this kit does not know.
    public static func list(from value: HADashboardValue?) -> [MarketplaceRepositoryType] {
        (value?.arrayValue ?? []).map { MarketplaceRepositoryType($0.stringValue) }.filter { $0 != .unknown }
    }

    /// The Material Design icon of the type (`typeIcon`).
    public var iconName: String {
        switch self {
        case .integration, .unknown: "mdi:package-variant"
        case .plugin: "mdi:view-dashboard"
        case .template: "mdi:code-braces"
        case .theme: "mdi:palette"
        }
    }
}
