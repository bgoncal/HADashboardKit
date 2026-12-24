import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The energy configuration: its lists, the cards and editors made of them, and what is saved, as
/// the frontend's `ha-config-energy` and its settings and editor components do it.
struct EnergyConfigTests {
    private let electricity = EnergyConfigTab.electricity
    private var grid: EnergyConfigGroup { EnergyConfigGroup(tab: .electricity, kind: .grid) }
    private var solar: EnergyConfigGroup { EnergyConfigGroup(tab: .electricity, kind: .solar) }
    private var gas: EnergyConfigGroup { EnergyConfigGroup(tab: .gas, kind: .gas) }

    /// As Home Assistant 2026.12 answers `energy/get_prefs`.
    private let document = EnergyConfigDocument(value: [
        "energy_sources": [
            .object([
                "type": "grid", "name": "Grid", "stat_energy_from": "sensor.grid_import",
                "stat_energy_to": "sensor.grid_export", "stat_cost": .null, "stat_compensation": .null,
                "entity_energy_price": .null, "number_energy_price": 0.3, "entity_energy_price_export": .null,
                "number_energy_price_export": .null, "stat_rate": "sensor.grid_power",
            ]),
            .object([
                "type": "solar", "stat_energy_from": "sensor.solar", "config_entry_solar_forecast": .null,
            ]),
            ["type": "battery", "stat_energy_from": "sensor.discharge", "stat_energy_to": "sensor.charge"],
            ["type": "solar", "name": "Garage", "stat_energy_from": "sensor.garage_solar"],
        ],
        "device_consumption": [
            ["stat_consumption": "sensor.fridge", "name": "Fridge"],
            ["stat_consumption": "sensor.oven", "included_in_stat": "sensor.fridge"],
        ],
        "device_consumption_water": [["stat_consumption": "sensor.shower"]],
        "device_consumption_gas": [],
    ])

    // MARK: - Vocabularies

