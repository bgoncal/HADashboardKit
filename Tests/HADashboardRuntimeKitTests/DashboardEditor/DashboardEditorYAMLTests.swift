import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

struct DashboardEditorYAMLTests {
    @Test
    func whatIsWrittenComesBackAsItWas() {
        let card: HADashboardValue = [
            "type": "custom:my-card",
            "name": .null,
            "empty": "",
            "number": "01",
            "yes": "on",
            "text": "Two\nlines: # not a comment",
            "size": 1.5,
            "nested": [["entity": "light.a", "tap_action": ["action": "none"]], [], [:]],
        ]
        #expect(DashboardEditorYAML.result(of: AutomationYAML.string(from: card), kind: .card) == .success(card))
    }

    @Test
    func aCardSaysWhichItIs() {
        #expect(DashboardEditorYAML.result(of: "entity: light.a", kind: .card) == .failure(.missingType))
        #expect(DashboardEditorYAML.result(of: "type: ''", kind: .card) == .failure(.missingType))
        #expect(DashboardEditorYAML.result(of: "entity: light.a", kind: .badge) == .success(["entity": "light.a"]))
        #expect(DashboardEditorYAML.result(of: "cards: []", kind: .section) == .success(["cards": []]))
    }

    @Test
    func aBadgeMayBeItsEntity() {
        #expect(DashboardEditorYAML.result(of: "light.a", kind: .badge) == .success("light.a"))
        #expect(DashboardEditorYAML.result(of: "light.a", kind: .card) == .failure(.invalid))
    }

    @Test(arguments: ["", "- a", "type: [", "type: tile\n  entity: b"])
    func whatIsNoConfigurationIsRefused(text: String) {
        #expect(DashboardEditorYAML.result(of: text, kind: .card) == .failure(.invalid))
    }
}
