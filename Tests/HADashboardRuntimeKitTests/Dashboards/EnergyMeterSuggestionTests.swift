import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The meters suggested for the energy dashboard (`energy_suggestions.ts`), what a server's
/// version offers, and the cards hidden from the energy dashboard.
struct EnergyMeterSuggestionTests {
    private let document = EnergyConfigDocument(value: [
        "energy_sources": [
            ["type": "grid", "stat_energy_from": "sensor.grid"],
            ["type": "gas", "stat_energy_from": "sensor.gas_total"],
        ],
        "device_consumption": [["stat_consumption": "sensor.daily_fridge"]],
    ])

    private func statistic(_ id: String, _ unitClass: String, hasSum: Bool = true) -> HADashboardValue {
        ["statistic_id": .string(id), "unit_class": .string(unitClass), "has_sum": .bool(hasSum)]
    }

    private func suggestions(
        _ document: EnergyConfigDocument,
        _ statistics: [HADashboardValue],
        dismissed: [String] = [],
        attributes: [String: [String: String]]
    ) -> [EnergyMeterSuggestion] {
        EnergyMeterSuggestion.suggestions(
            for: document,
            statistics: EnergyStatisticChoice.choices(.array(statistics)),
            dismissed: dismissed
        ) { attributes[$0]?[$1] }
    }

    @Test func aMetersClassDecidesWhereItIsSuggested() {
        let found = suggestions(
            document,
            [
                statistic("sensor.oven", "energy"), statistic("sensor.tap", "volume"),
                statistic("sensor.boiler", "volume"), statistic("sensor.grid", "energy"),
                statistic("sensor.power", "energy", hasSum: false), statistic("sensor.gas_total", "volume"),
                statistic("sensor.rain", "volume"),
            ],
            attributes: [
                "sensor.oven": ["device_class": "energy"], "sensor.tap": ["device_class": "water"],
                "sensor.boiler": ["device_class": "gas"], "sensor.grid": ["device_class": "energy"],
                "sensor.power": ["device_class": "energy"], "sensor.gas_total": ["device_class": "gas"],
                "sensor.rain": ["device_class": "precipitation"],
            ]
        )
        #expect(Set(found.map(\.id)) == ["sensor.oven", "sensor.tap", "sensor.boiler"])
        #expect(found.first { $0.id == "sensor.oven" }?.slots == [
            .gridImport, .gridExport, .solar, .batteryCharge, .batteryDischarge, .home, .device,
        ])
        #expect(found.first { $0.id == "sensor.tap" }?.slots == [.water, .waterDevice])
        #expect(found.first { $0.id == "sensor.boiler" }?.slots == [.gas, .gasDevice])
    }

    @Test func aMeterMadeOfAConfiguredOneOrTheOtherWayAroundIsLeftOut() {
        let found = suggestions(
            document,
            [statistic("sensor.grid_daily", "energy"), statistic("sensor.fridge", "energy")],
            attributes: [
                "sensor.grid_daily": ["device_class": "energy", "source": "sensor.grid"],
                "sensor.fridge": ["device_class": "energy"],
                "sensor.daily_fridge": ["device_class": "energy", "source": "sensor.fridge"],
            ]
        )
        #expect(found.isEmpty)
    }

    @Test func gasMeasuredAsEnergyAndDismissedMetersAreNotSuggested() {
        let statistics = [
            statistic("sensor.gas_total", "energy"), statistic("sensor.boiler", "volume"),
            statistic("sensor.oven", "energy"),
        ]
        let found = suggestions(document, statistics, dismissed: ["sensor.oven"], attributes: [
            "sensor.boiler": ["device_class": "gas"], "sensor.oven": ["device_class": "energy"],
        ])
        #expect(found.isEmpty)
    }

    @Test func aDashboardHasOneWholeHomeMeterAtMost() {
        #expect(EnergySuggestionSlot.electricity(hasHome: false).contains(.home))
        #expect(!EnergySuggestionSlot.electricity(hasHome: true).contains(.home))
    }

    @Test func everySlotFillsAFieldOfItsEditor() {
        #expect(EnergySuggestionSlot.allCases.map(\.rawValue) == [
            "grid_import", "grid_export", "solar", "battery_charge", "battery_discharge", "home", "device",
            "gas", "device_gas", "water", "device_water",
        ])
        for slot in EnergySuggestionSlot.allCases {
            let draft = EnergyConfigDraft(adding: "sensor.new", as: slot)
            #expect(draft.group == slot.group)
            #expect(draft.value[slot.field] == "sensor.new", "\(slot)")
            #expect(slot.group.fields.map(\.key).contains(slot.field), "\(slot)")
        }
    }

    @Test func dismissedMetersAreKeptOnceAndOnlyWhileTheyExist() {
        let statistics = EnergyStatisticChoice.choices(.array(["sensor.a", "sensor.b", "sensor.c"].map {
            statistic($0, "energy")
        }))
        let dismissed = EnergyMeterSuggestion.dismissing(
            ["sensor.a", "sensor.c"],
            from: ["sensor.a", "sensor.gone", "sensor.b"],
            statistics: statistics
        )
        #expect(dismissed == ["sensor.b", "sensor.a", "sensor.c"])
        #expect(EnergyMeterSuggestion.dismissed(from: EnergyMeterSuggestion.userData(dismissed: dismissed)) == dismissed)
        #expect(EnergyMeterSuggestion.dismissed(from: nil).isEmpty)
    }

    // MARK: - What a server has

    @Test func heatAndFixedCostsCameWith20271() {
        #expect(!EnergyConfigFeatures(serverVersion: nil).heatAndFixedCosts)
        #expect(!EnergyConfigFeatures(serverVersion: "2026.12.3").heatAndFixedCosts)
        #expect(EnergyConfigFeatures(serverVersion: "2027.1.0b1").heatAndFixedCosts)
        #expect(EnergyConfigFeatures(serverVersion: "2027.2.0").heatAndFixedCosts)
        let older = EnergyConfigFeatures(heatAndFixedCosts: false)
        #expect(older.tabs == [.electricity, .gas, .water])
        #expect(!document.groups(on: .electricity, features: older).map(\.kind).contains(.fixedCost))
        #expect(document.groups(on: .electricity, features: EnergyConfigFeatures(heatAndFixedCosts: true))
            .map(\.kind).contains(.fixedCost))
    }

    // MARK: - Hidden cards

    @Test func aHiddenCardIsKeptForEveryoneAndAnUnknownOneStays() {
        var hidden = EnergyHiddenCards(systemData: ["hidden_cards": ["later.card", "gas.gas-sankey"]])
        #expect(hidden.hides(.gasSankey))
        let before = hidden
        hidden.set(.gasGraph, isHidden: true)
        #expect(!hidden.isSame(as: before))
        hidden.set(.gasSankey, isHidden: false)
        #expect(hidden.systemData == ["hidden_cards": ["later.card", "gas.energy-gas-graph"]])
        hidden.set(.gasGraph, isHidden: false)
        hidden.set(.gasSankey, isHidden: true)
        #expect(hidden.isSame(as: before))
        #expect(EnergyHiddenCards(systemData: nil).systemData == .object([:]))
    }

    @Test func onlyViewsWithACardToShowCanBeCustomized() {
        let groups = EnergyHiddenCards.groups(for: EnergyDashboardPreferences(value: document.value))
        #expect(groups.map(\.view) == [.overview, .electricity, .gas])
        #expect(groups.allSatisfy { group in group.cards.allSatisfy { $0.view == group.view } })
        #expect(EnergyHiddenCards.groups(for: EnergyDashboardPreferences(value: [:])).isEmpty)
    }
}
