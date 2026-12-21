import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A data entry flow's steps as the server answers them, the requests that drive one, and its
/// words as the frontend looks them up.
struct DataEntryFlowTests {
    private let formStep: HADashboardValue = [
        "type": "form",
        "flow_id": "abc",
        "handler": "mqtt",
        "step_id": "broker",
        "data_schema": [["name": "broker", "type": "string", "required": true]],
        "errors": ["base": "cannot_connect"],
        "description_placeholders": ["addon": "Mosquitto"],
        "last_step": false,
    ]

    @Test func aFormStepIsRead() throws {
        let step = try #require(DataEntryFlowStep(formStep))
        #expect(step.type == .form)
        #expect(step.flowId == "abc")
        #expect(step.stepId == "broker")
        #expect(step.dataSchema.map(\.name) == ["broker"])
        #expect(step.errors == ["base": "cannot_connect"])
        #expect(step.lastStep == false)
        #expect(step.descriptionPlaceholders == ["addon": "Mosquitto"])
    }

    @Test func everyKindOfStepIsRead() throws {
        let menu = try #require(DataEntryFlowStep([
            "type": "menu", "flow_id": "m", "handler": "zha", "step_id": "choose", "menu_options": ["a", "b"],
        ]))
        #expect(menu.type == .menu)
        #expect(menu.menuOptions == ["a", "b"])
        let named = try #require(DataEntryFlowStep(["type": "menu", "menu_options": ["b": "Bee", "a": "Ant"]]))
        #expect(named.menuOptions == ["a", "b"])
        #expect(named.menuOptionLabels == ["a": "Ant", "b": "Bee"])
        let external = try #require(DataEntryFlowStep(["type": "external", "url": "https://example.com/auth"]))
        #expect(external.url == URL(string: "https://example.com/auth"))
        let abort = try #require(DataEntryFlowStep(["type": "abort", "reason": "already_configured"]))
        #expect(abort.reason == "already_configured")
        let done = try #require(DataEntryFlowStep([
            "type": "create_entry", "title": "Broker", "next_flow": ["config_subentries_flow", "next"],
        ]))
        #expect(done.type == .createEntry)
        #expect(done.title == "Broker")
        #expect(done.nextFlow?.type == .configSubentriesFlow)
        #expect(done.nextFlow?.flowId == "next")
        let progress = try #require(DataEntryFlowStep(["type": "progress", "progress_action": "install_addon"]))
        #expect(progress.progressAction == "install_addon")
        #expect(DataEntryFlowStep(["type": "show_progress_later"])?.type == .unknown)
        #expect(DataEntryFlowStep("form") == nil)
    }

    @Test func requestsAreSentWhereTheFrontendSendsThem() {
        #expect(
            DataEntryFlowStart.config(handler: "hue").firstRequest
                == .create(type: .configFlow, body: ["handler": "hue"])
        )
        #expect(DataEntryFlowServerRequest.create(type: .configFlow, body: [:]).path == "config/config_entries/flow")
        #expect(
            DataEntryFlowServerRequest.fetch(type: .optionsFlow, flowId: "x").path
                == "config/config_entries/options/flow/x"
        )
        #expect(
            DataEntryFlowServerRequest.submit(type: .repairFlow, flowId: "y", data: [:]).path
                == "repairs/issues/fix/y"
        )
        #expect(DataEntryFlowServerRequest.submit(type: .repairFlow, flowId: "y", data: [:]).method == .post)
        #expect(DataEntryFlowServerRequest.delete(type: .configFlow, flowId: "z").method == .delete)
        #expect(
            DataEntryFlowServerRequest.flowHandlers(type: .helper).path
                == "config/config_entries/flow_handlers?type=helper"
        )
        #expect(
            DataEntryFlowServerRequest.translations(category: "config", integrations: ["hue"]).body
                == ["category": "config", "integration": ["hue"]]
        )
        #expect(DataEntryFlowServerRequest.integrationDescriptions.method == nil)
        #expect(
            DataEntryFlowStart.options(entryId: "e1", domain: "hue").firstRequest
                == .create(type: .optionsFlow, body: ["handler": "e1"])
        )
        #expect(
            DataEntryFlowStart.repair(domain: "hassio", issueId: "i", translationKey: nil, placeholders: [:])
                .firstRequest == .create(type: .repairFlow, body: ["handler": "hassio", "issue_id": "i"])
        )
    }

    @Test func aConfigFlowsWordsAreUnderItsIntegration() throws {
        let step = try #require(DataEntryFlowStep(formStep))
        let words = DataEntryFlowWords(start: .config(handler: "mqtt"), translations: [
            "component.mqtt.title": "MQTT",
            "component.mqtt.config.step.broker.description": "Uses {addon}.",
            "component.mqtt.config.step.broker.data.broker": "Broker",
            "component.mqtt.config.step.broker.data_description.broker": "Its address.",
            "component.mqtt.config.error.cannot_connect": "Failed to connect",
            "component.mqtt.selector.protocol.options.5": "Five",
        ])
        #expect(words.title(of: step) == "MQTT")
        #expect(words.description(of: step) == "Uses Mosquitto.")
        let field = try #require(step.dataSchema.first)
        #expect(words.label(of: field, in: step) == "Broker")
        #expect(words.helper(of: field, in: step) == "Its address.")
        #expect(words.error("cannot_connect", in: step) == "Failed to connect")
        #expect(words.error("invalid_auth", in: step) == "invalid_auth")
        #expect(words.selectorWord("protocol.options.5", in: step) == "Five")
        #expect(words.submit(of: step) == nil)
    }

    @Test func anOptionsFlowsWordsAreUnderItsEntrysIntegration() throws {
        let step = try #require(DataEntryFlowStep([
            "type": "form", "flow_id": "o", "handler": "01JENTRY", "step_id": "init",
        ]))
        let words = DataEntryFlowWords(start: .options(entryId: "01JENTRY", domain: "hue"), translations: [
            "component.hue.options.step.init.title": "Hue options",
        ])
        #expect(words.prefix(for: step) == "component.hue.options")
        #expect(words.title(of: step) == "Hue options")
    }

    @Test func aRepairsWordsAreUnderItsIssueWithItsPlaceholders() throws {
        let step = try #require(DataEntryFlowStep([
            "type": "form", "flow_id": "r", "handler": "homeassistant", "step_id": "confirm",
            "description_placeholders": ["version": "2027.1"],
        ]))
        let start = DataEntryFlowStart.repair(
            domain: "homeassistant",
            issueId: "deprecated_yaml_x",
            translationKey: "deprecated_yaml",
            placeholders: ["name": "Lamp", "version": "old"]
        )
        let words = DataEntryFlowWords(start: start, translations: [
            "component.homeassistant.issues.deprecated_yaml.fix_flow.step.confirm.description": "{name} until {version}",
        ])
        #expect(words.description(of: step) == "Lamp until 2027.1")
    }

    @Test func menuOptionsAndOutcomesAreSaid() throws {
        let menu = try #require(DataEntryFlowStep([
            "type": "menu", "flow_id": "m", "handler": "zha", "step_id": "choose", "menu_options": ["a", "b"],
        ]))
        let abort = try #require(DataEntryFlowStep([
            "type": "abort",
            "handler": "zha",
            "reason": "single_instance_allowed",
        ]))
        let done = try #require(DataEntryFlowStep(["type": "create_entry", "handler": "zha"]))
        let words = DataEntryFlowWords(start: .config(handler: "zha"), translations: [
            "component.zha.config.step.choose.menu_options.a": "Automatic",
            "component.zha.config.step.choose.menu_option_descriptions.a": "Finds the radio.",
            "component.zha.config.abort.single_instance_allowed": "Already set up.",
            "component.zha.config.create_entry.default": "Done.",
        ])
        #expect(words.menuOption("a", in: menu) == "Automatic")
        #expect(words.menuOption("b", in: menu) == "b")
        #expect(words.menuOptionDescription("a", in: menu) == "Finds the radio.")
        #expect(words.abortReason(of: abort) == "Already set up.")
        #expect(words.createEntryDescription(of: done) == "Done.")
    }

    @Test func integrationsAndHelpersAreListedByName() {
        let descriptions = IntegrationDescriptions([
            "core": [
                "integration": [
                    "hue": ["name": "Philips Hue", "config_flow": true, "integration_type": "hub"],
                    "google": ["name": "Google", "integrations": [
                        "cast": ["name": "Google Cast", "config_flow": true],
                        "nest": ["name": "Google Nest", "config_flow": true],
                    ]],
                    "sun": ["config_flow": true, "integration_type": "service"],
                ],
                "helper": [
                    "template": ["name": "Template", "config_flow": true, "integration_type": "helper"],
                    "input_boolean": ["name": "Toggle", "integration_type": "helper"],
                ],
                "translated_name": ["sun"],
            ],
            "custom": ["integration": ["evcnet": ["name": "50five", "config_flow": true, "integration_type": "brand"]]],
        ], translations: ["component.sun.title": "Sun"])
        #expect(descriptions.integrations.map(\.name) == ["50five", "Google", "Philips Hue", "Sun"])
        #expect(descriptions.integrations[0].isCustom)
        #expect(descriptions.integrations[0].type == .unknown)
        #expect(descriptions.integrations[1].isBrand)
        #expect(descriptions.integrations[1].integrations.map(\.domain) == ["cast", "nest"])
        #expect(descriptions.integrations[1].matches("nest"))
        #expect(!descriptions.integrations[2].matches("nest"))
        #expect(descriptions.helpers(withFlowHandlers: ["template", "group"]).map(\.domain) == ["template"])
    }

    @Test func vocabularyIsTheServers() {
        #expect(DataEntryFlowType.allCases.map(\.rawValue) == [
            "config_flow", "config_subentries_flow", "options_flow", "repair_flow", "unknown",
        ])
        #expect(DataEntryFlowStepType.allCases.map(\.rawValue) == [
            "form", "menu", "progress", "external", "create_entry", "abort", "unknown",
        ])
        #expect(IntegrationType.allCases.map(\.rawValue) == [
            "device", "entity", "hardware", "helper", "hub", "service", "system", "virtual", "unknown",
        ])
        #expect(ConfigFlowHandlerType.allCases.map(\.rawValue) == ["integration", "helper"])
        #expect(DataEntryFlowHTTPMethod.allCases.map(\.rawValue) == ["GET", "POST", "DELETE"])
    }
}
