import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the system's pages send the server, field by field, as the frontend sends it.
struct SystemServerRequestTests {
    @Test func aReadingIsSentWithNoFields() {
        #expect(SystemServerRequest.coreConfiguration.data == [:])
        #expect(SystemServerRequest.systemLog.data == [:])
        #expect(SystemServerRequest.createBackup.data == [:])
        #expect(SystemServerRequest.integrationSetups.data == [:])
    }

    @Test func theSupervisorIsAskedForAnEndpoint() {
        #expect(SystemServerRequest.supervisor(.host).data == ["endpoint": "/host/info", "method": "get"])
        #expect(SupervisorEndpoint.allCases.map(\.rawValue) == [
            "/host/info", "/os/info", "/hardware/info", "/supervisor/info", "/info",
        ])
    }

    @Test func anActionWithoutAnAnswerIsOneStep() {
        let request = SystemServerRequest.performAction(
            domain: "light",
            service: "turn_on",
            data: ["brightness_pct": 47],
            target: ["entity_id": "light.ceiling"],
            returnsResponse: false
        )
        #expect(request.data == ["sequence": [[
            "action": "light.turn_on",
            "data": ["brightness_pct": 47],
            "target": ["entity_id": "light.ceiling"],
        ]]])
    }

    @Test func anActionThatAnswersStopsOnItsAnswer() {
        let request = SystemServerRequest.performAction(
            domain: "weather",
            service: "get_forecasts",
            data: ["type": "daily"],
            target: nil,
            returnsResponse: true
        )
        #expect(request.data == ["sequence": [
            ["action": "weather.get_forecasts", "data": ["type": "daily"], "response_variable": "service_result"],
            ["stop": "done", "response_variable": "service_result"],
        ]])
    }

    @Test func emptyDataAndTargetAreLeftOut() {
        let request = SystemServerRequest.performAction(
            domain: "homeassistant",
            service: "restart",
            data: [:],
            target: [:],
            returnsResponse: false
        )
        #expect(request.data == ["sequence": [["action": "homeassistant.restart"]]])
    }

    @Test func otherRequestsCarryTheirFields() {
        #expect(SystemServerRequest.databaseUsage(refresh: true).data == ["refresh": true])
        #expect(SystemServerRequest.fireEvent(type: "my_event", data: ["a": 1]).data == [
            "event_type": "my_event", "event_data": ["a": 1],
        ])
        #expect(SystemServerRequest.setAnalytics(AnalyticsPreferences(base: true, usage: false)).data == [
            "preferences": ["base": true, "usage": false],
        ])
        #expect(SystemServerRequest.statisticIds.data == ["statistic_type": .null])
        #expect(SystemServerRequest.setLocationName("Cabin").data == ["location_name": "Cabin"])
    }
}
