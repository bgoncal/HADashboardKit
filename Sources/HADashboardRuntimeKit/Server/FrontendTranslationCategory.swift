import Foundation

/// The kinds of translations the server keeps for its integrations that the dashboards and the
/// settings read. A host that only lets some through has to let all of these.
public enum FrontendTranslationCategory: String, CaseIterable, Sendable {
    /// What an integration calls the states and attributes of its own entities.
    case entity
    /// What a domain calls its states and attributes, by device class.
    case entityComponent = "entity_component"
    /// What each integration is called.
    case title
    /// What integrations call the issues they raise, read for the repairs page alone.
    case issues
    /// What integrations call their config flows, read for the devices they discovered.
    case config
    /// What integrations call the flows of their options and of the parts of an entry.
    case options
    case configSubentries = "config_subentries"
    /// What the choices of integrations' forms are called.
    case selector
    /// What the actions, and the integrations' own triggers and conditions, are called.
    case services
    case triggers
    case conditions
    /// What a device's triggers, conditions and actions are called.
    case deviceAutomation = "device_automation"
    /// What integrations say of the credentials they need.
    case applicationCredentials = "application_credentials"
    /// What the steps that set up multi-factor authentication say.
    case mfaSetup = "mfa_setup"
    /// What an integration calls the settings of its own panel, as Zigbee's.
    case configPanel = "config_panel"
    /// What the categories integrations are in, and the ways they connect, are called, read for the
    /// Marketplace.
    case integrationCategory = "integration_category"
    case integrationConnectivity = "integration_connectivity"
    /// What integrations say of the commands they refuse.
    case exceptions

    /// What every dashboard reads, with the rest of the server's data.
    public static var dashboardWording: [FrontendTranslationCategory] {
        [.entity, .entityComponent, .title]
    }
}
