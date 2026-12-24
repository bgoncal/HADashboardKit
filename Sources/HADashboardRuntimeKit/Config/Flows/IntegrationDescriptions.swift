import Foundation

/// Every integration and helper the server can set up, as `integration/descriptions` answers: the
/// "Add integration" list and the helpers that are set up with a flow.
public struct IntegrationDescriptions: Equatable, Sendable {
    public let integrations: [IntegrationDescription]
    public let helpers: [IntegrationDescription]

    public init(integrations: [IntegrationDescription], helpers: [IntegrationDescription]) {
        self.integrations = integrations
        self.helpers = helpers
    }

    /// Reads the server's answer. The names of the integrations listed under `translated_name` are
    /// the server's translations' (`component.<domain>.title`), when `translations` has them.
    public init(_ value: HADashboardValue, translations: [String: String] = [:]) {
        func read(_ group: String) -> [IntegrationDescription] {
            var read: [String: IntegrationDescription] = [:]
            // A custom integration takes the place of the one it is a version of.
            for origin in ["core", "custom"] {
                let section = value[origin]
                let translated = Set(section?["translated_name"]?.stringArrayValue ?? [])
                for (domain, description) in section?[group]?.objectValue ?? [:] {
                    read[domain] = IntegrationDescription(
                        domain: domain,
                        value: description,
                        name: translated.contains(domain) ? translations["component.\(domain).title"] : nil,
                        isCustom: origin == "custom"
                    )
                }
            }
            return Self.sorted(read.values.map { $0.replacingIntegrations(with: read) })
        }
        self.init(integrations: read("integration"), helpers: read("helper"))
    }

    /// The integration of a domain, a brand's included.
    public func integration(_ domain: String) -> IntegrationDescription? {
        integrations.first { $0.domain == domain }
            ?? integrations.lazy.flatMap(\.integrations).first { $0.domain == domain }
    }

    /// The list before a search ("All brands"): the brands with something to add, and the
    /// integrations set up with a flow, through a standard or by an integration the server knows.
    public var offered: [IntegrationDescription] {
        integrations.filter { integration in
            guard !integration.isBrand else {
                return !integration.pageRows.isEmpty
            }
            return integration.isListed && hasKnownSupporter(integration)
        }
    }

    /// What a search finds: brands also by the names of their integrations, and every integration
    /// once. Those that start with the query come first.
    public func search(_ query: String) -> IntegrationSearchResults {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        func found(_ integrations: [IntegrationDescription]) -> [IntegrationDescription] {
            let matching = integrations.filter { $0.matches(trimmed) }
            let first = matching.filter { $0.starts(with: trimmed) }
            return first + matching.filter { !$0.starts(with: trimmed) }
        }
        var single: [String: IntegrationDescription] = [:]
        for integration in integrations.flatMap(\.integrations) + integrations.filter({ !$0.isBrand })
            where integration.type != .hardware && hasKnownSupporter(integration) {
            single[integration.domain] = integration
        }
        return IntegrationSearchResults(
            brands: found(offered.filter(\.isBrand)),
            integrations: found(Self.sorted(Array(single.values))),
            helpers: found(helpers)
        )
    }

    private func hasKnownSupporter(_ integration: IntegrationDescription) -> Bool {
        integration.supportedBy.map { self.integration($0) != nil } ?? true
    }

    private static func sorted(_ integrations: [IntegrationDescription]) -> [IntegrationDescription] {
        integrations.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The helpers that are set up with a flow, of those the server lists as flow handlers.
    public func helpers(withFlowHandlers handlers: [String]) -> [IntegrationDescription] {
        let handlers = Set(handlers)
        return helpers.filter { handlers.contains($0.domain) }
    }

    /// The integrations whose names are translated, for the translations to read before the list.
    public static func translatedDomains(_ value: HADashboardValue) -> [String] {
        ["core", "custom"].flatMap { value[$0]?["translated_name"]?.stringArrayValue ?? [] }
    }
}
