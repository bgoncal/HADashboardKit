import Foundation

/// The words of the radio frequency panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardRadioFrequencyStrings {
    // MARK: `ui.panel.config.radio_frequency`

    /// `ui.panel.config.radio_frequency.title`
    public var title = "Radio frequency"
    /// `ui.panel.config.radio_frequency.status_online`
    public var statusOnline = "Online"
    /// `ui.panel.config.radio_frequency.status_offline`
    public var statusOffline = "Offline"
    /// `ui.panel.config.radio_frequency.devices_online_summary`: "{online}/{total} devices online"
    public var devicesOnlineSummary: (String, String) -> String = { online, total in
        "\(online)/\(total) devices online"
    }
    /// `ui.panel.config.radio_frequency.devices_count`: "{count} {count, plural,\n  one {device}\n  other {devices}\n}"
    public var devicesCount: (Int) -> String = { count in
        "\(count) \((count == 1 ? "device" : "devices"))"
    }
    /// `ui.panel.config.radio_frequency.no_devices`
    public var noDevices = "No radio frequency devices found"
    /// `ui.panel.config.radio_frequency.loading_error`
    public var loadingError = "Failed to load radio frequency devices"
    /// `ui.panel.config.radio_frequency.name`
    public var name = "Name"
    /// `ui.panel.config.radio_frequency.type`
    public var type = "Type"
    /// `ui.panel.config.radio_frequency.frequencies`
    public var frequencies = "Frequencies"
    /// `ui.panel.config.radio_frequency.last_used`
    public var lastUsed = "Last used"
    /// `ui.panel.config.radio_frequency.devices_navigation`
    public var devicesNavigation = "Devices"
    public init() {}
}
