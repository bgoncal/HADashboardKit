import Foundation

/// What the MQTT panel follows on the server, one case per subscription, with the fields the
/// frontend sends.
public enum MQTTServerSubscription: IntegrationPanelSubscription {
    /// `mqtt/subscribe`: the messages published on a topic (wildcards allowed) from now on, each
    /// read as an ``MQTTMessage``. The QoS is left out when none is chosen.
    case topic(String, qos: Int?)

    /// The levels of quality of service the panel offers.
    public static let qosLevels = [0, 1, 2]

    public var message: IntegrationServerMessage {
        switch self {
        case let .topic(topic, qos):
            var data: [String: HADashboardValue] = ["topic": .string(topic)]
            if let qos {
                data["qos"] = .number(Double(qos))
            }
            return .command(type: "mqtt/subscribe", data: .object(data))
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
