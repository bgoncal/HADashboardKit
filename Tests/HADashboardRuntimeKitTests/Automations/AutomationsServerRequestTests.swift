import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Every request of the editors, traces and blueprints, against what the frontend sends
/// (`src/data/automation.ts`, `script.ts`, `scene.ts`, `trace.ts`, `blueprint.ts`,
/// `device/device_automation.ts`, `config.ts`).
struct AutomationsServerRequestTests {
    @Test func configurationsAreReadWrittenAndDeletedOverREST() {
        let read = AutomationsServerRequest.config(kind: .automation, id: "1700000000001")
        #expect(read.method == .get)
        #expect(read.path == "config/automation/config/1700000000001")
        #expect(read.command == nil)
        #expect(read.body == nil)
        #expect(!read.changesServer)
        #expect(!read.isDestructive)

        let config: HADashboardValue = ["alias": "Night", "sequence": []]
        let save = AutomationsServerRequest.save(kind: .script, id: "good_night", config: config)
        #expect(save.method == .post)
        #expect(save.path == "config/script/config/good_night")
        #expect(save.body == config)
        #expect(save.changesServer)
        #expect(!save.isDestructive)

        let delete = AutomationsServerRequest.delete(kind: .scene, id: "1700000000010")
        #expect(delete.method == .delete)
        #expect(delete.path == "config/scene/config/1700000000010")
        #expect(delete.body == nil)
        #expect(delete.changesServer)
        #expect(delete.isDestructive)
    }

