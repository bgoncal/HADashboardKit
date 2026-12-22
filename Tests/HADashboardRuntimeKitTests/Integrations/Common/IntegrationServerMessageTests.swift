import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a request is on the wire.
struct IntegrationServerMessageTests {
    @Test func aCommandIsItsFieldsWithItsType() {
        let message = IntegrationServerMessage.command(type: "zha/device", data: ["ieee": "00:11"])
        #expect(message.commandType == "zha/device")
        #expect(message.data == ["ieee": "00:11"])
        #expect(message.webSocketMessage == ["type": "zha/device", "ieee": "00:11"])
    }

    @Test func anActionIsACallServiceMessage() {
        let message = IntegrationServerMessage.action(
            domain: "mqtt",
            service: "publish",
            data: ["topic": "a/b", "payload": "1"],
            target: nil,
            returnsResponse: false
        )
        #expect(message.commandType == nil)
        #expect(message.webSocketMessage == [
            "type": "call_service", "domain": "mqtt", "service": "publish",
            "service_data": ["topic": "a/b", "payload": "1"], "return_response": false,
        ])
        let targeted = IntegrationServerMessage.action(
            domain: "zha",
            service: "remove",
            data: [:],
            target: ["device_id": "abc"],
            returnsResponse: true
        )
        #expect(targeted.webSocketMessage?["target"] == ["device_id": "abc"])
        #expect(targeted.webSocketMessage?["return_response"] == true)
    }

    @Test func aRESTCallHasNoWebSocketMessage() {
        let message = IntegrationServerMessage.rest(method: .post, path: "/api/zwave_js/firmware/upload/abc", body: nil)
        #expect(message.webSocketMessage == nil)
        #expect(message.data == [:])
        #expect(IntegrationRESTMethod.allCases.map(\.rawValue) == ["GET", "POST", "DELETE"])
    }

    @Test func theCommonRequestAsksForADomainsEntries() {
        let request = IntegrationsServerRequest.common(.configEntries(domain: "zwave_js"))
        #expect(request.message == .command(type: "config_entries/get", data: ["domain": "zwave_js"]))
        #expect(!request.changesServer)
        #expect(!request.isDestructive)
    }
}
