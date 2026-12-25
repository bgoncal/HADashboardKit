import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// What the settings' tables of devices, entities, integrations, automations and helpers make of
/// the registries.
struct ConfigTablesTests {
    private let registries = ConfigRegistries(
        devices: [
            ConfigDevice(id: "hub", name: "Hub", manufacturer: "Signify", areaId: "hall", configEntries: ["hue"]),
            ConfigDevice(
                id: "lamp",
                name: "Lamp",
                manufacturer: "Signify",
                areaId: "kitchen",
                viaDeviceId: "hub",
                configEntries: ["hue"]
            ),
            ConfigDevice(id: "old", name: "Old plug", configEntries: ["shelly"], disabledBy: .user),
            ConfigDevice(id: "weather", name: "Forecast", configEntries: ["met"], isService: true),
        ],
        entities: [
            ConfigEntity(entityId: "light.lamp", platform: "hue", configEntryId: "hue", deviceId: "lamp"),
            ConfigEntity(entityId: "sensor.lamp_battery", platform: "hue", configEntryId: "hue", deviceId: "lamp"),
            ConfigEntity(
                entityId: "sensor.lamp_power",
                originalName: "Power",
                platform: "hue",
                configEntryId: "hue",
                deviceId: "lamp",
                disabledBy: .integration
            ),
            ConfigEntity(entityId: "select.lamp_startup", platform: "hue", deviceId: "lamp", entityCategory: .config),
            ConfigEntity(
                entityId: "sensor.rssi",
                platform: "hue",
                deviceId: "lamp",
                isHidden: true,
                entityCategory: .diagnostic
            ),
            ConfigEntity(entityId: "event.button", platform: "hue", deviceId: "lamp"),
            ConfigEntity(entityId: "tts.speaker", platform: "cloud"),
            ConfigEntity(
                entityId: "automation.morning",
                platform: "automation",
                areaId: "kitchen",
                categories: ["automation": "lighting"]
            ),
            ConfigEntity(
                entityId: "sensor.comfort",
                originalName: "Comfort",
                platform: "template",
                configEntryId: "tpl"
            ),
        ],
        configEntries: [
            ConfigEntry(entryId: "hue", domain: "hue", title: "Hue"),
            ConfigEntry(entryId: "shelly", domain: "shelly", title: "Plug", state: .setupRetry),
            ConfigEntry(entryId: "shelly2", domain: "shelly", title: "Other plug"),
            ConfigEntry(entryId: "met", domain: "met", title: "Home"),
            ConfigEntry(entryId: "esp", domain: "esphome", title: "Garden", source: "ignore"),
            ConfigEntry(entryId: "tts", domain: "google_translate", title: "TTS", isDisabled: true),
            ConfigEntry(entryId: "tpl", domain: "template", title: "Comfort"),
        ]
    )

    private let hass = HomeAssistantSnapshot(
        states: [
            DashboardEntityState(entityId: "light.lamp", state: "on"),
            DashboardEntityState(entityId: "sensor.lamp_battery", state: "80", attributes: ["device_class": "battery"]),
            DashboardEntityState(entityId: "sensor.rssi", state: "unavailable"),
            DashboardEntityState(entityId: "sun.sun", state: "above_horizon"),
            DashboardEntityState(
                entityId: "automation.morning",
                state: "off",
                attributes: ["last_triggered": "2026-06-01T08:00:00+00:00"]
            ),
            DashboardEntityState(entityId: "automation.leaving", state: "on"),
            DashboardEntityState(entityId: "scene.dinner", state: "2026-06-01T08:00:00+00:00"),
            DashboardEntityState(entityId: "input_boolean.guests", state: "off", attributes: ["editable": true]),
            DashboardEntityState(entityId: "timer.yaml", state: "idle"),
            DashboardEntityState(entityId: "sensor.comfort", state: "Nice"),
        ],
        areas: [
            DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
            DashboardArea(areaId: "hall", name: "Hall"),
        ],
        floors: [DashboardFloor(floorId: "ground", name: "Ground floor")]
    )

    private func entity(_ entityId: String) -> HAEntity? {
        hass.states[entityId].flatMap { state in
            try? HAEntity(
                entityId: entityId,
                state: state.state,
                lastChanged: Date(),
                lastUpdated: Date(),
                attributes: state.attributes.mapValues(\.anyValue),
                context: .init(id: "", userId: nil, parentId: nil)
            )
        }
    }

