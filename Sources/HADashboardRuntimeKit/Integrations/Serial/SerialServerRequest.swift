import Foundation

/// What the Serial panel reads from the server (`src/data/usb.ts`).
public enum SerialServerRequest: IntegrationPanelRequest {
    /// `usb/list_serial_ports` with `include_usage`: the serial ports, each with who uses it, the
    /// ones that are used but not connected among them.
    case ports

    public var message: IntegrationServerMessage {
        switch self {
        case .ports: .command(type: "usb/list_serial_ports", data: ["include_usage": true])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
