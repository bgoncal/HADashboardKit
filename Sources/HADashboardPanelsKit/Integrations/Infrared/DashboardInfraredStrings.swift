import Foundation

/// The words of the infrared panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardInfraredStrings {
    // MARK: `ui.panel.config.infrared`

    /// `ui.panel.config.infrared.title`
    public var title = "Infrared"
    /// `ui.panel.config.infrared.status_online`
    public var statusOnline = "Online"
    /// `ui.panel.config.infrared.status_warning`
    public var statusWarning = "Warning"
    /// `ui.panel.config.infrared.status_offline`
    public var statusOffline = "Offline"
    /// `ui.panel.config.infrared.devices_online_summary`: "{online}/{total} devices online"
    public var devicesOnlineSummary: (String, String) -> String = { online, total in
        "\(online)/\(total) devices online"
    }
    /// `ui.panel.config.infrared.my_devices`
    public var myDevices = "My devices"
    /// `ui.panel.config.infrared.devices_count`: "{count} {count, plural,\n  one {device}\n  other {devices}\n}"
    public var devicesCount: (Int) -> String = { count in
        "\(count) \((count == 1 ? "device" : "devices"))"
    }
    /// `ui.panel.config.infrared.devices_navigation`
    public var devicesNavigation = "Devices"
    /// `ui.panel.config.infrared.name`
    public var name = "Name"
    /// `ui.panel.config.infrared.type`
    public var type = "Type"
    /// `ui.panel.config.infrared.last_used`
    public var lastUsed = "Last used"
    /// `ui.panel.config.infrared.no_devices`
    public var noDevices = "No infrared proxies found"
    public init() {}
}
