import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A trace's paths read against the configuration, as the frontend's `getDataFromPath`,
/// `getNestedStepConfig`, `getTracedEntityId`, `isTriggerPath` and `waitTakenSlot` read them.
struct AutomationTracePathTests {
    private let config: HADashboardValue = [
        "triggers": [
            ["trigger": "state", "entity_id": "binary_sensor.door"],
            ["triggers": [["trigger": "sun", "event": "sunset"], ["trigger": "time", "at": "07:00:00"]]],
        ],
        "conditions": [["condition": "state", "entity_id": ["light.a", "light.b"], "state": "on"]],
        "actions": [
            ["action": "light.turn_on"],
            [
                "choose": [["alias": "Morning", "conditions": ["{{ true }}"], "sequence": [["action": "a.b"]]]],
                "default": [["action": "c.d"]],
            ],
            ["if": [["condition": "template", "value_template": "{{ x }}"]], "then": ["action": "e.f"]],
            ["parallel": [["action": "g.h"], ["sequence": [["action": "i.j"]]]]],
        ],
    ]

    private func data(_ path: String, in config: HADashboardValue? = nil) throws -> HADashboardValue? {
        try AutomationTracePath.data(in: config ?? self.config, at: path)
    }

    @Test func thePathsOfTheTopListsAreFollowed() throws {
        #expect(try data("trigger/0") == ["trigger": "state", "entity_id": "binary_sensor.door"])
        // Nested lists of triggers are counted flat.
        #expect(try data("trigger/2") == ["trigger": "time", "at": "07:00:00"])
        #expect(try data("condition/0")?["condition"] == "state")
        #expect(try data("action/0") == ["action": "light.turn_on"])
        #expect(try data("action/1/choose/0")?["alias"] == "Morning")
        #expect(try data("action/1/choose/0/sequence/0") == ["action": "a.b"])
        #expect(try data("action/1/default/0") == ["action": "c.d"])
        #expect(try data("action/1/choose/0/conditions/0") == "{{ true }}")
    }

    @Test func theOldNamesOfTheListsAreFollowedToo() throws {
        let old: HADashboardValue = [
            "trigger": ["platform": "sun"], "condition": [["condition": "sun"]], "action": [["delay": 5]],
        ]
        #expect(try data("trigger/0", in: old) == ["platform": "sun"])
        #expect(try data("condition/0", in: old) == ["condition": "sun"])
        #expect(try data("action/0", in: old) == ["delay": 5])
    }

    @Test func aSingleItemIsItsOwnListAndASequenceIsSkipped() throws {
        // `then` written as one action, traced as `then/0`.
        #expect(try data("action/2/then/0") == ["action": "e.f"])
        // A branch of a parallel written as one action, traced through `sequence`.
        #expect(try data("action/3/parallel/0/sequence/0") == ["action": "g.h"])
        #expect(try data("action/3/parallel/1/sequence/0") == ["action": "i.j"])
        let script: HADashboardValue = ["sequence": [
            ["action": "a.b"],
            ["repeat": ["count": 2, "sequence": [["delay": 1]]]],
        ]]
        #expect(try data("sequence/0", in: script) == ["action": "a.b"])
        #expect(try data("sequence/1/repeat/sequence/0", in: script) == ["delay": 1])
        // A path ending in a slash leads to the first of a list, as `Number("")` is zero.
        #expect(try data("action/1/default/") == ["action": "c.d"])
    }

    @Test func aPathThatLeadsNowhereThrowsOrIsNothing() throws {
        #expect(try data("action/9") == nil)
        #expect(throws: AutomationTracePathError(path: "action/9/then/0")) { try data("action/9/then/0") }
        #expect(throws: AutomationTracePathError(path: "action/1")) { try data("action/1", in: ["alias": "Empty"]) }
        #expect(try data("action/0", in: ["alias": "Empty"]) == nil)
        #expect(try data("trigger/0", in: ["alias": "Empty"]) == nil)
    }

    @Test func triggersAreFlattened() {
        #expect(AutomationTracePath.flattenTriggers(config["triggers"]).count == 3)
        #expect(AutomationTracePath.flattenTriggers(["trigger": "sun"]) == [["trigger": "sun"]])
        #expect(AutomationTracePath.flattenTriggers([.null, "text", .object(["triggers": .null])]).isEmpty)
        #expect(AutomationTracePath.flattenTriggers(nil).isEmpty)
    }

    @Test func aTriggerPathIsToldFromTheOthers() {
        #expect(AutomationTracePath.isTrigger("trigger"))
        #expect(AutomationTracePath.isTrigger("trigger/1"))
        #expect(!AutomationTracePath.isTrigger("triggers/1"))
        #expect(!AutomationTracePath.isTrigger("action/0"))
        #expect(AutomationTracePath.kind(of: "trigger/0") == .trigger)
        #expect(AutomationTracePath.kind(of: "condition/0/entity_id/0") == .condition)
        #expect(AutomationTracePath.kind(of: "action/0/choose/0/conditions/0") == .action)
        #expect(AutomationTracePath.kind(of: "sequence/1") == .action)
    }

