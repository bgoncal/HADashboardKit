import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

struct DashboardEditorAddressTests {
    @Test
    func theOverviewHasNoAddressInCommandsAndOneInEvents() {
        #expect(DashboardEditorAddress.urlPath(of: "lovelace") == nil)
        #expect(DashboardEditorAddress.urlPath(of: "mine") == "mine")
        #expect(DashboardEditorAddress.isAbout(["data": ["url_path": .null]], urlPath: nil))
        #expect(DashboardEditorAddress.isAbout(["data": ["url_path": "lovelace"]], urlPath: nil))
        #expect(!DashboardEditorAddress.isAbout(["data": ["url_path": "mine"]], urlPath: nil))
        #expect(DashboardEditorAddress.isAbout(["data": ["url_path": "mine"]], urlPath: "mine"))
    }

    @Test
    func aDashboardWrittenInYAMLIsKnownFromThePanels() {
        let panels: HADashboardValue = [
            "lovelace": ["config": ["mode": "yaml"]], "mine": ["config": ["mode": "storage"]],
        ]
        #expect(DashboardEditorAddress.mode(of: nil, panels: panels) == .yaml)
        #expect(DashboardEditorAddress.mode(of: "mine", panels: panels) == .storage)
        #expect(DashboardEditorAddress.mode(of: "gone", panels: panels) == .storage)
        #expect(DashboardEditorAddress.mode(of: nil, panels: nil) == .storage)
    }

    @Test
    func aCardCanOnlyGoToWhatTheServerKeeps() {
        let dashboards: HADashboardValue = [
            ["id": "a", "url_path": "a-storage", "title": "Mine", "mode": "storage"],
            ["id": "b", "url_path": "b-yaml", "title": "Written", "mode": "yaml"],
        ]
        let kept = DashboardEditorAddress.choices(
            dashboards: dashboards,
            panels: ["lovelace": ["config": ["mode": "storage"]]],
            overview: "Overview"
        )
        #expect(kept.map(\.address) == ["lovelace", "a-storage"])
        #expect(kept.map(\.title) == ["Overview", "Mine"])
        let written = DashboardEditorAddress.choices(
            dashboards: dashboards,
            panels: ["lovelace": ["config": ["mode": "yaml"]]],
            overview: "Overview"
        )
        #expect(written.map(\.address) == ["a-storage"])
    }
}
