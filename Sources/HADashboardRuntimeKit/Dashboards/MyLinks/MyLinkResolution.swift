import Foundation

/// What a My link comes to on a server.
public enum MyLinkResolution: Equatable, Sendable {
    /// A frontend address to go to.
    case destination(MyLinkDestination)
    /// The companion app's own settings (`#external-app-configuration`).
    case appConfiguration
    /// Nowhere, and why.
    case failure(MyLinkFailure)

    /// The address to go to, when there is one.
    public var address: String? {
        if case let .destination(destination) = self {
            return destination.address
        }
        return nil
    }
}
