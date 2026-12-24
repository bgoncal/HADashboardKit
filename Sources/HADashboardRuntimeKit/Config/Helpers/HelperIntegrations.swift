import Foundation

/// The integrations that make helpers (a template, a group, a utility meter…) and the entities
/// they provide, set up in the interface or in YAML: what the helpers page tells a helper by
/// besides its domain (`_fetchEntitySources` of `ha-config-helpers`).
public struct HelperIntegrations: Equatable, Sendable {
    /// The integrations whose manifest says they are helpers.
    public let domains: Set<String>
    /// The integration of each entity one of them provides, by entity id. An entity of YAML
    /// without a unique id is in here only: the registry does not know it.
    public let sources: [String: String]

    public init(domains: Set<String> = [], sources: [String: String] = [:]) {
        self.domains = domains
        self.sources = sources.filter { domains.contains($0.value) }
    }

    /// - Parameters:
    ///   - manifests: the reply to `manifest/list`.
    ///   - entitySources: the reply to `entity/source`.
    public init(manifests: HADashboardValue, entitySources: HADashboardValue) {
        let helpers = (manifests.arrayValue ?? []).filter {
            $0["integration_type"]?.stringValue == IntegrationType.helper.rawValue
        }
        self.init(
            domains: Set(helpers.compactMap { $0["domain"]?.stringValue }),
            sources: (entitySources.objectValue ?? [:]).compactMapValues { $0["domain"]?.stringValue }
        )
    }
}
