import Foundation

/// What picking an integration in "Add integration" does (`_handleIntegrationPicked` of
/// `dialog-add-integration`, and `_integrationPicked` of `ha-domain-integrations` for a row of a
/// brand's page).
public enum IntegrationPick: Equatable, Sendable {
    /// Another integration sets it up: the user is asked whether to go on with that one.
    case supportedBy(String)
    /// Its page opens: a brand's integrations, a protocol's "Add device", or what was discovered.
    case page
    /// It allows one entry and has it.
    case alreadySetUp
    /// Its config flow starts.
    case flow
    /// It has a page of its own in the settings.
    case address(String)
    /// It is set up in YAML.
    case yaml

    /// Picked in the list.
    public init(_ integration: IntegrationDescription, in context: IntegrationPickContext) {
        let domain = integration.domain
        if let supporter = integration.supportedBy {
            self = .supportedBy(supporter)
        } else if !integration.integrations.isEmpty
            || (IntegrationProtocol(domain: domain) != .unknown && context.components.contains(domain))
            || !integration.iotStandards.isEmpty {
            self = .page
        } else if integration.isSingleConfigEntry, context.configuredDomains.contains(domain) {
            self = .alreadySetUp
        } else if integration.hasConfigFlow {
            self = context.discoveredDomains.contains(domain) ? .page : .flow
        } else if domain == "cloud", context.components.contains("cloud") {
            self = .address("/config/cloud")
        } else if Self.isVoiceAssistant(domain), context.components.contains("cloud") {
            self = .address("/config/voice-assistants/assistants")
        } else {
            self = .yaml
        }
    }

    /// Picked on a brand's page.
    public init(row integration: IntegrationDescription, components: Set<String>) {
        let domain = integration.domain
        if domain == "cloud" || Self.isVoiceAssistant(domain), components.contains("cloud") {
            self = .address("/config/cloud")
        } else if let supporter = integration.supportedBy {
            self = .supportedBy(supporter)
        } else if !integration.iotStandards.isEmpty {
            self = .page
        } else {
            self = integration.hasConfigFlow ? .flow : .yaml
        }
    }

    /// The assistants Home Assistant Cloud sets up.
    private static func isVoiceAssistant(_ domain: String) -> Bool {
        domain == "google_assistant" || domain == "alexa"
    }
}
