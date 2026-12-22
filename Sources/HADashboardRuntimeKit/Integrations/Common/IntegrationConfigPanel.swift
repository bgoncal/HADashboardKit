import Foundation

/// The panel an integration is configured in, when it has one of its own
/// (`src/data/integration.ts`): what the integration's page and each of its entries link to.
public enum IntegrationConfigPanel {
    /// The built-in panels by domain (`integrationsWithPanel`), as the frontend writes their
    /// paths: without a leading slash.
    public static let builtIn: [String: String] = [
        "bluetooth": "config/bluetooth",
        "dhcp": "config/dhcp",
        "infrared": "config/infrared",
        "lorawan": "config/lorawan",
        "matter": "config/matter",
        "modbus": "config/modbus",
        "mqtt": "config/mqtt",
        "radio_frequency": "config/radio-frequency",
        "ssdp": "config/ssdp",
        "thread": "config/thread",
        "usb": "config/serial",
        "zeroconf": "config/zeroconf",
        "zha": "config/zha/dashboard",
        "zwave_js": "config/zwave_js/dashboard",
    ]

    /// `getConfigPanelPath`: the panel an integration registered for itself at runtime (a panel
    /// whose `config_panel_domain` is the domain), or else the built-in one.
    ///
    /// - Parameter registered: the `url_path` of the panel the integration registered, if any.
    public static func path(forDomain domain: String, registered: String? = nil) -> String? {
        if let registered, !registered.isEmpty {
            return registered
        }
        return builtIn[domain]
    }

    /// Where the integration's page leads ("Open … panel"): `/<panel>`.
    public static func address(forDomain domain: String, registered: String? = nil) -> String? {
        path(forDomain: domain, registered: registered).map { "/\($0)" }
    }

    /// Where an entry's row leads (its "Configure" button): `/<panel>?config_entry=<entry id>`.
    /// The frontend offers it for an entry that is not disabled by the user and has nothing wrong
    /// to say (no state text).
    public static func address(forDomain domain: String, entryId: String, registered: String? = nil) -> String? {
        path(forDomain: domain, registered: registered).map { "/\($0)?config_entry=\(entryId)" }
    }
}
