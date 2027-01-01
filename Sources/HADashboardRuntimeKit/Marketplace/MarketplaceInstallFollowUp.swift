import Foundation

/// What comes after an installation (`_installRepository`, `_startSetUp` of
/// `dialog-marketplace-install.ts`).
public enum MarketplaceInstallFollowUp: Equatable, Sendable {
    /// A card only shows once dashboards load their resources again.
    case reload
    case setUp(domain: String)
    /// There is nothing to start here, its documentation says how to set it up.
    case readDocumentation
    case none

    /// Whether the repository has to be read again to tell: a first installation of an integration,
    /// whose manifest the server only now has.
    public static func needsDetails(of repository: MarketplaceRepository) -> Bool {
        repository.type == .integration && !repository.isInstalled
    }

    /// - Parameters:
    ///   - before: The repository as it was before.
    ///   - installed: The repository as it is now, where ``needsDetails(of:)`` asks for it.
    public init(before: MarketplaceRepository, installed: MarketplaceRepository?) {
        if before.type == .plugin {
            self = .reload
        } else if Self.needsDetails(of: before), let installed, let domain = installed.domain {
            if !installed.hasConfigFlow {
                self = .readDocumentation
            } else {
                self = installed.status == .pendingRestart ? .none : .setUp(domain: domain)
            }
        } else {
            self = .none
        }
    }
}