    @Test func anIdIsOneComponentOfThePath() {
        #expect(AutomationsServerRequest.config(kind: .automation, id: "a/b c")
            .path == "config/automation/config/a%2Fb%20c")
    }

    @Test func theRunningConfigurationIsAskedByEntity() {
        let automation = AutomationsServerRequest.stateConfig(domain: .automation, entityId: "automation.night")
        #expect(automation.command == "automation/config")
        #expect(automation.method == nil)
        #expect(automation.path == nil)
        #expect(automation.body == ["entity_id": "automation.night"])
        #expect(!automation.changesServer)
        #expect(AutomationsServerRequest.stateConfig(domain: .script, entityId: "script.a").command == "script/config")
    }

    @Test func validationSendsOnlyTheListsGiven() {
        let request = AutomationsServerRequest.validate(triggers: [["trigger": "sun"]], conditions: nil, actions: [])
        #expect(request.command == "validate_config")
        #expect(request.body == ["triggers": [["trigger": "sun"]], "actions": []])
        #expect(!request.changesServer)
    }

    @Test func aConditionIsTested() {
        let condition: HADashboardValue = ["condition": "state", "entity_id": "light.a", "state": "on"]
        let request = AutomationsServerRequest.testCondition(condition: condition, variables: nil)
        #expect(request.command == "test_condition")
        #expect(request.body == ["condition": condition])
        let withVariables = AutomationsServerRequest.testCondition(condition: condition, variables: ["a": 1])
        #expect(withVariables.body == ["condition": condition, "variables": ["a": 1]])
    }

    @Test func deviceAutomationsAreListedAndDescribedByKind() {
        for kind in [AutomationElementKind.trigger, .condition, .action] {
            let list = AutomationsServerRequest.deviceAutomations(kind: kind, deviceId: "abc")
            #expect(list.command == "device_automation/\(kind.rawValue)/list")
            #expect(list.body == ["device_id": "abc"])
            let automation: HADashboardValue = ["device_id": "abc", "domain": "light", "type": "turned_on"]
            let capabilities = AutomationsServerRequest.deviceAutomationCapabilities(kind: kind, automation: automation)
            #expect(capabilities.command == "device_automation/\(kind.rawValue)/capabilities")
            #expect(capabilities.body == [kind.rawValue: automation])
            #expect(!capabilities.changesServer)
        }
    }

    @Test func tracesAreListedAndRead() {
        let list = AutomationsServerRequest.traces(domain: .automation, itemId: "17")
        #expect(list.command == "trace/list")
        #expect(list.body == ["domain": "automation", "item_id": "17"])
        let one = AutomationsServerRequest.trace(domain: .script, itemId: "night", runId: "abc")
        #expect(one.command == "trace/get")
        #expect(one.body == ["domain": "script", "item_id": "night", "run_id": "abc"])
        let contexts = AutomationsServerRequest.traceContexts(domain: nil, itemId: nil)
        #expect(contexts.command == "trace/contexts")
        #expect(contexts.body == .object([:]))
        #expect(AutomationsServerRequest.traceContexts(domain: .automation, itemId: "17").body
            == ["domain": "automation", "item_id": "17"])
        #expect(!list.changesServer && !one.changesServer && !contexts.changesServer)
    }

    @Test func blueprintsAreListedImportedSavedDeletedAndSubstituted() {
        #expect(AutomationsServerRequest.blueprints(domain: .script).command == "blueprint/list")
        #expect(AutomationsServerRequest.blueprints(domain: .script).body == ["domain": "script"])
        let imported = AutomationsServerRequest.importBlueprint(url: "https://example.com/a.yaml")
        #expect(imported.command == "blueprint/import")
        #expect(imported.body == ["url": "https://example.com/a.yaml"])
        #expect(!imported.changesServer)

        let save = AutomationsServerRequest.saveBlueprint(
            domain: .automation, path: "me/a.yaml", yaml: "blueprint: {}", sourceURL: nil, allowOverride: nil
        )
        #expect(save.command == "blueprint/save")
        #expect(save.body == ["domain": "automation", "path": "me/a.yaml", "yaml": "blueprint: {}"])
        #expect(save.changesServer)
        #expect(!save.isDestructive)
        let overwrite = AutomationsServerRequest.saveBlueprint(
            domain: .automation, path: "me/a.yaml", yaml: "x", sourceURL: "https://e.com", allowOverride: true
        )
        #expect(overwrite.body == [
            "domain": "automation", "path": "me/a.yaml", "yaml": "x", "source_url": "https://e.com",
            "allow_override": true,
        ])
        #expect(overwrite.isDestructive)

        let delete = AutomationsServerRequest.deleteBlueprint(domain: .script, path: "me/a.yaml")
        #expect(delete.command == "blueprint/delete")
        #expect(delete.body == ["domain": "script", "path": "me/a.yaml"])
        #expect(delete.changesServer && delete.isDestructive)

        let substitute = AutomationsServerRequest.substituteBlueprint(
            domain: .automation, path: "me/a.yaml", input: ["light": "light.a"]
        )
        #expect(substitute.command == "blueprint/substitute")
        #expect(substitute.body == ["domain": "automation", "path": "me/a.yaml", "input": ["light": "light.a"]])
        #expect(!substitute.changesServer)
    }

    @Test func servicesAreCalledAsTheFrontendCallsThem() {
        let run = AutomationsServerRequest.runAutomation(entityId: "automation.night")
        #expect(run.command == "call_service")
        #expect(run.body == [
            "domain": "automation", "service": "trigger",
            "service_data": ["entity_id": "automation.night", "skip_condition": true],
        ])
        #expect(AutomationsServerRequest.setAutomationEnabled(entityId: "automation.night", isEnabled: false).body == [
            "domain": "automation", "service": "turn_off", "service_data": ["entity_id": "automation.night"],
        ])
        #expect(AutomationsServerRequest.setAutomationEnabled(entityId: "automation.night", isEnabled: true).body == [
            "domain": "automation", "service": "turn_on", "service_data": ["entity_id": "automation.night"],
        ])
        #expect(AutomationsServerRequest.runScript(entityId: "script.good_night", variables: nil).body == [
            "domain": "script", "service": "good_night", "service_data": .object([:]),
        ])
        #expect(AutomationsServerRequest.runScript(entityId: "script.say", variables: ["message": "Hi"]).body == [
            "domain": "script", "service": "say", "service_data": ["message": "Hi"],
        ])
        #expect(AutomationsServerRequest.activateScene(entityId: "scene.movie").body == [
            "domain": "scene", "service": "turn_on", "service_data": ["entity_id": "scene.movie"],
        ])
        let entities: HADashboardValue = ["light.a": ["state": "on", "brightness": 80]]
        let apply = AutomationsServerRequest.applyScene(entities: entities)
        #expect(apply.body == ["domain": "scene", "service": "apply", "service_data": ["entities": entities]])
        for request in [
            run,
            apply,
            .activateScene(entityId: "scene.a"),
            .runScript(entityId: "script.a", variables: nil),
        ] {
            #expect(request.changesServer)
            #expect(!request.isDestructive)
            #expect(request.method == nil)
        }
    }

    @Test func actionsAreRunAsAScript() {
        let request = AutomationsServerRequest.runActions([["action": "light.turn_on"]])
        #expect(request.command == "execute_script")
        #expect(request.body == ["sequence": [["action": "light.turn_on"]]])
        #expect(request.changesServer)
    }

    @Test func subscriptionsNameTheirCommand() {
        #expect(AutomationsServerSubscription.triggerPlatforms.command == "trigger_platforms/subscribe")
        #expect(AutomationsServerSubscription.triggerPlatforms.body == .object([:]))
        #expect(AutomationsServerSubscription.conditionPlatforms.command == "condition_platforms/subscribe")
        let trigger = AutomationsServerSubscription.trigger(["trigger": "sun"], variables: nil)
        #expect(trigger.command == "subscribe_trigger")
        #expect(trigger.body == ["trigger": ["trigger": "sun"]])
        #expect(AutomationsServerSubscription.trigger(["trigger": "sun"], variables: ["a": 1]).body
            == ["trigger": ["trigger": "sun"], "variables": ["a": 1]])
        let condition = AutomationsServerSubscription.condition(["condition": "sun"])
        #expect(condition.command == "subscribe_condition")
        #expect(condition.body == ["condition": ["condition": "sun"]])
    }

    @Test func vocabulariesKeepTheirRawValues() {
        #expect(AutomationsHTTPMethod.allCases.map(\.rawValue) == ["GET", "POST", "DELETE"])
        #expect(AutomationsItemDomain.allCases.map(\.rawValue) == ["automation", "script", "unknown"])
        #expect(AutomationsItemDomain("scene") == .unknown)
        #expect(AutomationElementKind.allCases.map(\.rawValue) == ["trigger", "condition", "action", "unknown"])
        #expect(AutomationElementKind("sensor") == .unknown)
        #expect(AutomationMode.allCases.map(\.rawValue) == ["single", "restart", "queued", "parallel", "unknown"])
        #expect(AutomationMode(nil) == .single)
        #expect(AutomationMode("later") == .unknown)
        #expect(AutomationMode.queued.hasMax && AutomationMode.parallel.hasMax && !AutomationMode.single.hasMax)
        #expect(AutomationElementKind.trigger.rowKeys == ["alias", "note", "id", "enabled", "variables"])
        #expect(AutomationElementKind.condition.rowKeys == ["alias", "note", "enabled"])
        #expect(AutomationElementKind.action.rowKeys == ["alias", "note", "enabled", "continue_on_error"])
    }
}
