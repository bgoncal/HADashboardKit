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

    /// The panel the integration's page links to ("… settings"): only while the server has the
    /// integration loaded (`isComponentLoaded`).
    public static func pageAddress(
        forDomain domain: String,
        components: Set<String>,
        registered: String? = nil
    ) -> String? {
        components.contains(domain) ? address(forDomain: domain, registered: registered) : nil
    }

    /// The page of the connectivity list the panel is, whose name the integration's page writes
    /// on its button ("Zigbee settings" for ZHA): the one of the integration, or the one at the
    /// panel's address (`_configPanelName`). `nil` for a panel that is not in that list, which is
    /// called by the integration's own name.
    public static func connectivityPage(forDomain domain: String, registered: String? = nil) -> ConnectivityPage? {
        let address = address(forDomain: domain, registered: registered)
        return ConnectivityPage.allCases.first { $0.component == domain || $0.path == address }
    }

    /// Where an entry's "Configure" leads when its integration has a panel: the frontend links to
    /// the panel, instead of opening the entry's options, for an entry the user did not disable
    /// and that has nothing wrong to say (it is not waiting to load, being set up, or failed).
    public static func entryAddress(for entry: ConfigEntry, registered: String? = nil) -> String? {
        let statesWithText: [ConfigEntryState] = [
            .notLoaded, .setupInProgress, .setupError, .migrationError, .setupRetry,
        ]
        guard !entry.isDisabled, !statesWithText.contains(entry.state) else {
            return nil
        }
        return address(forDomain: entry.domain, entryId: entry.entryId, registered: registered)
    }
}