    @Test func whatIsLookedUpIsWhatASearchWouldFind() {
        for device in registries.devices {
            #expect(registries.entities(ofDevice: device.id) == registries.entities.filter { $0.deviceId == device.id })
        }
        for entry in registries.configEntries {
            let id = entry.entryId
            #expect(registries.entities(ofEntry: id) == registries.entities.filter { $0.configEntryId == id })
            #expect(registries.devices(ofEntries: [id]) == registries.devices.filter { $0.configEntries.contains(id) })
        }
        #expect(registries.devices(ofEntries: ["met", "hue", "shelly"]) == registries.devices)
        #expect(registries.entities(ofDevice: "none").isEmpty)
        #expect(registries.entities(ofEntry: "none").isEmpty)
        #expect(registries.devices(ofEntries: []).isEmpty)
    }

    @Test func registriesReadAgainWithoutAChangeAreTheSame() {
        let again = ConfigRegistries(
            devices: registries.devices, entities: registries.entities, configEntries: registries.configEntries
        )
        #expect(again == registries)
        #expect(ConfigRegistries(devices: registries.devices) != registries)
    }

    @Test func aDevicesEntitiesAreSortedIntoTheCardsOfItsPage() {
        let categories = registries.entities(ofDevice: "lamp").map { DeviceEntityCategory(entity: $0) }
        #expect(categories == [.control, .sensor, .sensor, .config, .diagnostic, .event])
        #expect(DeviceEntityCategory(entity: ConfigEntity(entityId: "tts.speaker", platform: "cloud")) == .assist)
        #expect(DeviceEntityCategory.allCases.map(\.rawValue) == [
            "control", "sensor", "notify", "event", "assist", "config", "diagnostic",
        ])
    }

    @Test func theDevicesTableSaysWhereADeviceIsWhatProvidesItAndItsBattery() {
        let table = DevicesTable(
            registries: registries,
            hass: hass,
            unnamed: "Unnamed device",
            integrationName: { $0.capitalized },
            state: entity
        )
        #expect(table.rows.map(\.name) == ["Forecast", "Hub", "Lamp", "Old plug"])
        let lamp = table.rows[2]
        #expect(lamp.areaName == "Kitchen")
        #expect(lamp.floorName == "Ground floor")
        #expect(lamp.integrationNames == ["Hue"])
        #expect(lamp.viaDeviceName == "Hub")
        #expect(lamp.batteryEntityId == "sensor.lamp_battery")

        #expect(table.rows(matching: "", showingDisabled: false).map(\.name) == ["Forecast", "Hub", "Lamp"])
        #expect(table.rows(matching: "", showingDisabled: true).count == 4)
        #expect(table.rows(matching: "signify", showingDisabled: false).map(\.name) == ["Hub", "Lamp"])
        #expect(table.rows(matching: "", showingDisabled: true, integration: "shelly").map(\.name) == ["Old plug"])
        #expect(table.rows(matching: "", showingDisabled: false, areaId: "hall").map(\.name) == ["Hub"])
    }

    @Test func theDevicesTableGroupsByAColumnWithTheUngroupedLast() {
        let table = DevicesTable(
            registries: registries,
            hass: hass,
            unnamed: "Unnamed device",
            integrationName: { $0.capitalized },
            state: entity
        )
        let byArea = DevicesTable.groups(of: table.rows, by: .area)
        #expect(byArea.map(\.title) == ["Hall", "Kitchen", nil])
        #expect(byArea.last?.rows.map(\.name) == ["Forecast", "Old plug"])
        #expect(DevicesTable.groups(of: table.rows, by: .none).map(\.title) == [nil])
        #expect(DevicesTable.groups(of: table.rows, by: .manufacturer).map(\.title) == ["Signify", nil])
        #expect(DevicesTableGrouping.allCases.map(\.rawValue) == ["none", "area", "integration", "manufacturer"])
    }

    @Test func theEntitiesTableListsTheRegistryAndTheEntitiesWithoutAnEntry() {
        let table = EntitiesTable(
            registries: registries,
            hass: hass,
            stateIds: hass.entityIds,
            state: entity,
            name: { entityId, _ in entityId },
            integrationName: { $0 }
        )
        #expect(table.rows.count == registries.entities.count + 5)
        let sun = table.rows.first { $0.entityId == "sun.sun" }
        #expect(sun?.isReadOnly == true)
        #expect(sun?.status == .readOnly)
        let power = table.rows.first { $0.entityId == "sensor.lamp_power" }
        #expect(power?.name == "Power")
        #expect(power?.status == .disabled)
        #expect(table.rows.first { $0.entityId == "sensor.rssi" }?.status == .unavailable)
        #expect(table.rows.first { $0.entityId == "light.lamp" }?.areaName == "Kitchen")

        // Enabled ones to begin with, as the frontend's table.
        let enabled = table.rows(matching: "", status: EntityStatusFilter.defaultSelection)
        #expect(!enabled.contains { $0.entityId == "sensor.lamp_power" })
        #expect(enabled.contains { $0.entityId == "sun.sun" })
        // Any status chosen lets an entity through.
        #expect(table.rows(matching: "", status: [.disabled, .hidden]).map(\.entityId).sorted() == [
            "sensor.lamp_power", "sensor.rssi",
        ])
        #expect(table.rows(matching: "", status: []).count == table.rows.count)
        #expect(table.rows(matching: "lamp_p", status: []).map(\.entityId) == ["sensor.lamp_power"])
        #expect(EntityStatusFilter.allCases.map(\.rawValue) == [
            "available", "unavailable", "enabled", "disabled", "visible", "hidden", "readonly", "restored",
        ])
    }

    @Test func theEntitiesTableGroupsByAColumnWithTheUngroupedLast() {
        let table = EntitiesTable(
            registries: registries,
            hass: hass,
            stateIds: hass.entityIds,
            state: entity,
            name: { entityId, _ in entityId },
            integrationName: { $0.capitalized }
        )
        func groups(_ grouping: EntitiesTableGrouping) -> [TableGroup<EntitiesTableRow>] {
            EntitiesTable.groups(of: table.rows, by: grouping) { $0.rawValue }
        }
        let byDevice = groups(.device)
        #expect(byDevice.first { $0.title == "Lamp" }?.rows.contains { $0.entityId == "light.lamp" } == true)
        #expect(byDevice.last?.title == nil)
        #expect(byDevice.last?.rows.contains { $0.entityId == "sun.sun" } == true)
        #expect(groups(.none).map(\.title) == [nil])
        #expect(groups(.none).first?.rows == table.rows)
        #expect(groups(.area).contains { $0.title == "Kitchen" })
        #expect(groups(.integration).contains { $0.title == "Hue" })
        #expect(groups(.domain).contains { $0.title == "Light" })
        #expect(groups(.availability).map(\.title) == ["available", "unavailable"])
        #expect(groups(.visibility).map(\.title) == ["hidden", "visible"])
        #expect(groups(.enabled).map(\.title) == ["disabled", "enabled"])
        for grouping in EntitiesTableGrouping.allCases {
            #expect(groups(grouping).flatMap(\.rows).count == table.rows.count, "\(grouping)")
        }
        #expect(EntitiesTableGrouping.allCases.map(\.rawValue) == [
            "none", "device", "area", "integration", "domain", "availability", "visibility", "enabled",
        ])
    }

    @Test func devicesOfOneNameAreGroupedApartByTheirArea() {
        let row = EntitiesTableRow(entityId: "light.a", name: "A", deviceName: "Lamp", integrationName: "Hue")
        let other = EntitiesTableRow(
            entityId: "light.b",
            name: "B",
            deviceName: "Lamp",
            deviceFullName: "Lamp (Kitchen)",
            integrationName: "Hue"
        )
        let groups = EntitiesTable.groups(of: [row, other], by: .device) { $0.rawValue }
        #expect(groups.map(\.title) == ["Lamp", "Lamp (Kitchen)"])
    }

    @Test func anIntegrationKnowsItsEntries() {
        #expect(registries.entryIds(of: "shelly") == ["shelly", "shelly2"])
        #expect(registries.entryIds(of: "zha").isEmpty)
    }

    @Test func theIntegrationsPageCountsAndSaysWhatNeedsAttention() {
        let overview = IntegrationsOverview(registries: registries) { $0.capitalized }
        #expect(overview.configured.map(\.domain) == ["hue", "met", "shelly", "template"])
        #expect(overview.ignored.map(\.domain) == ["esphome"])
        #expect(overview.disabled.map(\.domain) == ["google_translate"])
        let byDomain = Dictionary(uniqueKeysWithValues: overview.configured.map { ($0.domain, $0) })
        #expect(byDomain["hue"]?.summary == IntegrationCardSummary(unit: .devices, count: 2))
        #expect(byDomain["met"]?.summary == IntegrationCardSummary(unit: .services, count: 1))
        #expect(byDomain["template"]?.summary == IntegrationCardSummary(unit: .entities, count: 1))
        #expect(byDomain["shelly"]?.state == .setupRetry)
        #expect(byDomain["shelly"]?.summary == IntegrationCardSummary(
            unit: .entries,
            count: 2,
            attention: 1,
            attentionState: .setupRetry
        ))
        #expect(byDomain["hue"]?.matches("Hu") == true)
        #expect(byDomain["hue"]?.matches("zigbee") == false)
    }

    @Test func anIntegrationCardShowsItsMostPressingState() {
        #expect(IntegrationCardSummary.state(of: [
            ConfigEntry(entryId: "a", domain: "d", title: "A", state: .setupInProgress),
            ConfigEntry(entryId: "b", domain: "d", title: "B", state: .notLoaded),
        ]) == .notLoaded)
        #expect(IntegrationCardSummary.state(of: [ConfigEntry(entryId: "a", domain: "d", title: "A")]) == .loaded)
        #expect(IntegrationCardSummary(entries: [], devices: [], entityCount: 0) == nil)
        #expect(IntegrationCardSummary(
            entries: [ConfigEntry(entryId: "a", domain: "d", title: "A", source: "yaml")],
            devices: [],
            entityCount: 0
        ) == nil)
    }

    @Test func automationsAreListedByCategoryWithWhenTheyLastRan() {
        let table = AutomationsTable(kind: .automation, registries: registries, hass: hass) { $0 }
        #expect(table.rows.map(\.entityId) == ["automation.leaving", "automation.morning"])
        let morning = table.rows[1]
        #expect(morning.isEnabled == false)
        #expect(morning.areaName == "Kitchen")
        #expect(morning.categoryId == "lighting")
        #expect(morning.lastTriggered == Date(timeIntervalSince1970: 1_780_300_800))
        let groups = table.groups(matching: "", categories: [ConfigCategory(categoryId: "lighting", name: "Lighting")])
        #expect(groups.map(\.category?.name) == ["Lighting", nil])
        #expect(groups.map { $0.rows.map(\.entityId) } == [["automation.morning"], ["automation.leaving"]])
        #expect(
            table.groups(matching: "leav", categories: [])
                .map { $0.rows.map(\.entityId) } == [["automation.leaving"]]
        )

        #expect(
            table.groups(matching: "", categories: [], among: ["automation.leaving", "automation.gone"])
                .map { $0.rows.map(\.entityId) } == [["automation.leaving"]]
        )
        #expect(table.groups(matching: "", categories: [], among: []).isEmpty)
        let scenes = AutomationsTable(kind: .scene, registries: registries, hass: hass) { $0 }
        #expect(scenes.rows.map(\.lastTriggered) == [Date(timeIntervalSince1970: 1_780_300_800)])
        #expect(scenes.rows.map(\.isEnabled) == [true])
        #expect(ConfigAutomationKind(entityId: "script.a") == .script)
        #expect(ConfigAutomationKind(entityId: "light.a") == nil)
        #expect(ConfigAutomationKind.allCases.map(\.rawValue) == ["automation", "scene", "script"])
    }

    /// A host with a server builds its snapshot with the attributes the strategies read only, so
    /// `editable` is read from the states as they are: without that every helper reads as one of
    /// YAML, and none can be changed or deleted from the helpers list.
    @Test func aHelpersEditableIsReadFromTheLiveStatesNotTheSnapshot() {
        #expect(!StrategyStateAttribute.allCases.map(\.rawValue).contains("editable"))
        let snapshot = HomeAssistantSnapshot(states: [
            DashboardEntityState(entityId: "input_boolean.agent_toggle", state: "off", attributes: [:]),
            DashboardEntityState(entityId: "timer.yaml", state: "idle", attributes: [:]),
            DashboardEntityState(entityId: "counter.unknown", state: "0", attributes: [:]),
        ])
        let live = ["input_boolean.agent_toggle": true, "timer.yaml": false]
        let table = HelpersTable(
            registries: ConfigRegistries(),
            helperEntries: [],
            hass: snapshot,
            attributes: { $1 == "editable" ? live[$0] : nil },
            name: { $0 }
        )
        #expect(table.rows.map(\.entityId) == ["counter.unknown", "input_boolean.agent_toggle", "timer.yaml"])
        #expect(table.rows.map(\.isEditable) == [false, true, false])
        // Without the live states the snapshot is all there is, and it does not say.
        let blind = HelpersTable(registries: ConfigRegistries(), helperEntries: [], hass: snapshot) { $0 }
        #expect(blind.rows.map(\.isEditable) == [false, false, false])
    }

    @Test func helpersAreTheHelperDomainsAndTheHelperIntegrationsEntities() {
        let table = HelpersTable(
            registries: registries,
            helperEntries: [ConfigEntry(entryId: "tpl", domain: "template", title: "Comfort")],
            hass: hass
        ) { $0 }
        #expect(table.rows.map(\.entityId) == ["input_boolean.guests", "sensor.comfort", "timer.yaml"])
        #expect(table.rows.map(\.type) == ["input_boolean", "template", "timer"])
        #expect(table.rows.map(\.isEditable) == [true, true, false])
        #expect(HelperDomain.allCases.map(\.rawValue) == [
            "input_boolean", "input_button", "input_text", "input_number", "input_datetime", "input_select",
            "counter", "timer", "schedule",
        ])
    }

    /// Every kind of row the frontend lists: a helper of an integration set up in the interface or
    /// in YAML, one the registry does not know, an entry that has no entity, a disabled entity.
    @Test func helpersAreThoseOfTheHelperIntegrationsToo() {
        let registries = ConfigRegistries(entities: [
            ConfigEntity(entityId: "sensor.meter", platform: "utility_meter", configEntryId: "meter"),
            ConfigEntity(entityId: "sensor.yaml", platform: "template"),
            ConfigEntity(entityId: "sensor.gone", platform: "template"),
            ConfigEntity(entityId: "light.lamp", platform: "hue", configEntryId: "hue"),
            ConfigEntity(
                entityId: "sensor.off",
                originalName: "Switched off",
                platform: "derivative",
                configEntryId: "off",
                disabledBy: .user
            ),
        ])
        let table = HelpersTable(
            registries: registries,
            helperEntries: [
                ConfigEntry(entryId: "meter", domain: "utility_meter", title: "Meter"),
                ConfigEntry(entryId: "off", domain: "derivative", title: "Switched off"),
                ConfigEntry(entryId: "broken", domain: "group", title: "Broken", state: .setupError),
            ],
            integrations: HelperIntegrations(
                manifests: [
                    ["domain": "template", "integration_type": "helper"],
                    ["domain": "utility_meter", "integration_type": "helper"],
                    ["domain": "derivative", "integration_type": "helper"],
                    ["domain": "group", "integration_type": "helper"],
                    ["domain": "hue", "integration_type": "hub"],
                    ["domain": "sun"],
                ],
                entitySources: [
                    "group.family": ["domain": "group"],
                    "light.lamp": ["domain": "hue"],
                    "sun.sun": ["domain": "sun"],
                ]
            ),
            hass: HomeAssistantSnapshot(states: [
                DashboardEntityState(entityId: "sensor.meter", state: "1"),
                DashboardEntityState(entityId: "sensor.yaml", state: "2"),
                DashboardEntityState(entityId: "sensor.gone", state: "unavailable", attributes: ["restored": true]),
                DashboardEntityState(entityId: "light.lamp", state: "on"),
                DashboardEntityState(entityId: "sun.sun", state: "above_horizon"),
                DashboardEntityState(entityId: "group.family", state: "home"),
                DashboardEntityState(entityId: "timer.old", state: "idle", attributes: ["restored": true]),
            ])
        ) { $0 }
        #expect(table.rows == [
            HelpersTableRow(
                entry: ConfigEntry(entryId: "broken", domain: "group", title: "Broken", state: .setupError)
            ),
            HelpersTableRow(entityId: "group.family", name: "group.family", type: "group", isEditable: false),
            HelpersTableRow(entityId: "sensor.meter", name: "sensor.meter", type: "utility_meter"),
            HelpersTableRow(entityId: "sensor.yaml", name: "sensor.yaml", type: "template", isEditable: false),
            HelpersTableRow(entityId: "sensor.off", name: "Switched off", type: "derivative", isDisabled: true),
            HelpersTableRow(entityId: "timer.old", name: "timer.old", type: "timer", isEditable: false),
        ])
        #expect(table.rows.map(\.status).first == .withoutEntity(.setupError))
        #expect(table.rows.filter { $0.matches("broken") }.map(\.id) == ["broken"])
        #expect(table.rows.filter { $0.matches("sensor.") }.count == 3)
    }

    @Test func theHelperIntegrationsAreReadWithTheirEntities() {
        #expect(SystemPagesServerRequest.integrationManifests.call == .read("manifest/list"))
        #expect(SystemPagesServerRequest.entitySources.call == .read("entity/source"))
        #expect(HelperIntegrations(manifests: .null, entitySources: .null) == HelperIntegrations())
    }
}
