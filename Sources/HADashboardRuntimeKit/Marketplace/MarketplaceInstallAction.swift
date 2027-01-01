import Foundation

/// What installing a version does, which the dialog says before and on its button.
public enum MarketplaceInstallAction: String, CaseIterable, Sendable {
    case install
    case update
    /// The version that is installed, once more.
    case reinstall
}
