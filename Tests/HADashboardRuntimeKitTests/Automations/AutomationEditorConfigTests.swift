import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An automation's or script's configuration as the editor holds it: read as the frontend
/// normalizes it, and written back with everything it did not understand.
struct AutomationEditorConfigTests {
    /// A configuration as a server answers it (Home Assistant 2026.12.3), with what this package
    /// has no form for: an integration's own trigger, a key nobody knows.
    private let stored: HADashboardValue = [
        "id": "nh_front_door_notify",
        "alias": "Front door opened",
        "initial_state": false,
        "trace": ["stored_traces": 20],
        "triggers": [
            ["trigger": "state", "entity_id": "binary_sensor.front_door", "to": "on"],
            ["trigger": "light.turned_on", "target": ["entity_id": "light.a"], "options": ["behavior": "each"]],
            ["trigger": "made_up", "anything": ["nested": [1, 2, .null]]],
        ],
        "conditions": [["condition": "state", "entity_id": "input_boolean.vacation_mode", "state": "on"]],
        "actions": [
            ["action": "persistent_notification.create", "data": ["title": "Front door", "message": "Opened."]],
            ["made_up_action": true, "with": ["keys": "kept"]],
        ],
    ]

    @Test func whatTheEditorDoesNotKnowIsWrittenBackUntouched() {
        let config = AutomationEditorConfig(kind: .automation, value: stored)
        #expect(config.value == stored)
        #expect(!config.migratedDeprecated)
        #expect(config.id == "nh_front_door_notify")
        #expect(config.alias == "Front door opened")
        #expect(config.mode == .single)
        #expect(config[list: "triggers"].count == 3)
        #expect(AutomationElement(kind: .trigger, value: config[list: "triggers"][1]).hasForm == false)
        #expect(AutomationElement(kind: .trigger, value: config[list: "triggers"][2]).hasForm == false)
        #expect(AutomationElement(kind: .action, value: config[list: "actions"][1]).hasForm == false)
    }

    @Test func editingOnePartLeavesTheRest() {
        var config = AutomationEditorConfig(kind: .automation, value: stored)
        config.alias = "Door"
        config.mode = .queued
        config.max = 5
        var triggers = config[list: "triggers"]
        triggers.remove(at: 0)
        config[list: "triggers"] = triggers
        var expected = stored.objectValue ?? [:]
        expected["alias"] = "Door"
        expected["mode"] = "queued"
        expected["max"] = 5
        expected["triggers"] = .array(Array((stored["triggers"]?.arrayValue ?? []).dropFirst()))
        #expect(config.value == .object(expected))
        config.mode = .single
        #expect(config.max == nil)
    }

