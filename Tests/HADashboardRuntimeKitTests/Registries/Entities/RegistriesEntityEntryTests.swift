import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An entity's entry as `config/entity_registry/get` answers it, read from what a real server
/// sent.
struct RegistriesEntityEntryTests {
    @Test func readsAnEntityOfADevice() {
        let entry = RegistriesEntityEntry(value: RegistriesEntityFixtures.outsideTemperature)
        #expect(entry == RegistriesEntityEntry(
            id: "c19a105004b58ad3e60bae07d4afa84d",
            entityId: "sensor.outside_temperature",
            platform: "demo",
            configEntryId: "01MAACR8TGX9DCWWS8KM66PFCS",
            deviceId: "7f9b3db4211c0c08acfe9ad866082455",
            nextNamePart: "device",
            aliases: [nil],
            uniqueId: "sensor_1",
            originalDeviceClass: "temperature",
            options: ["conversation": ["should_expose": true], "sensor": ["suggested_display_precision": 1]],
            capabilities: ["state_class": "measurement"],
            createdAt: 1_797_792_736.320914,
            modifiedAt: 1_797_792_736.352512
        ))
        #expect(entry?.domain == "sensor")
        #expect(entry?.objectId == "outside_temperature")
        #expect(entry?.entryName == nil)
        #expect(entry?.hasNameAlias == true)
        #expect(entry?.namedAliases == [])
        #expect(entry?.options(of: "sensor") == ["suggested_display_precision": 1])
        #expect(entry?.options(of: "lock") == [:])
    }

    @Test func readsAnEntityWithAnAreaALabelAndAName() {
        let entry = RegistriesEntityEntry(value: RegistriesEntityFixtures.gridPower)
        #expect(entry?.entityId == "sensor.grid_power")
        #expect(entry?.areaId == "utility_room")
        #expect(entry?.deviceId == nil)
        #expect(entry?.configEntryId == nil)
        #expect(entry?.labels == ["energy"])
        #expect(entry?.name == nil)
        #expect(entry?.originalName == "Grid power")
        #expect(entry?.entryName == "Grid power")
        #expect(entry?.platform == "template")
        #expect(entry?.uniqueId == "nh_grid_power")
        #expect(entry?.nextNamePart == "area")
        #expect(entry?.categories == [:])
        #expect(entry?.disabledBy == nil)
        #expect(entry?.hiddenBy == nil)
        #expect(entry?.entityCategory == nil)
    }

    @Test func readsWhoDisabledAnEntityAndItsCategory() {
        let entry = RegistriesEntityEntry(value: RegistriesEntityFixtures.sunSolarRising)
        #expect(entry?.disabledBy == .integration)
        #expect(entry?.entityCategory == .diagnostic)
        #expect(entry?.translationKey == "solar_rising")
        #expect(entry?.capabilities == nil)
        #expect(entry?.options == [:])
    }

    @Test func readsTheOptionsOfEveryDomainAsTheyAre() {
        let entry = RegistriesEntityEntry(value: RegistriesEntityFixtures.livingRoomWindow)
        #expect(entry?.options(of: "cover") == [
            "favorite_positions": [0, 25, 50, 100], "favorite_tilt_positions": [0, 45, 90],
        ])
        #expect(entry?.originalDeviceClass == "blind")
        #expect(entry?.deviceClass == nil)
    }

    @Test func readsWhatTheUserSet() {
        let entry = RegistriesEntityEntry(value: [
            "entity_id": "cover.garage", "name": "", "original_name": "Garage", "icon": "mdi:garage",
            "original_icon": "mdi:door", "device_class": "garage", "hidden_by": "user",
            "aliases": ["Big door", .null, "Car door"], "categories": ["helpers": "doors"],
        ])
        // An empty name is the user's: the entity stands for its device, though its integration names it.
        #expect(entry?.name == "")
        #expect(entry?.entryName == nil)
        #expect(entry?.icon == "mdi:garage")
        #expect(entry?.originalIcon == "mdi:door")
        #expect(entry?.deviceClass == "garage")
        #expect(entry?.hiddenBy == .user)
        #expect(entry?.aliases == ["Big door", nil, "Car door"])
        #expect(entry?.namedAliases == ["Big door", "Car door"])
        #expect(entry?.hasNameAlias == true)
        #expect(entry?.categories == ["helpers": "doors"])
    }

    @Test func whatHasNoEntityIdIsNoEntry() {
        #expect(RegistriesEntityEntry(value: .null) == nil)
        #expect(RegistriesEntityEntry(value: ["name": "Nameless"]) == nil)
        #expect(RegistriesEntityEntry(value: ["entity_id": ""]) == nil)
    }

    @Test func whoHidAnEntityIsNamedAsTheServerNamesThem() {
        #expect(RegistriesEntityHider.allCases.map(\.rawValue) == ["user", "integration", "device", "unknown"])
        #expect(RegistriesEntityHider(value: "someone") == .unknown)
        #expect(RegistriesEntityHider(value: .null) == nil)
        #expect(RegistriesEntityHider(value: nil) == nil)
    }

    @Test func readsWhatAnUpdateAnswers() {
        let strings = RegistriesEntityStrings()
        let plain = RegistriesEntityUpdateResult(value: ["entity_entry": RegistriesEntityFixtures.gridPower])
        #expect(plain.entry?.entityId == "sensor.grid_power")
        #expect(plain.reloadDelay == nil)
        #expect(!plain.requiresRestart)
        #expect(plain.notices(strings).isEmpty)

        let delayed = RegistriesEntityUpdateResult(value: [
            "entity_entry": RegistriesEntityFixtures.sunSolarRising, "reload_delay": 30,
        ])
        #expect(delayed.reloadDelay == 30)
        #expect(delayed.notices(strings) == ["The enabled entities will be added to Home Assistant in 30 seconds"])

        let restart = RegistriesEntityUpdateResult(value: [
            "entity_entry": RegistriesEntityFixtures.sunSolarRising, "require_restart": true,
        ])
        #expect(restart.requiresRestart)
        #expect(restart.notices(strings) == ["Restart Home Assistant to finish enabling the entities"])
    }
}
