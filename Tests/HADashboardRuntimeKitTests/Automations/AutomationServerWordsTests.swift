import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the server calls the actions and the integrations' triggers and conditions, and how the
/// rows of the editors and the traces say them (`script_i18n.ts`, `automation_i18n.ts`).
struct AutomationServerWordsTests {
    /// `get_services`, as a server answers it: the integrations' own files name few actions now,
    /// the names are in the translations.
    private let services: HADashboardValue = [
        "light": [
            "turn_on": [
                "fields": [
                    "brightness_pct": ["selector": ["number": ["min": 0, "max": 100]]],
                    "advanced_fields": ["fields": ["flash": ["selector": ["select": ["options": ["long", "short"]]]]]],
                ],
                "target": ["entity": [["domain": ["light"]]]],
            ],
        ],
        "custom": ["ring": ["name": "Ring the bell", "description": "From its own file.", "fields": [:]]],
        "script": ["goodnight": ["name": "Goodnight", "fields": [:]]],
    ]

    /// `frontend/get_translations` of the `services` category.
    private let translations: HADashboardValue = [
        "resources": [
            "component.light.services.turn_on.name": "Turn on",
            "component.light.services.turn_on.description": "Turns on one or more lights.",
            "component.light.services.turn_on.fields.brightness_pct.name": "Brightness",
            "component.light.services.turn_on.fields.brightness_pct.description": "In percent.",
            "component.light.services.turn_on.fields.flash.name": "Flash",
            "component.custom.services.ring.name": "",
        ],
    ]

    private var words: AutomationServerWords {
        var words = AutomationServerWords()
        words.addActions(services: services, translations: translations)
        return words
    }

    private func domainName(_ domain: String) -> String {
        ["light": "Light", "custom": "Custom bell", "script": "Script"][domain] ?? domain
    }

    @Test func theActionsOfAnAnswerAreAskedForByIntegration() {
        #expect(AutomationServerWords.actionDomains(in: services) == ["custom", "light", "script"])
        #expect(AutomationServerWords.actionDomains(in: .null).isEmpty)
        #expect(!AutomationServerWords().hasActions)
        #expect(words.hasActions)
        // Without the translations the actions are still known, by what the server names itself.
        var untranslated = AutomationServerWords()
        untranslated.addActions(services: services, translations: nil)
        #expect(untranslated.hasActions)
        #expect(untranslated.serviceName("light.turn_on") == nil)
        #expect(untranslated.serviceName("custom.ring") == "Ring the bell")
    }

    @Test func anActionIsCalledByItsIntegrationAndItsTranslatedName() {
        #expect(words.serviceName("light.turn_on") == "Turn on")
        #expect(words.actionName("light.turn_on", domainName: domainName) == "Light: Turn on")
        // An empty translation is no translation: the name of the integration's own file is said.
        #expect(words.actionName("custom.ring", domainName: domainName) == "Custom bell: Ring the bell")
        #expect(words.actionName("script.goodnight", domainName: domainName) == "Script: Goodnight")
        // One the server does not know, a template, or no action at all is said by what is written.
        #expect(words.actionName("light.vanish", domainName: domainName) == nil)
        #expect(words.actionName("{{ action }}", domainName: domainName) == nil)
        #expect(words.actionName("", domainName: domainName) == nil)
        #expect(words.serviceDescription("light.turn_on") == "Turns on one or more lights.")
        #expect(words.serviceDescription("custom.ring") == nil)
        #expect(words.fieldName("light.turn_on", field: "brightness_pct") == "Brightness")
        #expect(words.fieldDescription("light.turn_on", field: "brightness_pct") == "In percent.")
        #expect(words.fieldName("light.turn_on", field: "color") == nil)
    }

