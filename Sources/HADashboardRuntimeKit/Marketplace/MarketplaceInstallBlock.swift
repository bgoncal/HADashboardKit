import Foundation

/// Why the newest version cannot be installed (`installBlockedReason`).
public enum MarketplaceInstallBlock: Equatable, Sendable {
    /// It needs this version of Home Assistant or a newer one.
    case requires(version: String)
    /// It needs a newer version, and does not say which.
    case requiresNewer

    /// `nil` when it can be installed.
    public init?(_ repository: MarketplaceRepository) {
        guard !repository.canInstall else {
            return nil
        }
        self = repository.requiredVersion.map(MarketplaceInstallBlock.requires(version:)) ?? .requiresNewer
    }
}
