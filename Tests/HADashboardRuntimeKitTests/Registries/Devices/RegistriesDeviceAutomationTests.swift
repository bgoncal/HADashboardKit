import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a device offers automations: `src/data/device/device_automation.ts`.
struct RegistriesDeviceAutomationTests {
    private let turnedOn: HADashboardValue = [
        "platform": "device", "type": "turned_on", "device_id": "lamp", "entity_id": "0123abc",
        "domain": "light", "metadata": ["secondary": false],
    ]

    @Test func theKindsAreTheServersCommands() {
        #expect(RegistriesDeviceAutomationKind.allCases.map(\.rawValue) == ["trigger", "condition", "action"])
        #expect(RegistriesServerRequest.deviceAutomations(.trigger, deviceId: "lamp").command
            == "device_automation/trigger/list")
        #expect(RegistriesServerRequest.deviceAutomations(.condition, deviceId: "lamp").command
            == "device_automation/condition/list")
        #expect(RegistriesServerRequest.deviceAutomations(.action, deviceId: "lamp").data == ["device_id": "lamp"])
    }

    @Test func anAutomationIsReadAsTheServerWritesIt() {
        let automation = RegistriesDeviceAutomation(value: turnedOn)
        #expect(automation?.deviceId == "lamp")
        #expect(automation?.domain == "light")
        #expect(automation?.entityId == "0123abc")
        #expect(automation?.type == "turned_on")
        #expect(automation?.subtype == nil)
        #expect(automation?.isSecondary == false)
        #expect(automation?.raw == turnedOn)
        #expect(RegistriesDeviceAutomation(value: ["domain": "light"]) == nil)
        #expect(RegistriesDeviceAutomation(value: ["device_id": "lamp"]) == nil)
    }

    @Test func theSecondaryOnesComeLastInTheServersOrder() {
        let list = RegistriesDeviceAutomation.list(from: [
            ["device_id": "lamp", "domain": "light", "type": "flash", "metadata": ["secondary": true]],
            ["device_id": "lamp", "domain": "light", "type": "toggle", "metadata": ["secondary": false]],
            ["device_id": "lamp", "domain": "zha", "type": "remote_button_short_press", "subtype": "turn_on"],
            "not an automation",
        ])
        #expect(list.map(\.type) == ["toggle", "remote_button_short_press", "flash"])
        #expect(RegistriesDeviceAutomation.domains(of: list) == ["light", "zha"])
        #expect(Set(list.map(\.id)).count == 3)
    }

    @Test func theNameIsTheIntegrationsWithTheEntityAndTheSubtypeInIt() {
        let translations = [
            "component.light.device_automation.trigger_type.turned_on": "{entity_name} turned on",
            "component.zha.device_automation.trigger_type.remote_button_short_press": "\"{subtype}\" pressed",
            "component.zha.device_automation.trigger_subtype.turn_on": "Turn on",
        ]
        let light = RegistriesDeviceAutomation(deviceId: "lamp", domain: "light", entityId: "e", type: "turned_on")
        #expect(light.name(kind: .trigger, translations: translations, entityName: "Ceiling") == "Ceiling turned on")
        // The words are a trigger's: a condition of the same type has none.
        #expect(light.name(kind: .condition, translations: translations, entityName: "Ceiling") == "turned_on")
        let button = RegistriesDeviceAutomation(
            deviceId: "remote", domain: "zha", type: "remote_button_short_press", subtype: "turn_on"
        )
        #expect(button.name(kind: .trigger, translations: translations, entityName: "") == "\"Turn on\" pressed")
        let dim = RegistriesDeviceAutomation(
            deviceId: "remote", domain: "zha", type: "remote_button_short_press", subtype: "dim_up"
        )
        #expect(dim.name(kind: .trigger, translations: translations, entityName: "") == "\"dim_up\" pressed")
        // No words at all: `"subtype" type`, else the type.
        #expect(dim.name(kind: .action, translations: [:], entityName: "") == "\"dim_up\" remote_button_short_press")
        #expect(light.name(kind: .action, translations: [:], entityName: "") == "turned_on")
    }

    @Test func theEntityIsNamedByItsIdOrThroughTheRegistry() {
        let registry = RegistriesDeviceAutomation.entityIdsByRegistryId(from: [
            ["id": "0123abc", "entity_id": "light.ceiling"],
            ["entity_id": "light.no_registry_id"],
        ])
        #expect(registry == ["0123abc": "light.ceiling"])
        let names = ["light.ceiling": "Ceiling light"]
        func name(_ entityId: String?) -> String {
            RegistriesDeviceAutomation(deviceId: "lamp", domain: "light", entityId: entityId)
                .entityName(entityIdsByRegistryId: registry, unknown: "unknown entity") { names[$0] }
        }
        #expect(name("0123abc") == "Ceiling light")
        #expect(name("light.ceiling") == "Ceiling light")
        #expect(name("light.gone") == "light.gone")
        #expect(name("ffff") == "<unknown entity>")
        #expect(name(nil) == "<unknown entity>")
    }
}
