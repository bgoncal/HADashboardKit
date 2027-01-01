import Foundation

/// Where a repository of the Marketplace stands on this server (`RepositoryBase.status`).
public enum MarketplaceRepositoryStatus: String, CaseIterable, Sendable {
    case pendingRestart = "pending-restart"
    case pendingUpgrade = "pending-upgrade"
    case installed
    case new
    /// In the catalog and not installed; the frontend says "Available".
    case available = "default"
    /// A status this kit does not know.
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceRepositoryStatus.init(rawValue:)) ?? .unknown
    }

    /// The order the list groups them in (`STATUS_ORDER`), an unknown one last.
    public var order: Int {
        Self.allCases.firstIndex(of: self) ?? Self.allCases.count
    }

    /// Whether what has it is installed. The Installed tab only lists these
    /// (`INSTALLED_STATUS_ORDER`).
    public var isInstalled: Bool {
        switch self {
        case .pendingRestart, .pendingUpgrade, .installed: true
        case .new, .available, .unknown: false
        }
    }
}
