import Foundation

/// What several of the integrations' panels read that is no protocol's own.
public enum IntegrationsCommonServerRequest: IntegrationPanelRequest {
    /// `config_entries/get` with a `domain`: the entries of one integration, as the panels ask
    /// for them (`getConfigEntries(hass, { domain })`).
    case configEntries(domain: String)

    public var message: IntegrationServerMessage {
        switch self {
        case let .configEntries(domain):
            .command(type: "config_entries/get", data: ["domain": .string(domain)])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
