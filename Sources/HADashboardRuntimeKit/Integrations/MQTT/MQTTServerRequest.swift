import Foundation

/// What the MQTT panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends (`src/data/mqtt.ts`, `mqtt-config-panel.ts`).
public enum MQTTServerRequest: IntegrationPanelRequest {
    /// Publishes a packet, as the panel does: `execute_script` with the one step `mqtt.publish`
    /// (`callExecuteScript`), so the payload may be a template.
    case publish(topic: String, payload: String, qos: Int, retain: Bool)
    /// `mqtt/device/debug_info`: what a device's entities and triggers were discovered from, and
    /// the last messages they received and sent.
    case deviceDebugInfo(deviceId: String)
    /// `mqtt/explorer/structure`: the broker, and everything MQTT set up, by where it came from.
    case explorerStructure
    /// `mqtt/explorer/details` of an entity, a device or an artifact: its configuration and the
    /// messages kept for its topics.
    case explorerDetails(MQTTExplorerItem)

    public var message: IntegrationServerMessage {
        switch self {
        case let .publish(topic, payload, qos, retain):
            .command(type: "execute_script", data: ["sequence": [[
                "action": "mqtt.publish",
                "data": [
                    "topic": .string(topic), "payload": .string(payload), "qos": .number(Double(qos)),
                    "retain": .bool(retain),
                ],
            ]]])
        case let .deviceDebugInfo(deviceId):
            .command(type: "mqtt/device/debug_info", data: ["device_id": .string(deviceId)])
        case .explorerStructure:
            .command(type: "mqtt/explorer/structure", data: [:])
        case let .explorerDetails(item):
            .command(type: "mqtt/explorer/details", data: [.init(item.key): .string(item.id)])
        }
    }

    public var changesServer: Bool {
        switch self {
        case .publish: true
        case .deviceDebugInfo, .explorerStructure, .explorerDetails: false
        }
    }

    public var isDestructive: Bool {
        false
    }
}