    @Test func aRowSaysAnActionTheWayTheFrontendDoes() {
        let hall = ["light.hall": "Hall light"]
        let describer = AutomationElementDescriber(
            strings: AutomationsElementStrings(),
            words: words,
            entityName: { hall[$0] ?? $0 },
            domainName: domainName,
            targetName: { kind, id in kind == .area && id == "kitchen" ? "Kitchen" : nil }
        )
        func action(_ value: HADashboardValue) -> String {
            describer.describe(value, kind: .action)
        }
        #expect(action(["action": "light.turn_on"]) == "Light: Turn on")
        #expect(
            action(["action": "light.turn_on", "target": ["entity_id": "light.hall"]])
                == "Light: Turn on on Hall light"
        )
        #expect(
            action(["action": "light.turn_on", "target": ["area_id": ["kitchen", "attic"]]])
                == "Light: Turn on on Kitchen and attic"
        )
        #expect(action(["action": "light.vanish"]) == "light.vanish")
        #expect(action(["action": "light.turn_on", "alias": "Lights!"]) == "Lights!")
        // Without the server's words a row says the id, as before they are read.
        let plain = AutomationElementDescriber(strings: AutomationsElementStrings(), entityName: { $0 })
        #expect(plain.describe(["action": "light.turn_on"], kind: .action) == "light.turn_on")
    }

    @Test func anActionsFormIsLabelledInTheServersWords() throws {
        let described = try #require(AutomationServiceDescription.actions(in: services)["light.turn_on"])
        #expect(described.name == nil)
        #expect(described.fieldNames["brightness_pct"] == nil)
        let translated = words.translated(described)
        #expect(translated.name == "Turn on")
        #expect(translated.description == "Turns on one or more lights.")
        #expect(translated.fieldNames == ["brightness_pct": "Brightness", "flash": "Flash"])
        #expect(translated.fieldDescriptions == ["brightness_pct": "In percent."])
        #expect(translated.fields == described.fields)
        // What the server's own file says stays where there is no translation.
        let ring = try #require(AutomationServiceDescription.actions(in: services)["custom.ring"])
        #expect(words.translated(ring).name == "Ring the bell")
        #expect(words.translated(ring).description == "From its own file.")

        let picked = ServerAction.actions(in: services).map { words.translated($0, domainName: domainName) }
        #expect(picked.map(\.name) == ["Custom bell: Ring the bell", "Light: Turn on", "Script: Goodnight"])
        #expect(picked.map(\.description) == ["From its own file.", "Turns on one or more lights.", nil])
    }

    @Test func anIntegrationsTriggersAndConditionsAreNamedOnceTheirWordsAreRead() {
        let config: HADashboardValue = [
            "triggers": [
                ["trigger": "light.turned_on", "target": ["entity_id": "light.hall"]],
                ["trigger": "state", "entity_id": "light.hall"],
                ["trigger": "sun"],
            ],
            "conditions": [["condition": "or", "conditions": [["condition": "climate.is_heating"]]]],
            "actions": [["if": [["condition": "light.is_on"]], "then": [["wait_for_trigger": [["trigger": "mqtt"]]]]]],
        ]
        #expect(AutomationServerWords.platformDomains(in: config) == ["climate", "light"])
        #expect(AutomationServerWords.platformDomains(in: .null).isEmpty)

        var words = words
        #expect(words.platformName(kind: .trigger, key: "light.turned_on") == nil)
        words.addPlatforms(domains: ["light", "climate"], translations: ["resources": [
            "component.light.triggers.turned_on.name": "Light turned on",
            "component.light.triggers._.name": "Light",
            "component.light.conditions.is_on.name": "Light is on",
        ]])
        #expect(words.platformDomains == ["light", "climate"])
        #expect(words.platformName(kind: .trigger, key: "light.turned_on") == "Light turned on")
        #expect(words.platformName(kind: .trigger, key: "light") == "Light")
        #expect(words.platformName(kind: .condition, key: "light.is_on") == "Light is on")
        #expect(words.platformName(kind: .condition, key: "climate.is_heating") == nil)
        #expect(words.platformName(kind: .action, key: "light.turned_on") == nil)
        #expect(words.platformName(kind: .trigger, key: "") == nil)
        // The actions' words are still there.
        #expect(words.serviceName("light.turn_on") == "Turn on")

        let describer = AutomationElementDescriber(
            strings: AutomationsElementStrings(), words: words, entityName: { _ in "Hall light" }, domainName: { $0 }
        )
        #expect(
            describer.describe(
                ["trigger": "light.turned_on", "target": ["entity_id": "light.hall"]],
                kind: .trigger
            )
                == "Light turned on on Hall light"
        )
        #expect(describer.describe(["condition": "climate.is_heating"], kind: .condition) == "climate.is_heating")
    }

    @Test func aRowLeavesOutTheNameOfAKindOfEntity() {
        var words = words
        #expect(words.entityDomains == nil)
        #expect(words.rowActionName("light.turn_on", domainName: domainName) == "Light: Turn on")
        words.addManifests([
            ["domain": "light", "integration_type": "entity", "is_built_in": true],
            ["domain": "custom", "integration_type": "entity", "is_built_in": false],
            ["domain": "script", "integration_type": "system", "is_built_in": true],
        ])
        #expect(words.entityDomains == ["light"])
        #expect(words.rowActionName("light.turn_on", domainName: domainName) == "Turn on")
        #expect(words.rowActionName("light.vanish", domainName: domainName) == nil)
        #expect(words.rowActionName("custom.ring", domainName: domainName) == "Custom bell: Ring the bell")
        #expect(words.rowActionName("script.goodnight", domainName: domainName) == "Script: Goodnight")
        // Where an action is picked, its integration is always said.
        #expect(words.actionName("light.turn_on", domainName: domainName) == "Light: Turn on")
        words.addManifests(.null)
        #expect(words.entityDomains == [])
    }

    @Test func theServerNamesTheIconsOfItsActionsAndItsIntegrationsElements() {
        var words = AutomationServerWords()
        #expect(words.iconName(.services, id: "light.turn_on") == nil)
        words.addIcons(.services, answer: ["resources": [
            "light": ["turn_on": ["service": "mdi:lightbulb-on"], "toggle": ["service": ""]],
        ]])
        words.addIcons(.triggers, answer: ["resources": [
            "light": ["_": ["trigger": "mdi:lightbulb"], "turned_on": ["trigger": "mdi:lightbulb-on"]],
        ]])
        words.addIcons(.conditions, answer: .null)
        #expect(words.iconName(.services, id: "light.turn_on") == "mdi:lightbulb-on")
        #expect(words.iconName(.services, id: "light.toggle") == nil)
        #expect(words.iconName(.services, id: "") == nil)
        #expect(words.iconName(.triggers, id: "light") == "mdi:lightbulb")
        #expect(words.iconName(.triggers, id: "light.turned_on") == "mdi:lightbulb-on")
        #expect(words.iconName(.conditions, id: "light.is_on") == nil)
        #expect(Set(words.icons.keys) == Set(AutomationIconCategory.allCases))
        #expect(AutomationIconCategory.allCases.map(\.rawValue) == ["services", "triggers", "conditions"])
        #expect(SystemPagesServerRequest.automationIcons(.triggers).call
            == .read("frontend/get_icons", ["category": "triggers"]))
    }

    @Test func aTargetIsNamedByKindInTheOrderARowSaysThem() {
        #expect(AutomationTargetKind.allCases.map(\.rawValue) == [
            "entity_id", "device_id", "area_id", "floor_id", "label_id", "unknown",
        ])
        #expect(AutomationTargetKind(rawValue: "area_id") == .area)
        #expect(AutomationTargetKind(rawValue: "zone_id") == .unknown)
    }
}
