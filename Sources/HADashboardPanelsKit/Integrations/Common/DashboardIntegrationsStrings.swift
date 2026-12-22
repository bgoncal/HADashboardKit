import Foundation

/// The words of the connectivity list and the integrations' panels, in English unless the host
/// hands translations in through ``SwiftUICore/EnvironmentValues/dashboardIntegrationsStrings``.
/// Each protocol's words are a struct of its own, under its name.
///
/// The English is the frontend's (`src/translations/en.json`), key by key.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word, which on a phone's main thread is the difference
/// between a form that opens and a stack that overflows.
public final class DashboardIntegrationsStrings {
    // MARK: The connectivity list (`ha-config-connectivity`)

    /// `ui.panel.config.dashboard.connectivity.main`
    public var connectivityTitle = "Connectivity"
    /// `ui.panel.config.dashboard.connectivity.secondary`
    public var connectivityDescription = "Communication protocols and radios for your devices"
    /// `ui.panel.config.dashboard.<page>.main`
    public var pageTitle: (ConnectivityPage) -> String = { page in
        switch page {
        case .matter: "Matter"
        case .zha: "Zigbee"
        case .zwaveJS: "Z-Wave"
        case .knx: "KNX"
        case .lorawan: "LoRaWAN"
        case .mqtt: "MQTT"
        case .thread: "Thread"
        case .bluetooth: "Bluetooth"
        case .serial: "Serial"
        case .modbus: "Modbus"
        case .infrared: "Infrared"
        case .radioFrequency: "Radio frequency"
        case .insteon: "Insteon"
        case .tags: "Tags"
        }
    }
    /// `ui.panel.config.dashboard.<page>.secondary`
    public var pageDescription: (ConnectivityPage) -> String = { page in
        switch page {
        case .matter: "Cross-vendor smart home standard"
        case .zha: "Low-power mesh network"
        case .zwaveJS: "Sub-GHz mesh protocol"
        case .knx: "Building automation standard"
        case .lorawan: "Long-range wireless devices and connections"
        case .mqtt: "Lightweight network protocol designed for IoT devices"
        case .thread: "Mesh network for Matter, ESPHome, and other IoT devices"
        case .bluetooth: "Local adapters or network proxies for BLE devices"
        case .serial: "Serial ports and the integrations and apps using them"
        case .modbus: "Industrial devices sharing a serial or network link"
        case .infrared: "Control anything with a remote."
        case .radioFrequency: "Control radio-based devices."
        case .insteon: "Dual-mesh home automation"
        case .tags: "Set up NFC tags and QR codes"
        }
    }

    // MARK: Shared by the panels

    /// What a page says when what it reads could not be read and the server gave no reason.
    public var failedToLoad = "Failed to load"
    /// `ui.common.yes`
    public var yes = "Yes"
    /// `ui.common.no`
    public var no = "No"
    /// `ui.common.save`
    public var save = "Save"
    /// `ui.common.delete`
    public var delete = "Delete"
    /// `ui.common.remove`
    public var remove = "Remove"
    /// `ui.common.refresh`
    public var refresh = "Refresh"
    /// `ui.common.continue`
    public var continueLabel = "Continue"
    /// `ui.common.back`
    public var back = "Back"
    /// `ui.common.next`
    public var next = "Next"
    /// `ui.common.done`
    public var done = "Done"
    /// `ui.common.copy`
    public var copy = "Copy"
    /// `ui.common.unknown`
    public var unknown = "Unknown"
    /// `ui.common.search`
    public var search = "Search"
    /// `ui.common.name`
    public var name = "Name"
    /// `ui.common.menu`
    public var menu = "Menu"
    /// `ui.common.submit`
    public var submit = "Submit"
    /// `ui.common.and`
    public var and = "and"

    // MARK: An integration's page and a device's page (`ha-config-integration-page`, `integration-elements`)

    /// `ui.panel.config.integrations.integration_page.open_config_panel`
    public var integrationPageOpenConfigPanel: (String) -> String = { name in
        "\(name) settings"
    }
    /// `ui.panel.config.integrations.integration_page.add_device`
    public var integrationPageAddDevice = "Add device"
    /// `ui.panel.config.integrations.config_flow.missing_zwave_zigbee_title`
    public var configFlowMissingTitle: (String) -> String = { integration in
        "\(integration) is not set up"
    }
    /// `ui.panel.config.integrations.config_flow.missing_zwave_zigbee`: the brand, the words of
    /// the link to the supported hardware, the integration.
    public var configFlowMissingZwaveZigbee: (String, String, String) -> String = { brand, hardware, integration in
        "To add a \(brand) device, you first need \(hardware) and the \(integration) integration set up. "
            + "If you already have the hardware then you can proceed with the setup of \(integration)."
    }
    /// `ui.panel.config.integrations.config_flow.missing_matter`: the brand, the integration, the
    /// words of the link to the supported hardware.
    public var configFlowMissingMatter: (String, String, String) -> String = { brand, integration, hardware in
        "To add a \(brand) device, you first need the \(integration) integration and \(hardware). "
            + "Do you want to proceed with the setup of \(integration)?"
    }
    /// `ui.panel.config.integrations.config_flow.supported_hardware`
    public var configFlowSupportedHardware = "supported hardware"
    /// `ui.panel.config.integrations.config_flow.proceed`
    public var configFlowProceed = "Proceed"

    // MARK: The protocols

    public var zha = DashboardZHAStrings()
    public var zwaveJS = DashboardZWaveJSStrings()
    public var matter = DashboardMatterStrings()
    public var thread = DashboardThreadStrings()
    public var bluetooth = DashboardBluetoothStrings()
    public var mqtt = DashboardMQTTStrings()
    public var lorawan = DashboardLoRaWANStrings()
    public var infrared = DashboardInfraredStrings()
    public var radioFrequency = DashboardRadioFrequencyStrings()
    public var serial = DashboardSerialStrings()
    public var modbus = DashboardModbusStrings()

    public init() {}
}
