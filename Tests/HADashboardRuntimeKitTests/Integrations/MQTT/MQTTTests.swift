import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the MQTT panel sends and reads (`src/data/mqtt.ts`, `mqtt-config-panel.ts`).
struct MQTTTests {
    @Test func aPacketIsPublishedThroughAScriptOfOneStep() {
        let request = MQTTServerRequest.publish(topic: "home/lamp/set", payload: "{{ 1 + 1 }}", qos: 1, retain: true)
        #expect(request.message.webSocketMessage == [
            "type": "execute_script",
            "sequence": [[
                "action": "mqtt.publish",
                "data": ["topic": "home/lamp/set", "payload": "{{ 1 + 1 }}", "qos": 1, "retain": true],
            ]],
        ])
        #expect(request.changesServer)
        #expect(!request.isDestructive)
    }

    @Test func theReadingsAreSentAsTheFrontendSendsThem() {
        #expect(MQTTServerRequest.deviceDebugInfo(deviceId: "d1").message.webSocketMessage
            == ["type": "mqtt/device/debug_info", "device_id": "d1"])
        #expect(MQTTServerRequest.explorerStructure.message.webSocketMessage == ["type": "mqtt/explorer/structure"])
        #expect(MQTTServerRequest.explorerDetails(.entity("light.lamp")).message.webSocketMessage
            == ["type": "mqtt/explorer/details", "entity_id": "light.lamp"])
        #expect(MQTTServerRequest.explorerDetails(.device("d1")).message.webSocketMessage
            == ["type": "mqtt/explorer/details", "device_id": "d1"])
        #expect(MQTTServerRequest.explorerDetails(.artifact("a1")).message.webSocketMessage
            == ["type": "mqtt/explorer/details", "artifact_id": "a1"])
        #expect(!MQTTServerRequest.explorerStructure.changesServer)
        #expect(!IntegrationsServerRequest.mqtt(.deviceDebugInfo(deviceId: "d1")).changesServer)
    }

    @Test func aTopicIsListenedToWithItsQoSWhenOneIsChosen() {
        #expect(MQTTServerSubscription.topic("home/#", qos: 2).message.webSocketMessage
            == ["type": "mqtt/subscribe", "topic": "home/#", "qos": 2])
        #expect(MQTTServerSubscription.topic("home/#", qos: nil).message.webSocketMessage
            == ["type": "mqtt/subscribe", "topic": "home/#"])
        #expect(MQTTServerSubscription.qosLevels == [0, 1, 2])
        #expect(!MQTTServerSubscription.topic("a", qos: 0).changesServer)
    }

    @Test(arguments: [
        ("/config/mqtt", MQTTRoute.dashboard), ("/config/mqtt/dashboard", .dashboard),
        ("/config/mqtt/dashboard?config_entry=01X", .dashboard), ("/config/mqtt/visualization", .visualization),
    ])
    func anAddressIsRead(_ address: String, _ route: MQTTRoute) {
        #expect(MQTTRoute(address: address) == route)
        #expect(IntegrationsRoute(address: address) == .mqtt(route))
        #expect(MQTTRoute(address: route.address) == route)
        #expect(MQTTRoute(address: "/config/mqtt/made-up") == nil)
    }

    @Test func aMessageIsReadAndItsJSONFormatted() {
        let message = MQTTMessage(value: ["topic": "home/t", "payload": "{\"t\":21.5}", "qos": 1, "retain": true])
        #expect(message.topic == "home/t")
        #expect(message.qos == 1)
        #expect(message.retain)
        #expect(message.formattedPayload == "{\n    \"t\": 21.5\n}")
        // Numbers and strings are left as they were written; what is nested is indented again.
        #expect(MQTTMessage(topic: "a", payload: "{\"a\":[1,21.4,{\"b\":\"x/y: {z}\"}],\"c\":{},\"d\":[]}").formattedPayload == """
        {
            "a": [
                1,
                21.4,
                {
                    "b": "x/y: {z}"
                }
            ],
            "c": {},
            "d": []
        }
        """)
        #expect(MQTTMessage(topic: "a", payload: "ON").formattedPayload == "ON")
    }

    @Test func theListeningCardKeepsTheNewestThirty() {
        var messages: [MQTTMessage] = []
        for index in 0 ..< 40 {
            messages = MQTTMessage.keeping(MQTTMessage(topic: "t", payload: String(index)), before: messages)
        }
        #expect(messages.first?.payload == "39")
        // As the frontend's: a list longer than thirty is cut to twenty-nine before the new one,
        // so it holds thirty or thirty-one in turn.
        #expect(messages.count == 30)
        #expect(MQTTMessage.keeping(MQTTMessage(topic: "t", payload: "40"), before: messages).count == 31)
    }

    @Test func aDevicesDebugInfoIsRead() {
        let info = MQTTDeviceDebugInfo(value: [
            "entities": [[
                "entity_id": "light.lamp",
                "discovery_data": ["topic": "homeassistant/light/lamp/config", "payload": ["name": "Lamp"]],
                "subscriptions": [[
                    "topic": "home/lamp/state",
                    "messages": [["topic": "home/lamp/state", "payload": "ON", "qos": 0, "retain": false, "time": "2026-12-22T10:00:00+00:00"]],
                ]],
                "transmitted": [],
            ]],
            "triggers": [["discovery_data": ["topic": "homeassistant/device_automation/btn/config", "payload": ""]], ["discovery_data": .null]],
        ])
        #expect(info.entities.first?.entityId == "light.lamp")
        #expect(info.entities.first?.discovery?.payload.contains("\"name\" : \"Lamp\"") == true)
        #expect(info.entities.first?.subscriptions.first?.messages.first?.time == "2026-12-22T10:00:00+00:00")
        #expect(info.triggers.map(\.topic) == ["homeassistant/device_automation/btn/config"])
    }
}