    @Test func vocabulariesAreNamedAsTheServerAndTheFrontendNameThem() {
        #expect(EnergyConfigSection.allCases.map(\.rawValue) == [
            "energy_sources", "device_consumption", "device_consumption_water", "device_consumption_gas",
            "device_consumption_heat", "fixed_costs",
        ])
        #expect(EnergyFixedCostPeriod.allCases.map(\.rawValue) == ["day", "month", "year", "unknown"])
        #expect(EnergyFixedCostPeriod(serverValue: "week") == .unknown)
        #expect(EnergyFixedCostPeriod.offered == [.day, .month, .year])
        #expect(EnergyConfigCostChoice.allCases.map(\.rawValue) == ["no-costs", "statistic", "entity", "number"])
    }

    // MARK: - Cards

    @Test func aTabsCardsAreInTheFrontendsOrder() {
        #expect(EnergyConfigGroup.groups(of: .electricity).map(\.kind) == [
            .grid, .fixedCost, .solar, .home, .battery, .device,
        ])
        #expect(EnergyConfigGroup.groups(of: .gas).map(\.kind) == [.gas, .fixedCost, .device])
        #expect(EnergyConfigGroup.groups(of: .water).map(\.kind) == [.water, .fixedCost, .device])
        #expect(EnergyConfigGroup.groups(of: .heat).map(\.kind) == [.heat, .fixedCost, .device])
        // Every card's kind is one its tab's editor pages take.
        for tab in EnergyConfigFeatures(heatAndFixedCosts: true).tabs {
            #expect(Set(EnergyConfigGroup.groups(of: tab).map(\.kind)) == Set(tab.editorKinds))
        }
    }

    @Test func aCardsItemsAreKeptInTheListOfItsKind() {
        #expect(grid.section == .energySources)
        #expect(EnergyConfigGroup(tab: .electricity, kind: .device).section == .devices)
        #expect(EnergyConfigGroup(tab: .gas, kind: .device).section == .gasDevices)
        #expect(EnergyConfigGroup(tab: .water, kind: .device).section == .waterDevices)
        #expect(EnergyConfigGroup(tab: .heat, kind: .device).section == .heatDevices)
        #expect(EnergyConfigGroup(tab: .water, kind: .fixedCost).section == .fixedCosts)
        #expect(grid.itemType == "grid")
        #expect(EnergyConfigGroup(tab: .electricity, kind: .fixedCost).itemType == "grid")
        #expect(EnergyConfigGroup(tab: .heat, kind: .fixedCost).itemType == "heat")
        #expect(EnergyConfigGroup(tab: .gas, kind: .device).itemType == nil)
    }

    @Test func theItemsOfACardAreThoseOfItsTypeWithTheirPlaceInTheList() {
        #expect(document.items(in: solar).map(\.index) == [1, 3])
        #expect(document.items(in: solar).map(\.key) == ["sensor.solar", "sensor.garage_solar"])
        #expect(document.items(in: grid).map(\.key) == ["sensor.grid_import"])
        #expect(document.items(in: EnergyConfigGroup(tab: .electricity, kind: .device)).map(\.key) == [
            "sensor.fridge", "sensor.oven",
        ])
        #expect(document.items(in: EnergyConfigGroup(tab: .heat, kind: .device)).isEmpty)
        #expect(document.item(in: solar, key: "sensor.garage_solar")?.name == "Garage")
        #expect(document.item(in: solar, key: "sensor.solar")?.name == nil)
        #expect(document.item(in: solar, key: "sensor.solar")?.labelStatistic == "sensor.solar")
        #expect(document.item(in: solar, key: "nope") == nil)
        #expect(document.item(in: solar, key: "sensor.garage_solar")?.route.address
            == "/config/energy/electricity/solar/sensor.garage_solar")
        #expect(solar.route(key: nil).address == "/config/energy/electricity/solar/new")
    }

    @Test func anItemIsFoundByItsFirstStatistic() {
        #expect(grid.key(of: ["stat_energy_to": "sensor.export", "stat_rate": "sensor.power"]) == "sensor.export")
        #expect(grid.key(of: ["stat_rate": "sensor.power"]) == "sensor.power")
        let battery = EnergyConfigGroup(tab: .electricity, kind: .battery)
        #expect(battery.key(of: ["stat_energy_from": "sensor.out", "stat_energy_to": "sensor.in"]) == "sensor.out")
        #expect(
            battery.key(of: ["stat_energy_from_grid": "sensor.g", "stat_energy_to_home": "sensor.h"]) == "sensor.h"
        )
        #expect(battery.key(of: ["stat_energy_from_solar": "sensor.s"]) == "sensor.s")
        let home = EnergyConfigGroup(tab: .electricity, kind: .home)
        #expect(home.key(of: ["stat_energy_to": "sensor.home"]) == "sensor.home")
        #expect(EnergyConfigGroup(tab: .gas, kind: .fixedCost).key(of: ["id": "abc", "name": "Fee"]) == "abc")
        #expect(gas.key(of: [:]) == "")
    }

    @Test func fixedCostsShowNextToASourceOfTheirTypeOrWhileAnyAreLeft() {
        #expect(document.showsFixedCosts(on: .electricity))
        #expect(!document.showsFixedCosts(on: .gas))
        #expect(document.groups(on: .gas, features: EnergyConfigFeatures(heatAndFixedCosts: true)).map(\.kind) == [.gas, .device])
        let withCost = EnergyConfigDocument(value: ["fixed_costs": [["id": "a", "type": "gas", "name": "Fee"]]])
        #expect(withCost.showsFixedCosts(on: .gas))
        #expect(!withCost.showsFixedCosts(on: .water))
        #expect(!withCost.showsFixedCosts(on: .unknown))
    }

    @Test func nothingSetUpIsWhatTheSetUpIsShownFor() {
        #expect(EnergyConfigDocument().isEmpty)
        #expect(EnergyConfigDocument(value: nil).isEmpty)
        #expect(EnergyConfigDocument(value: ["energy_sources": [], "device_consumption": []]).isEmpty)
        #expect(EnergyConfigDocument(value: ["fixed_costs": [["id": "a"]]]).isEmpty)
        #expect(!document.isEmpty)
        #expect(!EnergyConfigDocument(value: ["device_consumption_water": [["stat_consumption": "a"]]]).isEmpty)
    }

    // MARK: - New items

    @Test func aNewItemStartsAsTheFrontendsEmptyOneWithItsNullsWrittenOut() {
        #expect(grid.emptyItem() == [
            "type": "grid", "stat_energy_from": .null, "stat_energy_to": .null, "stat_cost": .null,
            "stat_compensation": .null, "entity_energy_price": .null, "number_energy_price": .null,
            "entity_energy_price_export": .null, "number_energy_price_export": .null,
        ])
        #expect(grid.emptyItem().count == 9)
        #expect(solar.emptyItem() == ["type": "solar", "stat_energy_from": "", "config_entry_solar_forecast": .null])
        let home = EnergyConfigGroup(tab: .electricity, kind: .home)
        #expect(home.emptyItem() == ["type": "home", "stat_energy_to": ""])
        #expect(gas.emptyItem() == [
            "type": "gas", "stat_energy_from": "", "stat_cost": .null, "entity_energy_price": .null,
            "number_energy_price": .null,
        ])
        #expect(EnergyConfigGroup(tab: .water, kind: .device).emptyItem() == ["stat_consumption": ""])
        #expect(EnergyConfigGroup(tab: .heat, kind: .fixedCost).emptyItem(id: "abc") == [
            "id": "abc", "type": "heat", "name": "", "number_amount": .null, "entity_amount": .null, "period": "day",
        ])
    }

    // MARK: - Saving

    @Test func anItemIsSavedInItsPlaceAndANewOneAtTheEnd() throws {
        let garage = try #require(document.item(in: solar, key: "sensor.garage_solar"))
        var changed = garage.value
        changed["name"] = "Garage roof"
        let saved = document.saving(changed, in: solar, replacing: garage)
        #expect(saved.items(in: solar).map(\.name) == [nil, "Garage roof"])
        #expect(saved.items(in: solar).map(\.index) == [1, 3])
        let added = document.saving(["type": "solar", "stat_energy_from": "sensor.shed"], in: solar, replacing: nil)
        #expect(added.items(in: solar).map(\.key) == ["sensor.solar", "sensor.garage_solar", "sensor.shed"])
        #expect(added.items(in: solar).last?.index == 4)
    }

    @Test func theWholeConfigurationIsSentWithOnlyTheListsTheServerSent() throws {
        let garage = try #require(document.item(in: solar, key: "sensor.garage_solar"))
        let saved = document.saving(garage.value, in: solar, replacing: garage).value
        #expect(Set(saved.objectValue?.keys.map { $0 } ?? []) == [
            "energy_sources", "device_consumption", "device_consumption_water", "device_consumption_gas",
        ])
        // The grid connection's `null`s are sent back as they came.
        let sentGrid = saved.objectValue?["energy_sources"]?.arrayValue?.first?.objectValue
        #expect(sentGrid?.count == 11)
        #expect(sentGrid?["stat_cost"] == .some(.null))
        // A list the server did not have is only sent once something is put in it.
        let heat = EnergyConfigGroup(tab: .heat, kind: .device)
        let withHeat = document.saving(["stat_consumption": "sensor.radiator"], in: heat, replacing: nil)
        #expect(withHeat.value.objectValue?["device_consumption_heat"] == [["stat_consumption": "sensor.radiator"]])
    }

    @Test func anItemThatMovedIsFoundAgainByItsKey() throws {
        let garage = try #require(document.item(in: solar, key: "sensor.garage_solar"))
        let first = try #require(document.item(in: solar, key: "sensor.solar"))
        let shifted = try #require(document.removing(first))
        #expect(shifted.items(in: solar).map(\.index) == [2])
        // The editor still holds the item where it was; it is saved where it is now.
        var changed = garage.value
        changed["stat_rate"] = "sensor.garage_power"
        let saved = shifted.saving(changed, in: solar, replacing: garage)
        #expect(saved.items(in: solar).count == 1)
        #expect(saved.items(in: solar).first?.value["stat_rate"] == "sensor.garage_power")
        #expect(shifted.removing(first) == nil)
    }

    @Test func removingAnItemLeavesTheOthersOfItsList() throws {
        let fridge = try #require(document.items(in: EnergyConfigGroup(tab: .electricity, kind: .device)).first)
        let removed = try #require(document.removing(fridge))
        #expect(removed.items(in: fridge.group).map(\.key) == ["sensor.oven"])
        #expect(removed.items(in: solar).count == 2)
    }

    @Test func everyStatisticTheConfigurationNamesIsListedOnce() {
        #expect(Set(document.referencedStatisticIds) == [
            "sensor.grid_import", "sensor.grid_export", "sensor.grid_power", "sensor.solar", "sensor.discharge",
            "sensor.charge", "sensor.garage_solar", "sensor.fridge", "sensor.oven", "sensor.shower",
        ])
        #expect(document.referencedStatisticIds.count == 10)
    }

    // MARK: - Editors

    @Test func everyEditorsFieldsFillKeysOfItsItemAndNameTheirWords() {
        let groups = EnergyConfigFeatures(heatAndFixedCosts: true).tabs.flatMap(EnergyConfigGroup.groups(of:))
        for group in groups {
            #expect(!group.fields.isEmpty, "\(group)")
            #expect(Set(group.fields.map(\.key)).count == group.fields.count, "\(group)")
        }
        #expect(grid.fields.map(\.key) == [
            "stat_energy_from", "stat_energy_to", "name", "power_config", "stat_cost", "stat_compensation",
        ])
        #expect(solar.fields.map(\.key) == ["stat_energy_from", "name", "stat_rate", "config_entry_solar_forecast"])
        #expect(solar.fields.filter(\.isRequired).map(\.key) == ["stat_energy_from"])
        #expect(gas.fields.map(\.key) == ["stat_energy_from", "name", "stat_rate", "stat_cost"])
        #expect(
            gas.fields.first?.kind == .statistic(unitClasses: ["volume", "energy"], deviceClasses: ["gas", "energy"])
        )
        #expect(EnergyConfigGroup(tab: .electricity, kind: .battery).fields.map(\.key) == [
            "measurement", "stat_energy_to", "stat_energy_from", "name", "power_config", "stat_soc", "capacity",
        ])
        #expect(EnergyConfigGroup(tab: .water, kind: .device).fields.map(\.label) == [
            "device_consumption_water.dialog.device_consumption_water",
            "device_consumption_water.dialog.display_name",
            "device_consumption_water.dialog.device_consumption_water_flow_rate",
            "device_consumption_water.dialog.included_in_device",
        ])
        let fixedCost = EnergyConfigGroup(tab: .gas, kind: .fixedCost)
        #expect(fixedCost.fields.map(\.key) == ["name", "number_amount", "period"])
        #expect(EnergyConfigGroup(tab: .electricity, kind: .unknown).fields.isEmpty)
    }

    @Test func aNewSourceCanBeSavedOnceItsRequiredFieldsAreFilled() {
        var draft = EnergyConfigDraft(group: solar, item: nil)
        #expect(!draft.isDirty)
        #expect(!draft.isValid())
        draft.setText("sensor.shed", for: "stat_energy_from")
        #expect(draft.isDirty)
        #expect(draft.isValid())
        draft.setText("Shed", for: "name")
        draft.setText("sensor.shed_power", for: "stat_rate")
        draft.solarForecasts = ["entry1"]
        #expect(draft.value == [
            "type": "solar", "stat_energy_from": "sensor.shed", "name": "Shed", "stat_rate": "sensor.shed_power",
            "config_entry_solar_forecast": ["entry1"],
        ])
        // What is emptied goes back to how a new item has it: left out, empty, or `null`.
        draft.setText("", for: "name")
        draft.setText(nil, for: "stat_rate")
        draft.setText(nil, for: "stat_energy_from")
        draft.solarForecasts = []
        #expect(draft.value == solar.emptyItem())
        #expect(draft.value["config_entry_solar_forecast"] == .some(.null))
        #expect(!draft.isValid())
    }

    @Test func aGridConnectionHasToMeasureSomething() {
        var draft = EnergyConfigDraft(group: grid, item: nil)
        #expect(!draft.isValid())
        draft.setText("sensor.export", for: "stat_energy_to")
        #expect(draft.isValid())
        draft.setText(nil, for: "stat_energy_to")
        #expect(draft.value["stat_energy_to"] == .some(.null))
        #expect(!draft.isValid())
        // Power alone is something to measure.
        EnergyPowerConfig.set(.standard, sensors: ["stat_rate": "sensor.grid_power"], in: &draft.value)
        #expect(draft.isValid())
    }

    @Test func powerIsMeasuredByOneSensorOrTwoAndSavedAsTheFrontendSavesIt() throws {
        #expect(EnergyPowerType.allCases.map(\.rawValue) == ["none", "standard", "inverted", "two_sensors"])
        #expect(EnergyPowerType.allCases.map(\.keys) == [
            [], ["stat_rate"], ["stat_rate_inverted"], ["stat_rate_from", "stat_rate_to"],
        ])
        // An item from before there was a `power_config` has a bare statistic, read as standard.
        let item = try #require(document.item(in: grid, key: "sensor.grid_import"))
        #expect(EnergyPowerConfig.type(of: item.value) == .standard)
        #expect(EnergyPowerConfig.sensors(of: item.value) == ["stat_rate": "sensor.grid_power"])
        #expect(EnergyPowerConfig.type(of: [:]) == .none)
        #expect(EnergyPowerConfig.type(of: ["power_config": ["stat_rate_inverted": "sensor.p"]]) == .inverted)
        #expect(EnergyPowerConfig.type(of: ["power_config": ["stat_rate_to": "sensor.p"]]) == .twoSensors)
        #expect(EnergyPowerConfig.type(of: ["power_config": [:], "stat_rate": "sensor.old"]) == .none)

        var draft = EnergyConfigDraft(group: grid, item: item)
        #expect(draft.isValid())
        // Two sensors are chosen: until both are picked the item cannot be saved.
        EnergyPowerConfig.set(.twoSensors, sensors: ["stat_rate": "sensor.grid_power"], in: &draft.value)
        #expect(draft.value["power_config"] == .some([:]))
        #expect(draft.value["stat_rate"] == nil)
        #expect(!draft.isValid(powerType: .twoSensors))
        EnergyPowerConfig.set(
            .twoSensors,
            sensors: ["stat_rate_from": "sensor.import_power", "stat_rate_to": "sensor.export_power", "x": "y"],
            in: &draft.value
        )
        #expect(draft.value["power_config"] == .some([
            "stat_rate_from": "sensor.import_power", "stat_rate_to": "sensor.export_power",
        ]))
        #expect(draft.isValid(powerType: .twoSensors))
        #expect(EnergyPowerConfig.type(of: draft.value) == .twoSensors)
        EnergyPowerConfig.set(.none, sensors: [:], in: &draft.value)
        #expect(draft.value["power_config"] == nil)
        #expect(draft.value["stat_rate"] == nil)
        #expect(EnergyPowerConfig.isValid(.none, sensors: [:]))
        #expect(!EnergyPowerConfig.isValid(.inverted, sensors: ["stat_rate": "sensor.p"]))
    }

    @Test func aBatteryIsMeasuredInTotalOrByDirection() {
        #expect(EnergyBatteryMode.allCases.map(\.rawValue) == ["total", "directions"])
        #expect(EnergyBatteryDirection.allCases.map(\.rawValue) == ["from_grid", "from_solar", "to_home", "to_grid"])
        #expect(EnergyBatteryDirection.allCases.map(\.energyKey) == [
            "stat_energy_from_grid", "stat_energy_from_solar", "stat_energy_to_home", "stat_energy_to_grid",
        ])
        #expect(EnergyBatteryDirection.allCases.map(\.powerKey) == [
            "stat_rate_from_grid", "stat_rate_from_solar", "stat_rate_to_home", "stat_rate_to_grid",
        ])
        #expect(EnergyBatteryDirection.allCases.map(\.isCharge) == [true, true, false, false])

        let group = EnergyConfigGroup(tab: .electricity, kind: .battery)
        var draft = EnergyConfigDraft(group: group, item: nil)
        #expect(EnergyBattery.mode(of: draft.value) == .total)
        draft.setText("sensor.in", for: "stat_energy_to")
        draft.setText("sensor.out", for: "stat_energy_from")
        EnergyPowerConfig.set(.standard, sensors: ["stat_rate": "sensor.battery_power"], in: &draft.value)
        #expect(draft.isValid())

        // By direction: the totals and their power sensor go, and both ways need a statistic.
        EnergyBattery.set(.directions, in: &draft.value)
        #expect(draft.value == ["type": "battery"])
        #expect(!draft.isValid(powerType: EnergyPowerType.none, batteryMode: .directions))
        EnergyBattery.setEnergy("sensor.from_grid", of: .fromGrid, in: &draft.value)
        #expect(EnergyBattery.mode(of: draft.value) == .directions)
        #expect(!draft.isValid(powerType: EnergyPowerType.none))
        EnergyBattery.setEnergy("sensor.to_home", of: .toHome, in: &draft.value)
        #expect(draft.isValid(powerType: EnergyPowerType.none))
        // A direction's power sensor needs that direction's energy.
        EnergyBattery.setPower("sensor.solar_charge_power", of: .fromSolar, in: &draft.value)
        #expect(EnergyBattery.power(of: .fromSolar, in: draft.value) == "sensor.solar_charge_power")
        #expect(!draft.isValid(powerType: EnergyPowerType.none))
        EnergyBattery.setEnergy("sensor.from_solar", of: .fromSolar, in: &draft.value)
        #expect(draft.isValid(powerType: EnergyPowerType.none))
        #expect(draft.value == [
            "type": "battery", "stat_energy_from_grid": "sensor.from_grid", "stat_energy_to_home": "sensor.to_home",
            "stat_energy_from_solar": "sensor.from_solar",
            "power_config": ["stat_rate_from_solar": "sensor.solar_charge_power"],
        ])
        EnergyBattery.setPower(nil, of: .fromSolar, in: &draft.value)
        #expect(draft.value["power_config"] == nil)

        // Back to totals: the directions go and the totals are asked for again.
        EnergyBattery.set(.total, in: &draft.value)
        #expect(draft.value == ["type": "battery", "stat_energy_from": "", "stat_energy_to": ""])
        #expect(!draft.isValid(batteryMode: .total))
    }

    @Test func aBatterysCapacityIsTypedOrReadFromASensor() {
        var item: [String: HADashboardValue] = ["type": "battery", "capacity": 10]
        #expect(!EnergyBattery.usesCapacitySensor(item))
        EnergyBattery.setCapacity(sensor: "sensor.capacity", manual: nil, usesSensor: true, in: &item)
        #expect(item == ["type": "battery", "entity_capacity": "sensor.capacity"])
        #expect(EnergyBattery.usesCapacitySensor(item))
        EnergyBattery.setCapacity(sensor: nil, manual: 13.5, usesSensor: false, in: &item)
        #expect(item == ["type": "battery", "capacity": 13.5])
        EnergyBattery.setCapacity(sensor: nil, manual: nil, usesSensor: false, in: &item)
        #expect(item == ["type": "battery"])
    }

    @Test func aBatteryMeasuredByDirectionIsToldFromOneMeasuredInTotal() {
        #expect(!EnergyPowerConfig.isMeasuredByDirection(["stat_energy_from": "a", "stat_energy_to": "b"]))
        #expect(EnergyPowerConfig.isMeasuredByDirection(["stat_energy_to_home": "a"]))
        #expect(!EnergyPowerConfig.isMeasuredByDirection(["stat_energy_to_home": ""]))
    }

    @Test func costsAreTrackedOneWayAtATime() throws {
        let item = try #require(document.item(in: grid, key: "sensor.grid_import"))
        var draft = EnergyConfigDraft(group: grid, item: item)
        #expect(draft.costChoice(.costs) == .number)
        #expect(draft.costChoice(.compensation) == .none)
        EnergyConfigCostKeys.costs.set(.statistic, value: "sensor.cost", in: &draft.value)
        #expect(draft.costChoice(.costs) == .statistic)
        #expect(draft.value["stat_cost"] == "sensor.cost")
        #expect(draft.value["number_energy_price"] == .some(.null))
        #expect(draft.value["entity_energy_price"] == .some(.null))
        EnergyConfigCostKeys.compensation.set(.entity, value: "sensor.rate", in: &draft.value)
        #expect(draft.costChoice(.compensation) == .entity)
        #expect(draft.value["entity_energy_price_export"] == "sensor.rate")
        EnergyConfigCostKeys.costs.set(.none, value: nil, in: &draft.value)
        #expect(draft.costChoice(.costs) == .none)
        #expect(draft.value["stat_cost"] == .some(.null))
        // Changing how costs are tracked leaves the power sensor alone.
        #expect(draft.value["stat_rate"] == "sensor.grid_power")
        #expect(EnergyConfigCostKeys.costs.choices == [.none, .statistic, .entity, .number])
        #expect(EnergyConfigCostKeys.fixedAmount.choices == [.number, .entity])
    }

    @Test func aChosenWayOfTrackingCostsNeedsItsValue() {
        var draft = EnergyConfigDraft(group: gas, item: nil)
        draft.setText("sensor.gas", for: "stat_energy_from")
        #expect(draft.isValid())
        #expect(!draft.isValid(costChoices: ["stat_cost": .number]))
        #expect(!draft.isValid(costChoices: ["stat_cost": .entity]))
        #expect(!draft.isValid(costChoices: ["stat_cost": .statistic]))
        EnergyConfigCostKeys.costs.set(.number, value: 1.25, in: &draft.value)
        #expect(draft.isValid(costChoices: ["stat_cost": .number]))
    }

    @Test func aFixedCostNeedsANameAndAnAmount() {
        let group = EnergyConfigGroup(tab: .electricity, kind: .fixedCost)
        var draft = EnergyConfigDraft(group: group, item: nil, newId: "abc")
        #expect(draft.costChoice(.fixedAmount) == .number)
        #expect(!draft.isValid())
        draft.setText("Standing charge", for: "name")
        #expect(!draft.isValid())
        EnergyConfigCostKeys.fixedAmount.set(.number, value: 0.45, in: &draft.value)
        #expect(draft.isValid())
        draft.setText("month", for: "period")
        #expect(draft.value == .some([
            "id": "abc", "type": "grid", "name": "Standing charge", "number_amount": 0.45, "entity_amount": .null,
            "period": "month",
        ]))
        EnergyConfigCostKeys.fixedAmount.set(.entity, value: "sensor.fee", in: &draft.value)
        #expect(draft.costChoice(.fixedAmount) == .entity)
        #expect(draft.value["number_amount"] == .some(.null))
    }

    @Test func aStatisticAnotherItemOfTheCardUsesIsNotOfferedAgain() throws {
        let items = document.items(in: solar)
        let garage = try #require(document.item(in: solar, key: "sensor.garage_solar"))
        #expect(EnergyConfigDraft(group: solar, item: garage).excludedStatistics(
            for: "stat_energy_from",
            among: items
        ) == ["sensor.solar"])
        let new = EnergyConfigDraft(group: solar, item: nil)
        #expect(new.excludedStatistics(for: "stat_energy_from", among: items) == [
            "sensor.solar", "sensor.garage_solar",
        ])
    }

    // MARK: - Statistics

    @Test func aFieldOffersTheStatisticsOfItsUnitAndDeviceClasses() {
        let choices = EnergyStatisticChoice.choices([
            [
                "statistic_id": "sensor.grid", "display_unit_of_measurement": "kWh", "name": .null,
                "statistics_unit_of_measurement": "kWh", "unit_class": "energy",
            ],
            [
                "statistic_id": "kitchen_sink:gas", "name": "Gas 1", "statistics_unit_of_measurement": "m³",
                "unit_class": "volume",
            ],
            ["statistic_id": "sensor.gas_energy", "unit_class": "energy"],
            ["statistic_id": "sensor.power", "unit_class": "power"],
            ["statistic_id": "sensor.unitless"],
            ["name": "No id"],
        ])
        #expect(choices.map(\.id) == [
            "sensor.grid", "kitchen_sink:gas", "sensor.gas_energy", "sensor.power", "sensor.unitless",
        ])
        #expect(choices[0] == EnergyStatisticChoice(id: "sensor.grid", unit: "kWh", unitClass: "energy"))
        #expect(
            choices[1] == EnergyStatisticChoice(id: "kitchen_sink:gas", name: "Gas 1", unit: "m³", unitClass: "volume")
        )
        let deviceClasses: [String: String?] = [
            "sensor.grid": "energy", "sensor.gas_energy": "gas", "sensor.power": nil,
        ]
        let offered = { (unitClasses: [String], classes: [String], excluded: [String]) in
            EnergyStatisticChoice.offered(
                choices,
                unitClasses: unitClasses,
                deviceClasses: classes,
                excluding: excluded,
                deviceClassOf: { deviceClasses[$0] }
            ).map(\.id)
        }
        #expect(offered(["energy"], [], []) == ["sensor.grid", "sensor.gas_energy"])
        #expect(offered(["energy"], [], ["sensor.grid"]) == ["sensor.gas_energy"])
        #expect(offered(["power"], [], []) == ["sensor.power"])
        // Without a state there is no device class to refuse a statistic by.
        #expect(offered(["volume", "energy"], ["gas"], []) == ["kitchen_sink:gas", "sensor.gas_energy"])
        #expect(offered([], [], []) == choices.map(\.id))
        #expect(offered(["power"], ["power"], []) == [])
    }

    // MARK: - Validation

    @Test func whatIsWrongIsToldItemByItem() throws {
        let validation = EnergyConfigValidation(value: [
            "energy_sources": [
                [],
                [[
                    "type": "entity_unexpected_unit_energy",
                    "affected_entities": [["sensor.solar", "W"], ["sensor.other", .null], ["sensor.zero", 0], [7]],
                    "translation_placeholders": ["energy_units": "Wh, kWh"],
                ]],
                [],
                [["type": "entity_unavailable", "affected_entities": [["sensor.garage_solar", 12.5]]], ["x": 1]],
            ],
            "device_consumption": [[], []],
        ])
        #expect(!validation.isEmpty)
        let first = try #require(document.item(in: solar, key: "sensor.solar"))
        #expect(validation.issues(of: first) == [EnergyConfigIssue(
            type: "entity_unexpected_unit_energy",
            affectedEntities: [
                .init(entityId: "sensor.solar", detail: "W"), .init(entityId: "sensor.other"),
                .init(entityId: "sensor.zero"),
            ],
            placeholders: ["energy_units": "Wh, kWh"]
        )])
        #expect(validation.issues(of: first).first?.affectedEntities.map(\.text) == [
            "sensor.solar (W)", "sensor.other", "sensor.zero",
        ])
        let garage = try #require(document.item(in: solar, key: "sensor.garage_solar"))
        #expect(validation.issues(of: garage).map(\.type) == ["entity_unavailable"])
        #expect(validation.issues(of: garage).first?.affectedEntities.first?.text == "sensor.garage_solar (12.5)")
        let connection = try #require(document.item(in: grid, key: "sensor.grid_import"))
        #expect(validation.issues(of: connection).isEmpty)
        // A list the server said nothing of has nothing wrong.
        let shower = try #require(document.items(in: EnergyConfigGroup(tab: .water, kind: .device)).first)
        #expect(validation.issues(of: shower).isEmpty)
        #expect(EnergyConfigValidation(value: nil).isEmpty)
        #expect(EnergyConfigValidation(value: ["energy_sources": [[], []]]).isEmpty)
    }
}
