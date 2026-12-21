import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The registries the settings' pages read, their vocabularies, and what the pages make of them.
struct ConfigRegistriesTests {
    @Test func vocabulariesAreNamedAsTheServerNamesThem() {
        #expect(RegistryDisabler.allCases.map(\.rawValue) == [
            "user", "integration", "config_entry", "device", "hass", "unknown",
        ])
        #expect(RegistryEntityCategory.allCases.map(\.rawValue) == ["config", "diagnostic", "unknown"])
        #expect(ConfigEntryState.allCases.map(\.rawValue) == [
            "loaded", "setup_error", "migration_error", "setup_retry", "not_loaded", "failed_unload",
            "setup_in_progress", "unload_in_progress", "unknown",
        ])
        #expect(ConfigEntryType.allCases.map(\.rawValue) == ["device", "hub", "service", "hardware", "helper"])
        #expect(ConfigCategoryScope.allCases.map(\.rawValue) == ["automation", "scene", "script", "helpers"])
        #expect(ConfigUserGroup.allCases.map(\.rawValue) == [
            "system-admin", "system-users", "system-read-only", "unknown",
        ])
        #expect(RelatedItemType.allCases.map(\.rawValue) == [
            "area", "automation", "automation_blueprint", "config_entry", "device", "entity", "floor", "group",
            "integration", "label", "person", "scene", "script", "script_blueprint",
        ])
    }

    @Test func whatTheServerAddedLaterIsUnknown() {
        #expect(RegistryDisabler(value: "someone") == .unknown)
        #expect(RegistryDisabler(value: nil) == nil)
        #expect(RegistryEntityCategory(value: "system") == .unknown)
        #expect(ConfigEntryState(value: "exploded") == .unknown)
        #expect(ConfigUserGroup(value: "system-guests") == .unknown)
    }

    @Test func entryStatesThatFailedAreErrors() {
        #expect(ConfigEntryState.allCases.filter(\.isError) == [
            .setupError,
            .migrationError,
            .setupRetry,
            .failedUnload,
        ])
    }

    @Test func requestsAreSentWithTheFrontendsFields() {
        #expect(ConfigServerRequest.devices.data == [:])
        #expect(ConfigServerRequest.configEntries(types: []).data == [:])
        #expect(ConfigServerRequest.configEntries(types: [.helper]).data == ["type_filter": ["helper"]])
        #expect(ConfigServerRequest.categories(scope: .automation).data == ["scope": "automation"])
        #expect(ConfigServerRequest.related(.area, id: "kitchen").data == ["item_type": "area", "item_id": "kitchen"])
        #expect(ConfigServerRequest.automationConfiguration(entityId: "automation.a").data == [
            "entity_id": "automation.a",
        ])
    }

    @Test func aDeviceIsReadInFull() {
        let device = ConfigDevice(value: [
            "id": "d", "name": "Lamp", "name_by_user": "Desk lamp", "manufacturer": "IKEA", "model_id": "E27",
            "config_entries": ["a", "b"], "primary_config_entry": "b", "entry_type": "service",
            "disabled_by": "user", "connections": [["mac", "00:11"]], "via_device_id": "hub",
        ])
        #expect(device?.displayName == "Desk lamp")
        #expect(device?.modelName == "E27")
        #expect(device?.orderedConfigEntries == ["b", "a"])
        #expect(device?.isService == true)
        #expect(device?.disabledBy == .user)
        #expect(device?.connections == [["mac", "00:11"]])
        #expect(device?.viaDeviceId == "hub")
        #expect(ConfigDevice(value: ["name": "No id"]) == nil)
    }

    @Test func anEntityIsReadInFull() {
        let entity = ConfigEntity(value: [
            "entity_id": "sensor.power", "platform": "hue", "original_name": "Power", "disabled_by": "integration",
            "hidden_by": "user", "entity_category": "diagnostic", "categories": ["automation": "c"],
            "labels": ["l"], "has_entity_name": true,
        ])
        #expect(entity == ConfigEntity(
            entityId: "sensor.power",
            originalName: "Power",
            platform: "hue",
            labels: ["l"],
            disabledBy: .integration,
            isHidden: true,
            entityCategory: .diagnostic,
            hasEntityName: true,
            categories: ["automation": "c"]
        ))
        #expect(entity?.domain == "sensor")
    }

    @Test func entriesPeopleZonesTagsAndUsersAreRead() {
        let entry = ConfigEntry(value: [
            "entry_id": "e", "domain": "shelly", "title": "Plug", "source": "ignore", "state": "setup_retry",
            "disabled_by": "user", "reason": "Unreachable",
        ])
        #expect(entry == ConfigEntry(
            entryId: "e",
            domain: "shelly",
            title: "Plug",
            source: "ignore",
            state: .setupRetry,
            isDisabled: true,
            reason: "Unreachable"
        ))
        #expect(entry?.isIgnored == true)

        let people = ConfigPerson.list(from: [
            "storage": [["id": "b", "name": "Bruno"], ["id": "a", "name": "Anna", "user_id": "u"]],
            "config": [["id": "g", "name": "Guest"]],
        ])
        #expect(people.map(\.name) == ["Anna", "Bruno", "Guest"])
        #expect(people.map(\.isFromYAML) == [false, false, true])

        let zones = ConfigZone.list(from: [["id": "z", "name": "Gym", "radius": 50, "passive": true, "latitude": 1]])
        #expect(zones == [ConfigZone(id: "z", name: "Gym", latitude: 1, radius: 50, isPassive: true)])

        let tags = ConfigTag.list(from: [
            ["id": "t", "last_scanned": "2026-06-01T08:00:00+00:00"],
            ["id": "u", "name": "Door"],
        ])
        #expect(tags.map(\.displayName) == ["t", "Door"])
        #expect(tags[0].lastScanned == Date(timeIntervalSince1970: 1_780_300_800))

        let users = ConfigUser.list(from: [
            ["id": "1", "name": "Zoe", "group_ids": ["system-users"]],
            ["id": "2", "name": "Bruno", "is_owner": true, "group_ids": ["system-admin"]],
        ])
        #expect(users.map(\.name) == ["Bruno", "Zoe"])
        #expect(users.map(\.isAdmin) == [true, false])

        let labels = ConfigLabel.list(from: [
            ["label_id": "b", "name": "Security"],
            ["label_id": "a", "name": "Energy"],
        ])
        #expect(labels.map(\.labelId) == ["a", "b"])
    }

    @Test func relatedItemsAreReadByKind() {
        let related = RelatedItems(value: ["automation": ["automation.a"], "scene": ["scene.b"], "new_kind": ["x"]])
        #expect(related[.automation] == ["automation.a"])
        #expect(related[.scene] == ["scene.b"])
        #expect(related[.script] == [])
        #expect(related.ids.count == 2)
    }

    @Test func registriesLookUpDevicesEntriesAndAreas() {
        let registries = ConfigRegistries(
            devices: [ConfigDevice(id: "d", areaId: "kitchen", configEntries: ["a", "b"], primaryConfigEntry: "b")],
            entities: [
                ConfigEntity(entityId: "light.a", platform: "hue", deviceId: "d"),
                ConfigEntity(entityId: "light.b", platform: "hue", deviceId: "d", areaId: "hall"),
            ],
            configEntries: [
                ConfigEntry(entryId: "a", domain: "hue", title: "Hue"),
                ConfigEntry(entryId: "b", domain: "zha", title: "ZHA"),
            ]
        )
        let device = registries.devices[0]
        #expect(registries.domains(of: device) == ["zha", "hue"])
        #expect(registries.entities(ofDevice: "d").count == 2)
        #expect(registries.areaId(of: registries.entities[0]) == "kitchen")
        #expect(registries.areaId(of: registries.entities[1]) == "hall")
    }

    @Test func theAreasPageListsFloorsThenOtherAreasWithWhatEachHolds() {
        let hass = HomeAssistantSnapshot(
            entities: [
                DashboardEntityRegistryEntry(entityId: "light.a", areaId: "kitchen"),
                DashboardEntityRegistryEntry(entityId: "light.b", deviceId: "d", areaId: nil),
            ],
            devices: [
                DashboardDevice(id: "d", areaId: "kitchen"),
                DashboardDevice(id: "s", areaId: "kitchen", isService: true),
            ],
            areas: [
                DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
                DashboardArea(areaId: "attic", name: "Attic"),
                DashboardArea(areaId: "shed", name: "Shed", floorId: "gone"),
            ],
            floors: [DashboardFloor(floorId: "ground", name: "Ground floor")]
        )
        let overview = AreasOverview(hass: hass)
        #expect(overview.floors.map(\.floor.floorId) == ["ground"])
        #expect(overview.floors[0].areas.map(\.areaId) == ["kitchen"])
        #expect(overview.otherAreas.map(\.areaId) == ["attic", "shed"])
        #expect(overview.stats["kitchen"] == AreaStats(devices: 1, services: 1, entities: 1))
        #expect(overview.stats["attic"] == AreaStats())
    }

    @Test func anAreasPageSplitsItsAutomationsAssignedFromTargeting() {
        let members = AreaMembers(
            areaId: "kitchen",
            devices: [
                ConfigDevice(id: "b", name: "B", areaId: "kitchen"),
                ConfigDevice(id: "a", name: "A", areaId: "kitchen"),
            ],
            entities: [
                ConfigEntity(entityId: "light.direct", platform: "hue", areaId: "kitchen"),
                ConfigEntity(entityId: "light.through_device", platform: "hue", deviceId: "a"),
                ConfigEntity(entityId: "light.elsewhere", platform: "hue", deviceId: "a", areaId: "hall"),
                ConfigEntity(entityId: "automation.direct", platform: "automation", areaId: "kitchen"),
                ConfigEntity(entityId: "script.through_device", platform: "script", deviceId: "b"),
            ],
            related: RelatedItems(ids: [.automation: ["automation.direct", "automation.targeting"]]),
            name: { $0.name ?? "" }
        )
        #expect(members.devices.map(\.id) == ["a", "b"])
        #expect(members.entities.map(\.entityId) == ["light.direct"])
        #expect(members.assigned[.automation] == ["automation.direct"])
        #expect(members.targeting[.automation] == ["automation.targeting"])
        #expect(members.assigned[.script] == ["script.through_device"])
        #expect(members.targeting[.scene] == [])
    }
}