    @Test func oldKeysTakeTheirNewNamesAndSingleItemsBecomeLists() {
        let config = AutomationEditorConfig(kind: .automation, value: [
            "alias": "Old",
            "trigger": ["platform": "state", "entity_id": "light.a"],
            "condition": ["condition": "sun", "after": "sunset"],
            "action": [
                ["service": "light.turn_on", "entity_id": "light.a"],
                ["scene": "scene.movie"],
                [
                    "choose": [["conditions": [], "sequence": [["service": "light.turn_off"]]]],
                    "default": [["service": "light.toggle"]],
                ],
                ["repeat": ["count": 2, "sequence": [["service": "light.toggle"]]]],
                ["if": [], "then": [["service": "a.b"]], "else": [["service": "c.d"]]],
                ["parallel": [["service": "a.b"]]],
                ["sequence": [["service": "a.b"]], "metadata": ["x": 1]],
                ["wait_for_trigger": [["platform": "sun", "event": "sunset"]], "on_timeout": [["service": "a.b"]]],
            ],
        ])
        #expect(config.value == [
            "alias": "Old",
            "triggers": [["trigger": "state", "entity_id": "light.a"]],
            "conditions": [["condition": "sun", "after": "sunset"]],
            "actions": [
                ["action": "light.turn_on", "entity_id": "light.a"],
                ["action": "scene.turn_on", "target": ["entity_id": "scene.movie"]],
                [
                    "choose": [["conditions": [], "sequence": [["action": "light.turn_off"]]]],
                    "default": [["action": "light.toggle"]],
                ],
                ["repeat": ["count": 2, "sequence": [["action": "light.toggle"]]]],
                ["if": [], "then": [["action": "a.b"]], "else": [["action": "c.d"]]],
                ["parallel": [["action": "a.b"]]],
                ["sequence": [["action": "a.b"]]],
                ["wait_for_trigger": [["trigger": "sun", "event": "sunset"]], "on_timeout": [["action": "a.b"]]],
            ],
        ])
        #expect(!config.migratedDeprecated)
    }

    @Test func theNewKeyWinsOverTheOldOne() {
        let config = AutomationEditorConfig(kind: .automation, value: [
            "trigger": [["trigger": "sun"]], "triggers": [["trigger": "time", "at": "06:00:00"]],
        ])
        #expect(config.value == ["triggers": [["trigger": "time", "at": "06:00:00"]]])
    }

    @Test func renamedBehavioursAreReplacedAndSaidToBe() {
        let config = AutomationEditorConfig(kind: .automation, value: [
            "triggers": [
                ["trigger": "light.turned_on", "options": ["behavior": "any"]],
                ["triggers": [["trigger": "light.turned_off", "options": ["behavior": "last"]]]],
            ],
        ])
        #expect(config.migratedDeprecated)
        #expect(config.value == [
            "triggers": [
                ["trigger": "light.turned_on", "options": ["behavior": "each"]],
                ["triggers": [["trigger": "light.turned_off", "options": ["behavior": "all"]]]],
            ],
        ])
    }

    @Test func playMediaWrittenTheOldWayMovesItsContent() {
        let config = AutomationEditorConfig(kind: .script, value: [
            "sequence": [
                "service": "media_player.play_media",
                "data": ["media_content_id": "a.mp3", "media_content_type": "music", "enqueue": "next"],
                "metadata": ["title": "A"],
            ],
        ])
        #expect(config.value == [
            "sequence": [[
                "action": "media_player.play_media",
                "data": [
                    "enqueue": "next",
                    "media": ["media_content_id": "a.mp3", "media_content_type": "music", "metadata": ["title": "A"]],
                ],
            ]],
        ])
    }

    @Test func aNewAutomationStartsAsTheFrontendsDoes() {
        #expect(AutomationEditorConfig.new(kind: .automation).value == [
            "description": "", "mode": "single", "triggers": [], "conditions": [], "actions": [],
        ])
        #expect(AutomationEditorConfig.new(kind: .script).value == ["sequence": []])
        let fromBlueprint = AutomationEditorConfig.new(
            kind: .automation,
            initial: ["use_blueprint": ["path": "me/a.yaml"]]
        )
        #expect(fromBlueprint.value == ["description": "", "use_blueprint": ["path": "me/a.yaml"]])
        #expect(fromBlueprint.blueprint == AutomationBlueprintUse(path: "me/a.yaml"))
    }

    /// The frontend drops a duplicate's name and its save dialog starts with "New automation".
    @Test func oneWithoutANameIsSavedUnderTheEditorsDefaultUnlessRenamed() {
        let config = AutomationEditorConfig(kind: .automation, value: stored)
        #expect(config.nameToSave(default: "New automation") == "Front door opened")
        let copy = AutomationEditorConfig.new(kind: .automation, initial: config.duplicate())
        #expect(copy.alias == nil)
        #expect(copy.nameToSave(default: "New automation") == "New automation")
        #expect(AutomationEditorConfig.new(kind: .script).nameToSave(default: "New script") == "New script")
    }

    @Test func aCopyHasNoIdAndNoNameUnlessItIsAMigration() {
        let config = AutomationEditorConfig(kind: .automation, value: stored)
        let copy = config.duplicate()
        #expect(copy["id"] == nil)
        #expect(copy["alias"] == nil)
        #expect(copy["triggers"] == stored["triggers"])
        #expect(config.duplicate(keepingAlias: true)["alias"] == "Front door opened")
        let started = AutomationEditorConfig.new(kind: .automation, initial: copy)
        #expect(started.id == nil)
        #expect(started[list: "actions"].count == 2)
    }

    @Test func aBlueprintsInputsAreKeptAsAnswered() {
        var config = AutomationEditorConfig(kind: .automation, value: [
            "alias": "Motion", "use_blueprint": [
                "path": "homeassistant/motion_light.yaml",
                "input": ["motion_entity": "binary_sensor.motion"],
            ],
        ])
        #expect(config.blueprint?.path == "homeassistant/motion_light.yaml")
        config.blueprint?.input["no_motion_wait"] = 120
        #expect(config.value["use_blueprint"]?["input"] == [
            "motion_entity": "binary_sensor.motion",
            "no_motion_wait": 120,
        ])
        config.blueprint = AutomationBlueprintUse(path: "me/other.yaml")
        #expect(config.value["use_blueprint"] == ["path": "me/other.yaml"])
    }

    @Test func aScriptHasItsSequenceIconAndFields() {
        let stored: HADashboardValue = [
            "alias": "Announce message", "icon": "mdi:bullhorn",
            "fields": [
                "message": [
                    "name": "Message",
                    "description": "What to say",
                    "required": true,
                    "example": "Dinner is ready",
                    "selector": ["text": .object([:])],
                ],
                "volume": ["name": "Volume", "default": 40, "selector": ["number": ["min": 0, "max": 100]]],
            ],
            "sequence": [["action": "persistent_notification.create", "data": ["message": "{{ message }}"]]],
        ]
        var config = AutomationEditorConfig(kind: .script, value: stored)
        #expect(config.value == stored)
        #expect(config.icon == "mdi:bullhorn")
        #expect(config.lists.map(\.key) == ["sequence"])
        #expect(config.scriptFields.map(\.key) == ["message", "volume"])
        #expect(config.scriptFields[0].isRequired)
        #expect(config.scriptFields[0].name == "Message")
        var fields = config.scriptFields
        fields[1].key = "level"
        fields[1].name = "Level"
        config.scriptFields = fields
        #expect(config.value["fields"]?["level"] == [
            "name": "Level",
            "default": 40,
            "selector": ["number": ["min": 0, "max": 100]],
        ])
        #expect(config.value["fields"]?["volume"] == nil)
        config.scriptFields = []
        #expect(config.value["fields"] == nil)
        #expect(config.validationRequest == .validate(triggers: nil, conditions: nil, actions: stored["sequence"]))
    }

    @Test func anAutomationsListsAreValidatedUnderTheirNames() {
        let config = AutomationEditorConfig(kind: .automation, value: stored)
        #expect(config.validationRequest == .validate(
            triggers: stored["triggers"], conditions: stored["conditions"], actions: stored["actions"]
        ))
        #expect(config.lists.map(\.key) == ["triggers", "conditions", "actions"])
        #expect(config.lists.map(\.kind) == [.trigger, .condition, .action])
    }
}
