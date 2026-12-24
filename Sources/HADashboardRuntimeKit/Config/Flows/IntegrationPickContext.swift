import Foundation

/// What the server has, as far as picking an integration in "Add integration" depends on it.
public struct IntegrationPickContext: Equatable, Sendable {
    /// The components the server has loaded.
    public var components: Set<String>
    /// The integrations with an entry, the ones the user disabled included.
    public var configuredDomains: Set<String>
    /// The integrations with a discovered device waiting to be set up.
    public var discoveredDomains: Set<String>

    public init(
        components: Set<String> = [],
        configuredDomains: Set<String> = [],
        discoveredDomains: Set<String> = []
    ) {
        self.components = components
        self.configuredDomains = configuredDomains
        self.discoveredDomains = discoveredDomains
    }
}
