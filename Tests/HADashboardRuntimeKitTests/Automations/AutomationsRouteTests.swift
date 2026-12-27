import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The frontend's addresses of the editors, traces and blueprints, read and written back.
struct AutomationsRouteTests {
    @Test(arguments: [
        ("/config/automation/edit/1700000000001", AutomationsRoute.automationEditor(id: "1700000000001")),
        ("/config/automation/edit/new", .automationEditor(id: nil)),
        ("/config/automation/edit/new?expanded=1", .automationEditor(id: nil, isExpanded: true)),
        ("/config/automation/show/automation.night", .automationShow(entityId: "automation.night")),
        ("/config/automation/trace/1700000000001", .automationTrace(id: "1700000000001")),
        ("/config/automation/trace/1700000000001?run_id=abc", .automationTrace(id: "1700000000001", runId: "abc")),
        ("/config/script/edit/good_night", .scriptEditor(id: "good_night")),
        ("/config/script/edit/new", .scriptEditor(id: nil)),
        ("/config/script/show/script.good_night", .scriptShow(entityId: "script.good_night")),
        ("/config/script/trace/good_night?run_id=abc", .scriptTrace(id: "good_night", runId: "abc")),
        ("/config/scene/edit/1700000000010", .sceneEditor(id: "1700000000010")),
        ("/config/scene/edit/new", .sceneEditor(id: nil)),
        ("/config/blueprint/dashboard", .blueprints),
        ("/config/blueprint/dashboard/import", .blueprintImport(url: nil)),
        (
            "/config/blueprint/edit/homeassistant/motion_light.yaml",
            .blueprintEditor(path: "homeassistant/motion_light.yaml")
        ),
    ])
    func anAddressIsReadAndWrittenBack(address: String, route: AutomationsRoute) {
        #expect(AutomationsRoute(address: address) == route)
        #expect(route.address == address)
    }

    @Test(arguments: [
        ("/config/automation/edit/new", true),
        ("/config/automation/edit/1700000000001", true),
        ("/config/script/edit/good_night", true),
        ("/config/scene/edit/1700000000010", true),
        ("/config/automation/show/automation.night", false),
        ("/config/automation/trace/1700000000001", false),
        ("/config/script/show/script.good_night", false),
        ("/config/script/trace/good_night", false),
        ("/config/blueprint/dashboard", false),
        ("/config/blueprint/dashboard/import", false),
        ("/config/blueprint/edit/homeassistant/motion_light.yaml", false),
    ])
    func onlyWhatEditsAnAutomationAScriptOrASceneIsAnEditor(address: String, isEditor: Bool) throws {
        #expect(try #require(AutomationsRoute(address: address)).isEditor == isEditor)
    }

    @Test func theBareBlueprintAddressIsTheList() {
        #expect(AutomationsRoute(address: "/config/blueprint") == .blueprints)
        #expect(AutomationsRoute(address: "/config/blueprint/") == .blueprints)
    }

    @Test func theImportAddressCarriesTheBlueprintsURL() throws {
        let url = "https://github.com/home-assistant/core/blob/dev/a.yaml"
        let address = "/config/blueprint/dashboard/import?blueprint_url=https%3A%2F%2Fgithub.com%2Fhome-assistant%2F"
            + "core%2Fblob%2Fdev%2Fa.yaml"
        #expect(AutomationsRoute(address: address) == .blueprintImport(url: url))
        let written = try #require(URLComponents(string: AutomationsRoute.blueprintImport(url: url).address))
        #expect(written.path == "/config/blueprint/dashboard/import")
        #expect(written.queryItems == [URLQueryItem(name: "blueprint_url", value: url)])
    }

    @Test func aNewAutomationOpensOnTheElementAnEntityIsAddedAs() {
        // What the entity details' "Add to" leads to (`DashboardAddToElement.path`).
        let address = DashboardAddToElement.automationTrigger.path(forEntityId: "light.ceiling")
        let add = AutomationsAddElement(kind: .trigger, entityId: "light.ceiling")
        #expect(AutomationsRoute(address: address) == .automationEditor(id: nil, add: add))
        #expect(AutomationsRoute.automationEditor(id: nil, add: add).address == address)
        #expect(add.target == ["entity_id": "light.ceiling"])

        let script = DashboardAddToElement.scriptAction.path(forEntityId: "light.ceiling")
        #expect(AutomationsRoute(address: script)
            == .scriptEditor(id: nil, add: AutomationsAddElement(kind: .action, entityId: "light.ceiling")))
    }

    @Test func theTargetIsTheEntityThenTheDeviceThenTheArea() {
        let route = AutomationsRoute(
            address: "/config/automation/edit/new?add_automation_element=action&target_device_id=d1&target_area_id=a1"
        )
        let add = AutomationsAddElement(kind: .action, deviceId: "d1", areaId: "a1")
        #expect(route == .automationEditor(id: nil, add: add))
        #expect(add.target == ["device_id": "d1"])
        #expect(AutomationsAddElement(kind: .condition, areaId: "a1").target == ["area_id": "a1"])
        #expect(AutomationsAddElement(kind: .condition).target == nil)
    }

    @Test func theAddQueryOnlyCountsForANewOne() {
        let address = "/config/automation/edit/17?add_automation_element=trigger&target_entity_id=light.a"
        #expect(AutomationsRoute(address: address) == .automationEditor(id: "17"))
        #expect(AutomationsRoute(address: "/config/automation/edit/new?add_automation_element=sensor")
            == .automationEditor(id: nil))
    }

    @Test(arguments: [
        "/config/automation", "/config/automation/dashboard", "/config/script/dashboard", "/config/scene",
        "/config/scene/dashboard", "/config/automation/edit", "/config/scene/show/scene.a", "/config/scene/trace/1",
        "/config/blueprint/dashboard/export", "/config/devices/device/abc", "/profile", "",
    ])
    func anyOtherAddressIsNoneOfThesePages(address: String) {
        #expect(AutomationsRoute(address: address) == nil)
    }

    @Test func anEntityLeadsToItsEditor() {
        #expect(AutomationsRoute.editor(entityId: "automation.night", configId: "17") == .automationEditor(id: "17"))
        #expect(AutomationsRoute.editor(entityId: "automation.night", configId: nil)
            == .automationShow(entityId: "automation.night"))
        #expect(AutomationsRoute
            .editor(entityId: "script.good_night", configId: nil) == .scriptEditor(id: "good_night"))
        #expect(AutomationsRoute.editor(entityId: "scene.movie", configId: "9") == .sceneEditor(id: "9"))
        #expect(AutomationsRoute.editor(entityId: "scene.movie", configId: nil) == nil)
        #expect(AutomationsRoute.editor(entityId: "light.a", configId: "1") == nil)
    }
}
