import Foundation

/// What the Modbus panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends.
public enum ModbusServerRequest: IntegrationPanelRequest {
    public var message: IntegrationServerMessage {
        switch self {}
    }

    public var changesServer: Bool {
        switch self {}
    }

    public var isDestructive: Bool {
        switch self {}
    }
}
