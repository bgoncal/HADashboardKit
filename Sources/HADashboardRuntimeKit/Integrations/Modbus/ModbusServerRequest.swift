import Foundation

/// What the Modbus panel reads from the server (`src/data/modbus.ts`).
public enum ModbusServerRequest: IntegrationPanelRequest {
    /// `modbus/connections/list`: the connections to Modbus devices that are open, each with who
    /// holds it and the units they talk to.
    case connections
    /// `config_entries/get` with no filter, as the panel asks for it (`getConfigEntries(api)`), to
    /// name the integrations that hold a connection.
    case configEntries

    public var message: IntegrationServerMessage {
        switch self {
        case .connections: .command(type: "modbus/connections/list", data: [:])
        case .configEntries: .command(type: "config_entries/get", data: [:])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
