import Foundation

/// The words of the Modbus panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardModbusStrings {
    // MARK: `ui.panel.config.modbus`

    /// `ui.panel.config.modbus.title`
    public var title = "Modbus"
    /// `ui.panel.config.modbus.status_summary`
    public var statusSummary: (Int, Int) -> String = { units, total in
        "\((units == 1 ? "\(units) unit" : "\(units) units")) on \((total == 1 ? "\(total) connection" : "\(total) connections"))"
    }
    /// `ui.panel.config.modbus.connections`
    public var connections = "Connections"
    /// `ui.panel.config.modbus.connections_description`
    public var connectionsDescription =
        "Every integration talking to a Modbus device shares one connection to it. A hub configured "
            + "in YAML keeps a connection of its own."
    /// `ui.panel.config.modbus.configured_in_yaml`
    public var configuredInYaml = "Configured in YAML"
    /// `ui.panel.config.modbus.state_connected`
    public var stateConnected = "Connected"
    /// `ui.panel.config.modbus.state_not_connected`
    public var stateNotConnected = "Not connected"
    /// `ui.panel.config.modbus.state_open`
    public var stateOpen = "Open"
    /// `ui.panel.config.modbus.state_closed`
    public var stateClosed = "Closed"
    /// `ui.panel.config.modbus.no_connections`
    public var noConnections = "No Modbus connections"
    /// `ui.panel.config.modbus.no_connections_description`
    public var noConnectionsDescription =
        "A connection opens as soon as an integration starts talking to a Modbus device."
    /// `ui.panel.config.modbus.loading_error`
    public var loadingError = "Failed to load Modbus connections"
    /// `ui.panel.config.modbus.units`: "{count, plural,\n one {Unit {ids}}\n other {Units {ids}}\n}"
    public var units: (Int, String) -> String = { count, ids in
        "\((count == 1 ? "Unit \(ids)" : "Units \(ids)"))"
    }
    /// `ui.panel.config.modbus.view_serial_port`
    public var viewSerialPort = "View this port under Serial"
    /// `ui.panel.config.modbus.transport.tcp`
    public var transportTcp = "TCP"
    /// `ui.panel.config.modbus.transport.udp`
    public var transportUdp = "UDP"
    /// `ui.panel.config.modbus.transport.serial`
    public var transportSerial = "Serial"
    public init() {}
}
