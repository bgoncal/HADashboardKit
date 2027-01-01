import Foundation

/// A step of an installation that runs (`MarketplaceInstallProgress`).
public struct MarketplaceInstallProgress: Equatable, Sendable {
    /// The name on GitHub of the repository being installed.
    public var fullName: String
    /// How much is done, from 0 to 100; `nil` once the installation is over.
    public var percentage: Double?

    public init(fullName: String, percentage: Double?) {
        self.fullName = fullName
        self.percentage = percentage
    }

    public init?(value: HADashboardValue) {
        guard let fullName = value["repository"]?.stringValue else {
            return nil
        }
        // `false` says it is over.
        self.init(fullName: fullName, percentage: value["progress"]?.doubleValue)
    }
}