    @Test func aNestedStepsConfigurationIsFound() throws {
        let choose = try #require(try data("action/1"))
        #expect(AutomationTracePath.nestedStepConfig(choose, path: "choose/0/conditions/0") == "{{ true }}")
        #expect(AutomationTracePath.nestedStepConfig(choose, path: "choose/0")?["alias"] == "Morning")
        #expect(AutomationTracePath.nestedStepConfig(choose, path: "choose/4") == choose["choose"])
        #expect(AutomationTracePath.nestedStepConfig(choose, path: "") == choose)
        // The conditions of an `if` are traced as `if/condition/<n>` and written in `if`.
        let ifThen = try #require(try data("action/2"))
        #expect(AutomationTracePath.nestedStepConfig(ifThen, path: "if/condition/0")?["condition"] == "template")
        // A single item is index 0 of its own list.
        #expect(AutomationTracePath.nestedStepConfig(ifThen, path: "then/0") == ["action": "e.f"])
        #expect(AutomationTracePath.nestedStepConfig(ifThen, path: "then/1") == ["action": "e.f"])
        // Each entity of a condition is traced a level deeper than it is written.
        let condition = try #require(try data("condition/0"))
        #expect(AutomationTracePath.nestedStepConfig(condition, path: "entity_id/1") == condition)
        #expect(AutomationTracePath.nestedStepConfig(nil, path: "a/b") == nil)
    }

    @Test func theEntityAConditionsStepCheckedIsFound() throws {
        let condition = try #require(try data("condition/0"))
        #expect(AutomationTracePath.tracedEntityId(condition, path: "entity_id/1") == "light.b")
        #expect(AutomationTracePath.tracedEntityId(condition, path: "conditions/0/entity_id/0") == "light.a")
        #expect(AutomationTracePath.tracedEntityId(condition, path: "entity_id/5") == nil)
        #expect(AutomationTracePath.tracedEntityId(condition, path: "entity_id") == nil)
        #expect(AutomationTracePath.tracedEntityId(["entity_id": "sun.sun"], path: "entity_id/3") == "sun.sun")
        #expect(AutomationTracePath.tracedEntityId("{{ x }}", path: "entity_id/0") == nil)
        #expect(AutomationTracePath.tracedEntityId(nil, path: "entity_id/0") == nil)
    }

    @Test func theBranchAWaitTookIsTold() {
        let template: HADashboardValue = ["wait_template": "{{ x }}"]
        let trigger: HADashboardValue = ["wait_for_trigger": [["trigger": "sun"]]]
        let slot = AutomationTracePath.waitTakenSlot
        #expect(slot(template, ["wait": ["completed": true, "remaining": 3]]) == "on_complete")
        #expect(slot(template, ["wait": ["completed": false, "remaining": 0]]) == "on_timeout")
        #expect(slot(template, ["wait": .object(["completed": false, "remaining": .null]), "timeout": true]) ==
            "on_timeout")
        #expect(slot(template, ["wait": ["completed": false, "remaining": 2.5]]) == nil)
        #expect(slot(template, nil) == nil)
        #expect(slot(trigger, ["wait": ["trigger": ["platform": "sun"], "remaining": 3]]) == "on_complete")
        #expect(slot(trigger, ["wait": .object(["trigger": .null, "remaining": 0])]) == "on_timeout")
        // A wait for a trigger is not complete because its template would be.
        #expect(slot(trigger, ["wait": .object(["completed": true, "trigger": .null, "remaining": 4])]) == nil)
    }

    @Test func thePathsTheGraphWouldDrawAreTold() {
        let nodes = [
            "trigger", "trigger/0", "condition/1", "action/0", "sequence/2", "action/0/choose/1",
            "action/0/choose/1/sequence/0", "action/0/default/0", "action/1/then/0", "action/1/else/2",
            "action/2/parallel/0", "action/2/parallel/0/sequence/1", "action/3/on_timeout/0", "action/3/on_complete/0",
            "action/4/repeat/sequence/0",
        ]
        for path in nodes {
            #expect(AutomationTrace.isNode(path), "\(path)")
        }
        let details = [
            "condition/0/entity_id/0", "action/1/if/condition/0", "action/0/choose/1/conditions/0",
            "action/4/repeat/while/0", "action/4/repeat/until/0", "action/0/choose", "action",
            "condition/0/conditions/0",
        ]
        for path in details {
            #expect(!AutomationTrace.isNode(path), "\(path)")
        }
    }
}
