import Foundation

/// What MQTT knows of a device (`MQTTDeviceDebugInfo`): for each of its entities and triggers,
/// the discovery it came from, and for the entities the last messages on the topics they listen
/// to and publish on.
public struct MQTTDeviceDebugInfo: Equatable, Sendable {
    /// The messages kept for one topic (`MQTTTopicDebugInfo`).
    public struct Topic: Equatable, Sendable, Identifiable {
        public var topic: String
        public var messages: [MQTTMessage]

        public var id: String { topic }
    }

    /// Where something was discovered: the topic, and the payload as text (`MQTTDiscoveryDebugInfo`).
    public struct Discovery: Equatable, Sendable {
        public var topic: String
        /// The discovery configuration as JSON; empty for something that was not discovered.
        public var payload: String
    }

    public struct Entity: Equatable, Sendable, Identifiable {
        public var entityId: String
        public var discovery: Discovery?
        public var subscriptions: [Topic]
        public var transmitted: [Topic]

        public var id: String { entityId }
    }

    public var entities: [Entity]
    public var triggers: [Discovery]

    public init(entities: [Entity] = [], triggers: [Discovery] = []) {
        self.entities = entities
        self.triggers = triggers
    }

    public init(value: HADashboardValue) {
        self.init(
            entities: (value["entities"]?.arrayValue ?? []).map { entity in
                Entity(
                    entityId: entity["entity_id"]?.stringValue ?? "",
                    discovery: entity["discovery_data"].flatMap(Self.discovery),
                    subscriptions: Self.topics(entity["subscriptions"]),
                    transmitted: Self.topics(entity["transmitted"])
                )
            },
            triggers: (value["triggers"]?.arrayValue ?? []).compactMap { $0["discovery_data"].flatMap(Self.discovery) }
        )
    }

    private static func discovery(_ value: HADashboardValue) -> Discovery? {
        guard let topic = value["topic"]?.stringValue else {
            return nil
        }
        let payload = value["payload"]
        return Discovery(topic: topic, payload: payload?.stringValue ?? payload.map(MQTTMessage.json) ?? "")
    }

    private static func topics(_ value: HADashboardValue?) -> [Topic] {
        (value?.arrayValue ?? []).map { topic in
            Topic(
                topic: topic["topic"]?.stringValue ?? "",
                messages: (topic["messages"]?.arrayValue ?? []).map(MQTTMessage.init(value:))
            )
        }
    }
}
