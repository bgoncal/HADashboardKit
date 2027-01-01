import Foundation

/// What a repository's page says about it first (`_status` of
/// `ha-marketplace-repository-dashboard.ts`).
public enum MarketplaceRepositoryStanding: String, CaseIterable, Sendable {
    case notInstalled
    case updateAvailable
    case pendingRestart
    case updateSkipped
    case upToDate

    public init(_ repository: MarketplaceRepository) {
        self = if !repository.isInstalled {
            .notInstalled
        } else if repository.hasUpdate, !repository.isUpdateSkipped {
            .updateAvailable
        } else if repository.status == .pendingRestart {
            .pendingRestart
        } else if repository.isUpdateSkipped {
            .updateSkipped
        } else {
            .upToDate
        }
    }

    public var iconName: String {
        switch self {
        case .notInstalled: "mdi:download"
        case .updateAvailable: "mdi:arrow-up-bold-circle-outline"
        case .pendingRestart: "mdi:restart"
        case .updateSkipped, .upToDate: "mdi:check-circle"
        }
    }
}
