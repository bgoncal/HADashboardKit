import Foundation

/// What is left to do with something that is installed (`_nextStep` of
/// `ha-marketplace-repository-dashboard.ts`).
public enum MarketplaceNextStep: Equatable, Sendable {
    /// The integration is set up already.
    case openIntegration(domain: String)
    case setUpIntegration(domain: String)
    /// The integration is set up in the configuration, as its documentation says.
    case readDocumentation
    /// The card is a resource already, it only has to go on a dashboard.
    case addToDashboard
    /// Resources are written by hand, so this one has to be too.
    case addResource(MarketplaceResource)
    case selectTheme
    case useTemplate

    /// - Parameter entries: How many config entries the integration has, `nil` while that is not known.
    public init?(
        _ repository: MarketplaceRepository,
        entries: Int?,
        resourceMode: MarketplaceResourceMode
    ) {
        switch repository.type {
        case .integration:
            guard repository.hasConfigFlow else {
                self = .readDocumentation
                return
            }
            guard let domain = repository.domain, let entries else {
                return nil
            }
            self = entries > 0 ? .openIntegration(domain: domain) : .setUpIntegration(domain: domain)
        case .plugin:
            self = resourceMode.needsManualResource
                ? .addResource(MarketplaceResource(repository, version: repository.currentVersion))
                : .addToDashboard
        case .theme:
            self = .selectTheme
        case .template, .unknown:
            self = .useTemplate
        }
    }
}
