import Foundation

/// The words of the Bluetooth panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them.
///
/// The English is the frontend's (`src/translations/en.json`), key by key, under
/// `ui.panel.config.bluetooth` unless a key says otherwise.
public struct DashboardBluetoothStrings {
    /// `title`
    public var title = "Bluetooth"
    /// `adapters_count`: "{count} {count, plural, one {adapter} other {adapters}}"
    public var adaptersCount: (Int) -> String = { "\($0) \($0 == 1 ? "adapter" : "adapters")" }
    /// `connections_count`
    public var connectionsCount: (Int) -> String = { "\($0) \($0 == 1 ? "connection" : "connections")" }
    /// `advertisements_count`
    public var advertisementsCount: (Int) -> String = { "\($0) \($0 == 1 ? "advertisement" : "advertisements")" }
    /// `status_online`
    public var statusOnline = "Online"
    /// `status_warning`
    public var statusWarning = "Warning"
    /// `status_offline`
    public var statusOffline = "Offline"
    /// `connections_summary`: "{used}/{total} connections active"
    public var connectionsSummary: (_ used: Int, _ total: Int) -> String = { "\($0)/\($1) connections active" }
    /// `adapter_info_title`
    public var adapterInfoTitle = "Bluetooth adapters"
    /// `my_network`
    public var myNetwork = "My network"
    /// `show_map`
    public var showMap = "Show map"
    /// `navigation.advertisements`
    public var advertisements = "Advertisements"
    /// `navigation.connections`
    public var connections = "Connections"
    /// `navigation.visualization`
    public var visualization = "Visualization"
    /// `disabled_by_user`
    public var disabledByUser = "Disabled by user"
    /// `manage_integration`
    public var manageIntegration = "Manage integration"
    /// `option_flow`
    public var optionFlow = "Configure Bluetooth options"
    /// `source_option_flow`: "Configure {integration} options"
    public var sourceOptionFlow: (String) -> String = { "Configure \($0) options" }
    /// `no_connections`
    public var noConnections = "No active connections"
    /// `active_connections`
    public var activeConnections = "connections"
    /// `no_advertisements_found`
    public var noAdvertisementsFound = "No matching Bluetooth advertisements found"
    /// `no_connection_slot_allocations`
    public var noConnectionSlotAllocations = "Can listen for Bluetooth broadcasts but cannot connect to devices"
    /// `no_connection_slots`
    public var noConnectionSlots = "No connection slots"
    /// `no_scanner_state_available`
    public var noScannerStateAvailable = "No scanner state available"
    /// `scanner_state_unknown`
    public var scannerStateUnknown = "State unknown"
    /// `scanning_mode_none`
    public var scanningModeNone = "none"
    /// `scanning_mode_active`
    public var scanningModeActive = "active"
    /// `scanning_mode_passive`
    public var scanningModePassive = "passive"
    /// `scanning_mode_active_label`
    public var scanningModeActiveLabel = "Active scanning"
    /// `scanning_mode_passive_label`
    public var scanningModePassiveLabel = "Passive scanning"
    /// `scanning_mode_auto_with_current`: "Auto ({current})"
    public var scanningModeAutoWithCurrent: (String) -> String = { "Auto (\($0))" }
    /// `scanning_mode_none_label`
    public var scanningModeNoneLabel = "No scanning"
    /// `scanner_mode_mismatch`
    public var scannerModeMismatch: (_ name: String, _ requested: String, _ current: String) -> String = {
        "\($0) requested \($1) mode but is operating in \($2) mode. The scanner is in a bad state and needs to "
            + "be power cycled."
    }
    /// `scanner_mode_mismatch_remote`
    public var scannerModeMismatchRemote = "For proxies: reboot the device"
    /// `scanner_mode_mismatch_usb`
    public var scannerModeMismatchUSB = "For USB adapters: unplug and plug back in"
    /// `scanner_mode_mismatch_uart`
    public var scannerModeMismatchUART =
        "For UART/onboard adapters: power down the system completely and power it back up"
    /// `address`
    public var address = "Address"
    /// `name`
    public var name = "Name"
    /// `source`
    public var source = "Source"
    /// `rssi`
    public var rssi = "RSSI"
    /// `source_address`
    public var sourceAddress = "Source address"
    /// `updated`
    public var updated = "Updated"
    /// `device`
    public var device = "Device"
    /// `device_information`
    public var deviceInformation = "Device information"
    /// `open_device`
    public var openDevice = "Open device"
    /// `advertisement_data`
    public var advertisementData = "Advertisement data"
    /// `manufacturer_data`
    public var manufacturerData = "Manufacturer data"
    /// `service_data`
    public var serviceData = "Service data"
    /// `service_uuids`
    public var serviceUUIDs = "Service UUIDs"
    /// `raw_advertisement`
    public var rawAdvertisement = "Raw advertisement"
    /// `copy_to_clipboard` (`ui.panel.config.automation.editor.copy_to_clipboard`)
    public var copyToClipboard = "Copy to clipboard"
    /// `area`
    public var area = "Area"
    /// `scanners`
    public var scanners = "Scanners"
    /// `known_devices`
    public var knownDevices = "Known devices"
    /// `unknown_devices`
    public var unknownDevices = "Unknown devices"
    /// `ui.common.retry`
    public var retry = "Retry"
    /// `ui.common.unknown_error`
    public var unknownError = "Unknown error"
    /// `ui.common.enable`
    public var enable = "Enable"
    /// `ui.panel.config.integrations.config_entry.enable_restart_confirm`
    public var enableRestartConfirm = "Restart Home Assistant to finish enabling this integration"
    /// `ui.panel.config.integrations.config_entry.disable_error`
    public var enableError = "Enabling or disabling of the integration failed"
    /// The Home Assistant node of the network's map (`CORE_SOURCE_LABEL`).
    public var core = "Home Assistant"

    public init() {}
}
