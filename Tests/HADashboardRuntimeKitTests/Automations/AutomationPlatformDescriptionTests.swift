import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An integration's own trigger or condition, as the server describes it.
struct AutomationPlatformDescriptionTests {
    /// As `trigger_platforms/subscribe` describes one (Home Assistant 2026.12.3).
    private let message: HADashboardValue = [
        "light.brightness_crossed_threshold": [
            "fields": [
                "behavior": [
                    "required": true,
                    "default": "each",
                    "selector": ["automation_behavior": ["mode": "trigger"]],
                ],
                "for": ["required": true, "default": "00:00:00", "selector": ["duration": ["enable_second": true]]],
                "threshold": ["required": true, "selector": ["numeric_threshold": ["mode": "crossed"]]],
            ],
            "target": ["entity": [["domain": ["light"]]]],
        ],
        "sun": ["fields": .object([:])],
    ]

    @Test func aDescriptionHasItsTargetAndItsFieldsByKey() throws {
        let descriptions = AutomationPlatformDescription.descriptions(in: message)
        let light = try #require(descriptions["light.brightness_crossed_threshold"])
        let target: HADashboardValue = ["entity": [["domain": ["light"]]]]
        #expect(light.target == target)
        #expect(light.fields.map(\.name) == ["behavior", "for", "threshold"])
        #expect(light.fields.filter(\.isRequired).count == 3)
        #expect(light.defaults["behavior"] == "each")
        #expect(light.defaults["for"] == "00:00:00")
        #expect(light.domain == "light")
        #expect(light.name == "brightness_crossed_threshold")
        #expect(light.translationKey(category: "triggers", "fields.for.name")
            == "component.light.triggers.brightness_crossed_threshold.fields.for.name")
        let sun = try #require(descriptions["sun"])
        #expect(sun.target == nil)
        #expect(sun.fields.isEmpty)
        #expect(sun.domain == "sun")
        #expect(sun.name == "_")
    }

    @Test func theBehaviourIsAChoiceBetweenItsBehaviours() throws {
        let light = try #require(AutomationPlatformDescription.descriptions(in: message)[
            "light.brightness_crossed_threshold"
        ])
        guard case let .selector(.select(select)) = light.fields[0].kind else {
            Issue.record("the behaviour is picked from a list")
            return
        }
        #expect(select.options.map(\.value) == ["each", "first", "all"])
        #expect(select.translationKey == "behavior_trigger")
        #expect(AutomationPlatformDescription.behaviors(mode: "condition") == ["any", "all"])
        let words = AutomationsElementStrings()
        #expect(words.optionLabels["behavior_trigger.first"] == "First")
        #expect(words.optionLabels["behavior_condition.any"] == "Any")
    }
}
