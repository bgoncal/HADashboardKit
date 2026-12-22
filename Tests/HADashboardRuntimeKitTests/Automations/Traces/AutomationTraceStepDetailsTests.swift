import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a step's details say, against the frontend's `ha-trace-path-details`.
struct AutomationTraceStepDetailsTests {
    private static let start = Date(timeIntervalSince1970: 1_797_847_200)

    private static func describe(_ value: HADashboardValue, _ kind: AutomationElementKind) -> String {
        let name = value["action"]?.stringValue ?? value["condition"]?.stringValue ?? value.stringValue ?? "?"
        return "\(kind.rawValue): \(name)"
    }

    private func details(_ trace: AutomationTrace, _ path: String) -> AutomationTraceStepDetails {
        AutomationTraceStepDetails(trace: trace, path: path, describe: Self.describe)
    }

    @Test func aConditionsDetailsHoldWhatIsTracedUnderIt() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.failedConditions))
        #expect(trace.nodePaths == ["trigger/0", "condition/0"])
        let condition = details(trace, "condition/0")
        #expect(condition.message == nil)
        #expect(!condition.showsNotTriggeredNotice)
        #expect(condition.config?["entity_id"] == "input_boolean.vacation_mode")
        #expect(condition.parts.map(\.heading) == ["condition: state", "entity_id/0"])
        #expect(condition.parts.map(\.isMainHeading) == [true, false])
        #expect(condition.parts.map(\.result) == [
            ["result": false], ["result": false, "state": "off", "wanted_state": "on"],
        ])
        #expect(condition.parts.map(\.tracedEntityId) == [nil, "input_boolean.vacation_mode"])
        #expect(condition.parts.map(\.iteration) == [nil, nil])
        #expect(condition.parts.map(\.nestedCondition) == [nil, nil])
        #expect(condition.variables.map(\.variables) == [nil])

        let trigger = details(trace, "trigger/0")
        #expect(trigger.parts.map(\.heading) == ["trigger: ?"])
        #expect(trigger.variables.first?.variables?["trigger"]?["platform"] == "state")
        #expect(trigger.config == ["trigger": "state", "entity_id": "binary_sensor.front_door", "to": "on"])
    }

    @Test func aStepThatDidNotRunSaysSo() throws {
        let trace = try #require(AutomationTrace(AutomationTraceFixtures.failedConditions))
        let action = details(trace, "action/0")
        #expect(action.message == "This step was not executed and so no further trace information is available.")
        #expect(action.parts.isEmpty)
        #expect(action.variables.isEmpty)
        #expect(action.config?["action"] == "persistent_notification.create")
        #expect(details(trace, "action/7").config == nil)
    }

    @Test func aStepIsCalledByItsAliasAndAnOptionByItsNumber() {
        let config: HADashboardValue = [
            "actions": [
                [
                    "alias": "Pick a scene",
                    "choose": [["conditions": [["condition": "sun"], "{{ x }}"], "sequence": [["action": "a.b"]]]],
                    "default": [["action": "c.d"]],
                ],
            ],
        ]
        let step: (String, Double, HADashboardValue?) -> (String, [AutomationTraceStep]) = { path, offset, result in
            (path, [AutomationTraceStep(path: path, timestamp: Self.start.addingTimeInterval(offset), result: result)])
        }
        let summary = AutomationTraceSummary(
            domain: .automation,
            itemId: "1",
            runId: "r",
            state: .stopped,
            start: Self.start
        )
        let taken = AutomationTrace(
            summary: summary,
            steps: Dictionary(uniqueKeysWithValues: [
                step("action/0", 0.001, ["choice": 0]),
                step("action/0/choose/0", 0.002, ["result": true]),
                step("action/0/choose/0/conditions/0", 0.003, ["result": true]),
                step("action/0/choose/0/conditions/1", 0.004, ["result": true]),
                step("action/0/choose/0/sequence/0", 0.005, nil),
            ]),
            config: config
        )
        #expect(taken.nodePaths == ["action/0", "action/0/choose/0", "action/0/choose/0/sequence/0"])
        #expect(details(taken, "action/0").parts.map(\.heading) == ["Pick a scene"])
        let option = details(taken, "action/0/choose/0")
        // The frontend numbers the option by the last part of its path.
        #expect(option.parts.map(\.heading) == ["Option 0", "conditions/0", "conditions/1"])
        #expect(option.parts.map(\.nestedCondition) == [nil, "condition: sun", "condition: {{ x }}"])
        #expect(details(taken, "action/0/choose/0/sequence/0").parts.map(\.heading) == ["action: a.b"])

        let byDefault = AutomationTrace(
            summary: summary,
            steps: Dictionary(uniqueKeysWithValues: [
                step("action/0", 0.001, ["choice": "default"]), step("action/0/default/0", 0.002, nil),
            ]),
            config: config
        )
        #expect(details(byDefault, "action/0/default").message
            == "The default action was executed because no options matched.")
        #expect(details(byDefault, "action/0/default/0").parts.map(\.heading) == ["action: c.d"])
    }

    @Test func everyTurnOfARepeatIsABlockAndADisabledStepIsMarked() {
        let config: HADashboardValue = ["sequence": [["repeat": ["count": 9, "sequence": [["action": "a.b"]]]]]]
        let turn: (Int, HADashboardValue?) -> AutomationTraceStep = { index, result in
            AutomationTraceStep(
                path: "sequence/0/repeat/sequence/0",
                timestamp: Self.start.addingTimeInterval(Double(index)),
                error: index == 9 ? "Boom" : nil,
                templateErrors: index == 9 ? ["undefined"] : [],
                changedVariables: ["repeat": ["index": .number(Double(index))]],
                result: result
            )
        }
        let trace = AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .script,
                itemId: "goodnight",
                runId: "r",
                state: .stopped,
                start: Self.start
            ),
            steps: [
                "sequence/0": [AutomationTraceStep(path: "sequence/0", timestamp: Self.start)],
                "sequence/0/repeat/sequence/0": [turn(8, ["enabled": false]), turn(9, nil)],
            ],
            config: config
        )
        let step = details(trace, "sequence/0/repeat/sequence/0")
        // A repeat keeps its last turns: the number is the one the trace recorded.
        #expect(step.parts.map(\.iteration) == [8, 9])
        #expect(step.parts.map(\.isDisabled) == [true, false])
        #expect(step.parts.map(\.error) == [nil, "Boom"])
        #expect(step.parts.map(\.templateErrors) == [[], ["undefined"]])
        #expect(step.parts.map(\.executed) == [Self.start.addingTimeInterval(8), Self.start.addingTimeInterval(9)])
        #expect(step.variables.map(\.iteration) == [8, 9])
        #expect(step.variables.first?.variables == ["repeat": ["index": 8]])
    }

    @Test func theTriggerOfARunThatDidNotFireIsExplained() {
        let trace = AutomationTrace(
            summary: AutomationTraceSummary(
                domain: .automation, itemId: "1", runId: "r", state: .stopped, execution: .notTriggered,
                start: Self.start, isNotTriggered: true
            ),
            steps: ["trigger/0": [AutomationTraceStep(
                path: "trigger/0",
                timestamp: Self.start,
                result: ["reason": "for_not_elapsed"]
            )]],
            config: ["triggers": [["trigger": "state", "alias": "Door"]]]
        )
        let trigger = details(trace, "trigger/0")
        #expect(trigger.showsNotTriggeredNotice)
        #expect(trigger.parts.map(\.heading) == ["Door"])
        #expect(trigger.parts.first?.result == ["reason": "for_not_elapsed"])
        #expect(!details(trace, "action/0").showsNotTriggeredNotice)
    }
}
