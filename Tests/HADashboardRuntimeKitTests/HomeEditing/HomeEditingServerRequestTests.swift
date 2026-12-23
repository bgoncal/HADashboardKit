import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the editors around the home dashboard send the server, as the frontend's
/// `src/data/frontend.ts` sends it.
struct HomeEditingServerRequestTests {
    @Test func systemDataIsReadAndSavedUnderAKey() {
        #expect(HomeEditingServerRequest.systemData(.home).message == [
            "type": "frontend/get_system_data", "key": "home",
        ])
        #expect(HomeEditingServerRequest.systemData(.core).message == [
            "type": "frontend/get_system_data", "key": "core",
        ])
        #expect(HomeEditingServerRequest.saveSystemData(.security, ["hidden": ["lock.front"]]).message == [
            "type": "frontend/set_system_data", "key": "security", "value": ["hidden": ["lock.front"]],
        ])
        #expect(HomeEditingServerRequest.panels.message == ["type": "get_panels"])
    }

    @Test func thePagesOfTheDashboardsAndTheAppsAreRead() {
        #expect(HomeEditingServerRequest.dashboardConfiguration(urlPath: "my-home").message == [
            "type": "lovelace/config", "url_path": "my-home", "force": false,
        ])
        #expect(HomeEditingServerRequest.dashboardConfiguration(urlPath: "lovelace").message == [
            "type": "lovelace/config", "url_path": .null, "force": false,
        ])
        #expect(HomeEditingServerRequest.appPanels.message == [
            "type": "supervisor/api", "endpoint": "/ingress/panels", "method": "get",
        ])
    }

    @Test func onlyASaveChangesTheServerAndNeedsAnAdministrator() {
        let save = HomeEditingServerRequest.saveSystemData(.home, [:])
        #expect(save.changesServer)
        #expect(save.requiresAdmin)
        #expect(!save.isDestructive)
        for read in [
            HomeEditingServerRequest.systemData(.home), .panels, .dashboardConfiguration(urlPath: "a"), .appPanels,
        ] {
            #expect(!read.changesServer)
            #expect(!read.requiresAdmin)
            #expect(!read.isDestructive)
        }
    }

    @Test func theKeysAreTheFrontends() {
        #expect(HomeEditingSystemDataKey.allCases.map(\.rawValue) == ["home", "security", "core"])
    }

    @Test func theSummariesAreTheFrontendsInItsOrder() {
        #expect(HomeShortcutSummaryKey.allCases.map(\.rawValue) == [
            "light", "climate", "security", "media_players", "maintenance", "weather", "energy", "unknown",
        ])
        #expect(HomeShortcutSummaryKey.defaults.count == 7)
        #expect(HomeShortcutSummaryKey.defaults.map(\.icon) == [
            "mdi:lamps", "mdi:home-thermometer", "mdi:security", "mdi:multimedia", "mdi:wrench",
            "mdi:weather-partly-cloudy", "mdi:lightning-bolt",
        ])
        #expect(HomeShortcutSummaryKey.defaults.map(\.color) == [
            "amber", "deep-orange", "blue-grey", "blue", "grey", "teal", "amber",
        ])
        #expect(HomeShortcutSummaryKey.unknown.icon == "mdi:help-circle-outline")
        #expect(HomeShortcutSummaryKey.unknown.color == "grey")
    }
}
