import HADashboardKit
import HADashboardRuntimeKit
import Testing

/// The configuration of a whole dashboard as text.
struct DashboardRawConfigurationTests {
    @Test func whatIsWrittenAndReadAgainIsTheSame() {
        let configuration: HADashboardValue = [
            "title": "Mine", "mystery": ["nothing": .null, "text": "yes", "number": "012"],
            "views": [["title": "One", "cards": [["type": "custom:card", "entities": []]]]],
        ]
        let text = DashboardRawConfiguration.text(of: configuration)
        #expect(DashboardRawConfiguration.result(of: text) == .success(configuration))
    }

    @Test func nothingIsNoConfiguration() {
        #expect(DashboardRawConfiguration.result(of: " \n") == .failure(.empty))
    }

    @Test func whatIsNoYAMLSaysWhy() {
        guard case let .failure(.yaml(problem)) = DashboardRawConfiguration.result(of: "views: [") else {
            Issue.record("It was read")
            return
        }
        #expect(!problem.isEmpty)
    }

    @Test(arguments: [
        ("just text", "Expected an object"),
        ("title: Mine", "At path: views -- Expected an array value"),
        ("views: 3", "At path: views -- Expected an array value"),
        ("views: [{title: One}, two]", "At path: views.1 -- Expected an object"),
        ("strategy: {}", "At path: strategy.type -- Expected a string"),
    ])
    func whatIsNoDashboardSaysWhy(_ text: String, _ problem: String) {
        #expect(DashboardRawConfiguration.result(of: text) == .failure(.invalid(problem)))
    }

    @Test func aStrategyNeedsNoViews() {
        #expect(DashboardRawConfiguration.result(of: "strategy: {type: home}")
            == .success(["strategy": ["type": "home"]]))
        #expect(DashboardRawConfiguration.result(of: "views: []") == .success(["views": []]))
    }

    @Test func aCommentIsFoundAndAColorIsNotTakenForOne() {
        #expect(DashboardRawConfiguration.hasComments("# mine\nviews: []"))
        #expect(DashboardRawConfiguration.hasComments("views: [] # none"))
        #expect(!DashboardRawConfiguration.hasComments("path: /a#b\nviews: []"))
    }

    @Test func resourcesAreNoticed() {
        #expect(DashboardRawConfiguration.namesResources(["resources": [], "views": []]))
        #expect(!DashboardRawConfiguration.namesResources(["views": []]))
    }
}
