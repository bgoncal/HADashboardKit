import HADashboardRuntimeKit
import Testing

/// Where the frontend's automation editor went, by the path its web view has.
struct AutomationWebEditorLocationTests {
    @Test(arguments: [
        ("/config/automation/edit/1700000000001", AutomationsRoute.automationEditor(id: "1700000000001")),
        ("/config/automation/edit/new", .automationEditor(id: nil)),
        ("/config/automation/show/automation.leave_home", .automationShow(entityId: "automation.leave_home")),
        ("/config/automation/trace/17?run_id=2", .automationTrace(id: "17", runId: "2")),
    ])
    func anAutomationsOwnPagesStayInTheEditor(path: String, route: AutomationsRoute) {
        #expect(AutomationWebEditorLocation(path: path) == .automation(route))
    }

    @Test(arguments: ["/config/automation", "/config/automation/", "/config/automation/dashboard?category=a"])
    func theListIsWhereTheEditorsBackButtonLeads(path: String) {
        #expect(AutomationWebEditorLocation(path: path) == .list)
    }

    @Test(arguments: ["", "/", "/auth/authorize", "/?external_auth=1"])
    func theFrontendIsStillStarting(path: String) {
        #expect(AutomationWebEditorLocation(path: path) == .starting)
    }

    @Test(arguments: [
        "/config/script/edit/a", "/config/blueprint/dashboard", "/lovelace/0", "/config/devices/device/a",
    ])
    func anyOtherPageIsElsewhere(path: String) {
        #expect(AutomationWebEditorLocation(path: path) == .elsewhere(path: path))
    }
}
