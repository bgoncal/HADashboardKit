@testable import HADashboardRuntimeKit
import Testing

/// The names and the order a device's page gives the device's entities.
struct DeviceEntityListTests {
    private func entity(
        _ id: String,
        name: String? = nil,
        originalName: String? = nil,
        disabledBy: RegistryDisabler? = nil
    ) -> ConfigEntity {
        ConfigEntity(
            entityId: id,
            name: name,
            originalName: originalName,
            platform: "hue",
            deviceId: "lamp",
            disabledBy: disabledBy
        )
    }

    @Test func theDevicesMainEntityComesFirstUnderItsName() {
        let list = DeviceEntityList(
            entities: [
                entity("switch.lamp_do_not_disturb", originalName: "Do not disturb"),
                entity("light.lamp"),
                entity("switch.lamp_adaptive", originalName: "Adaptive lighting"),
                entity("sensor.lamp_power", originalName: "Power", disabledBy: .integration),
            ],
            deviceName: "Lamp"
        )

        #expect(list.enabled.map(\.name) == ["Lamp", "Adaptive lighting", "Do not disturb"])
        #expect(list.enabled.map(\.id) == ["light.lamp", "switch.lamp_adaptive", "switch.lamp_do_not_disturb"])
        #expect(list.disabled.map(\.name) == ["Power"])
    }

    @Test(arguments: [
        ("Lamp", nil),
        ("Lamp power", "Power"),
        ("lamp: power", "Power"),
        ("Lamp - iPhone battery", "iPhone battery"),
        ("Lampshade", "Lampshade"),
        ("Lamp ", "Lamp "),
        ("", nil),
    ] as [(String, String?)])
    func aNameLosesItsDevicesInFront(original: String, expected: String?) {
        #expect(entity("sensor.lamp", originalName: original).ownName(deviceName: "Lamp") == expected)
    }

    @Test func theNameTheUserGaveGoesBeforeTheIntegrations() {
        let renamed = entity("sensor.lamp", name: "Usage", originalName: "Power")
        #expect(renamed.ownName(deviceName: "Lamp") == "Usage")
        #expect(renamed.ownName(deviceName: "") == "Usage")
    }
}
