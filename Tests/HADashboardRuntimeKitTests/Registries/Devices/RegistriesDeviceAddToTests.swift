import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a device is added to: `ha-device-add-to-dialog` and `src/dialogs/add-to/add-to.ts`.
struct RegistriesDeviceAddToTests {
    @Test func theOptionsAreTheFrontendsKeys() {
        #expect(RegistriesDeviceAddTo.allCases.map(\.rawValue) == [
            "automation_trigger", "automation_condition", "automation_action", "script_action", "scene",
        ])
        #expect(RegistriesDeviceAddTo.options(canCreateScene: false) == [
            .automationTrigger, .automationCondition, .automationAction, .scriptAction,
        ])
        #expect(RegistriesDeviceAddTo.options(canCreateScene: true).last == .scene)
        #expect(RegistriesDeviceAddTo.allCases.map(\.automationKind) == [.trigger, .condition, .action, .action, nil])
    }

    @Test func theAddressesAreTheOnesTheFrontendGoesTo() {
        #expect(RegistriesDeviceAddTo.automationTrigger.path(forDeviceId: "abc")
            == "/config/automation/edit/new?add_automation_element=trigger&target_device_id=abc")
        #expect(RegistriesDeviceAddTo.automationCondition.path(forDeviceId: "abc")
            == "/config/automation/edit/new?add_automation_element=condition&target_device_id=abc")
        #expect(RegistriesDeviceAddTo.automationAction.path(forDeviceId: "abc")
            == "/config/automation/edit/new?add_automation_element=action&target_device_id=abc")
        #expect(RegistriesDeviceAddTo.scriptAction.path(forDeviceId: "abc")
            == "/config/script/edit/new?add_automation_element=action&target_device_id=abc")
        #expect(RegistriesDeviceAddTo.scene.path(forDeviceId: "abc") == "/config/scene/edit/new")
    }

    @Test func anAreaIsAddedAtTheSameAddresses() {
        #expect(RegistriesDeviceAddTo.allCases.map { $0.path(forAreaId: "kitchen") } == [
            "/config/automation/edit/new?add_automation_element=trigger&target_area_id=kitchen",
            "/config/automation/edit/new?add_automation_element=condition&target_area_id=kitchen",
            "/config/automation/edit/new?add_automation_element=action&target_area_id=kitchen",
            "/config/script/edit/new?add_automation_element=action&target_area_id=kitchen",
            "/config/scene/edit/new",
        ])
    }

    @Test func anAreasEntitiesAreItsOwnAndItsDevices() {
        let registries = ConfigRegistries(
            devices: [ConfigDevice(id: "hob", areaId: "kitchen")],
            entities: [
                ConfigEntity(entityId: "light.kitchen", platform: "hue", areaId: "kitchen"),
                ConfigEntity(entityId: "switch.hob", platform: "hue", deviceId: "hob"),
                ConfigEntity(entityId: "switch.moved", platform: "hue", deviceId: "hob", areaId: "garden"),
                ConfigEntity(entityId: "light.nowhere", platform: "hue"),
            ]
        )
        #expect(registries.entities(ofArea: "kitchen").map(\.entityId) == ["light.kitchen", "switch.hob"])
    }

    @Test func aSceneKeepsWhatScenesKeep() {
        #expect(RegistriesSceneIgnoredDomain.allCases.map(\.rawValue) == [
            "binary_sensor", "button", "configuration", "device_tracker", "event", "image_processing", "infrared",
            "input_button", "persistent_notification", "person", "radio_frequency", "scene", "schedule", "script",
            "sensor", "sun", "update", "weather", "zone",
        ])
        let entities = [
            ConfigEntity(entityId: "light.ceiling", platform: "hue"),
            ConfigEntity(entityId: "sensor.power", platform: "hue"),
            ConfigEntity(entityId: "switch.led", platform: "hue", entityCategory: .config),
            ConfigEntity(entityId: "light.hidden", platform: "hue", isHidden: true),
            ConfigEntity(entityId: "light.no_state", platform: "hue"),
        ]
        #expect(RegistriesDeviceAddTo.sceneEntityIds(of: entities) { $0 != "light.no_state" } == ["light.ceiling"])
    }

    @Test func theWordsAreTheDialogs() {
        let strings = RegistriesDeviceStrings()
        #expect(RegistriesDeviceAddTo.allCases.map(strings.addToOption) == [
            "Create as a new trigger", "Create as a new condition", "Create as a new action",
            "Create as a new action", "Create as a new scene",
        ])
        #expect(strings.addToTitle("Ceiling light") == "Add Ceiling light to…")
        #expect(RegistriesDeviceAutomationKind.allCases.map(strings.noAutomations) == [
            "No triggers", "No conditions", "No actions",
        ])
    }
}
