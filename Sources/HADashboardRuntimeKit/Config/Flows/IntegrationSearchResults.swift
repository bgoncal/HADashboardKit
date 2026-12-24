import Foundation

/// What a search in "Add integration" finds, in the order of its sections.
public struct IntegrationSearchResults: Equatable, Sendable {
    public let brands: [IntegrationDescription]
    /// The integrations, those inside brands and the ones set up in YAML included.
    public let integrations: [IntegrationDescription]
    public let helpers: [IntegrationDescription]

    public init(
        brands: [IntegrationDescription] = [],
        integrations: [IntegrationDescription] = [],
        helpers: [IntegrationDescription] = []
    ) {
        self.brands = brands
        self.integrations = integrations
        self.helpers = helpers
    }

    public var isEmpty: Bool {
        brands.isEmpty && integrations.isEmpty && helpers.isEmpty
    }
}
