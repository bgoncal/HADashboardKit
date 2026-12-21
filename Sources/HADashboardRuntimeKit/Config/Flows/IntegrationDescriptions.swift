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
            ["core", "custom"].flatMap { origin -> [IntegrationDescription] in
                let section = value[origin]
                let translated = Set(section?["translated_name"]?.stringArrayValue ?? [])
                return (section?[group]?.objectValue ?? [:]).map { domain, description in
                    IntegrationDescription(
                        domain: domain,
                        value: description,
                        name: translated.contains(domain) ? translations["component.\(domain).title"] : nil,
                        isCustom: origin == "custom"
                    )
                }
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
        self.init(integrations: read("integration"), helpers: read("helper"))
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
