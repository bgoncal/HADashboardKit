import HADashboardKit
@testable import HADashboardRuntimeKit
import HADashboardStrategiesKit
import Testing

/// The sections that write their own cards.
@Suite("Automatic sections")
@MainActor
struct DashboardSectionGeneratorTests {
    private let context: DashboardContext

    init() {
        context = ServerFixtures.context()
        DashboardGenerator().regenerate(context: context, data: ServerFixtures.data, fallbackLanguage: "en")
    }

    private func cards(_ strategy: HADashboardValue) -> [HADashboardValue] {
        DashboardSectionGenerator(context: context).written(["strategy": strategy])?["cards"]?.arrayValue ?? []
    }

    /// `heading:Garden`, `subtitle:Sensors`, `light.desk` or `markdown`, card by card.
    private func outline(_ strategy: HADashboardValue) -> [String] {
        cards(strategy).map { card in
            switch card["type"]?.stringValue {
            case "tile":
                card["entity"]?.stringValue ?? ""
            case "heading":
                "\(card["heading_style"]?.stringValue ?? "heading"):\(card["heading"]?.stringValue ?? "")"
            case let type:
                type ?? ""
            }
        }
    }

    // MARK: A device

    @Test func aDeviceIsHeadedByItsNameAndBattery() {
        let cards = cards(["type": "device", "device_id": "mower"])
        #expect(cards == [
            [
                "type": "heading",
                "heading": "Mower",
                "tap_action": ["action": "navigate", "navigation_path": "/config/devices/device/mower"],
                "badges": [["type": "entity", "entity": "sensor.mower_battery", "tap_action": ["action": "more-info"]]],
            ],
            ["type": "tile", "entity": "lawn_mower.mower", "name": ["type": "entity"]],
        ])
    }

    @Test func withoutAHeadingTheBatteryIsAmongTheTiles() {
        #expect(outline(["type": "device", "device_id": "mower", "heading": "none"])
            == ["lawn_mower.mower", "sensor.mower_battery"])
    }

    @Test func aDeviceCanBeHeadedByItsArea() {
        #expect(outline(["type": "device", "device_id": "hue-1", "heading": "area"])
            == ["heading:Living room · Ceiling", "light.ceiling"])
    }

    @Test func aDevicesCategoriesAreNamedWhenThereAreSeveral() {
        let grouped: HADashboardValue = [
            "type": "device", "device_id": "coffee", "group_by_category": true,
            "categories": ["diagnostic", "control"],
        ]
        #expect(outline(grouped) == [
            "heading:Coffee machine", "subtitle:Controls", "switch.coffee_machine",
            "subtitle:Diagnostic", "sensor.coffee_machine_power",
        ])
        #expect(outline(["type": "device", "device_id": "coffee", "group_by_category": true])
            == ["heading:Coffee machine", "switch.coffee_machine"])
    }

    @Test func aDeviceCanBeAListAndLeaveEntitiesOut() {
        let list = cards([
            "type": "device", "device_id": "coffee", "display": "list", "heading": "none",
            "categories": ["control", "diagnostic"], "group_by_category": true,
        ])
        #expect(list == [["type": "entities", "entities": [
            ["type": "section", "label": "Controls"],
            ["entity": "switch.coffee_machine", "name": ["type": "entity"]],
            ["type": "section", "label": "Diagnostic"],
            ["entity": "sensor.coffee_machine_power", "name": ["type": "entity"]],
        ]]])
        #expect(outline([
            "type": "device", "device_id": "coffee", "exclude_entities": ["switch.coffee_machine"],
        ]) == ["heading:Coffee machine"])
    }

    @Test func aDeviceThatIsNotThereSaysSo() {
        #expect(cards(["type": "device"]).first?["type"] == "markdown")
        #expect(outline(["type": "device", "device_id": "gone"]) == ["markdown"])
    }

    // MARK: Kinds of entities

    @Test func entitiesOfAKindAreFoundUnderATarget() {
        #expect(outline([
            "type": "entities", "title": "Lights", "entity_types": ["light"], "target": ["floor_id": "ground"],
        ]) == ["heading:Lights", "light.ceiling", "light.floor_lamp", "light.kitchen"])
        #expect(outline([
            "type": "entities", "entity_types": ["light"],
            "target": ["floor_id": ["ground"], "exclude": ["area_id": "kitchen"]],
        ]) == ["light.ceiling", "light.floor_lamp"])
    }

    @Test func onlyWhatIsAskedForShowsWhatIsThereToLookAfterADevice() {
        let target: HADashboardValue = ["area_id": "kitchen"]
        let types: HADashboardValue = ["sensor/power"]
        #expect(outline(["type": "entities", "entity_types": types, "target": target]) == ["markdown"])
        #expect(outline([
            "type": "entities", "entity_types": types, "target": target, "include_config_and_diagnostic": true,
        ]) == ["sensor.coffee_machine_power"])
        #expect(outline([
            "type": "entities", "entity_types": types, "target": ["entity_id": "sensor.coffee_machine_power"],
        ]) == ["sensor.coffee_machine_power"])
    }

    @Test func entitiesArePartedByAreaFloorOrKind() {
        let target: HADashboardValue = ["area_id": ["bedroom", "kitchen", "garden"]]
        let config: HADashboardValue = ["type": "entities", "entity_types": ["light", "cover"], "target": target]
        #expect(outline(config.merging(["group_by": "area"])) == [
            "subtitle:Kitchen", "light.kitchen", "subtitle:Bedroom", "cover.bedroom_blinds", "light.bedside",
            "subtitle:Garden", "light.garden",
        ])
        #expect(outline(config.merging(["group_by": "floor"])) == [
            "subtitle:Ground floor", "light.kitchen", "subtitle:First floor", "cover.bedroom_blinds", "light.bedside",
            "subtitle:Other", "light.garden",
        ])
        #expect(outline(config.merging(["group_by": "type"])) == [
            "subtitle:Light", "light.bedside", "light.garden", "light.kitchen",
            "subtitle:Cover", "cover.bedroom_blinds",
        ])
    }

    @Test func entitiesNeedAKindAndATarget() {
        #expect(outline(["type": "entities", "entity_types": ["light"]]) == ["markdown"])
        #expect(outline(["type": "entities", "target": ["area_id": "kitchen"]]) == ["markdown"])
    }

    // MARK: The entities used most

    @Test func pinnedEntitiesAreShownWithoutAPrediction() {
        let section = DashboardSectionGenerator(context: context).written([
            "column_span": 2,
            "strategy": ["type": "common-controls", "title": "Used most", "include_entities": ["light.desk"]],
        ])
        #expect(section?["strategy"] == nil)
        #expect(section?["column_span"] == 2)
        #expect(section?["cards"]?.arrayValue?.map { $0["type"]?.stringValue } == ["heading", "tile"])
        let empty = DashboardSectionGenerator(context: context).written([
            "strategy": ["type": "common-controls", "hide_empty": true],
        ])
        #expect(empty?["disabled"] == true)
    }

    // MARK: In a dashboard

    @Test func aDashboardIsDrawnWithItsAutomaticSections() throws {
        let dashboard = try #require(DashboardGenerator().userDashboard(from: ["views": [[
            "type": "sections",
            "sections": [
                ["cards": [["type": "tile", "entity": "light.desk"]]],
                ["strategy": ["type": "device", "device_id": "mower"]],
                ["strategy": ["type": "custom:mine"]],
            ],
        ]]], context: context))
        #expect(dashboard.views.first?.sections.map(\.cards.count) == [1, 2, 0])
    }

    @Test func aNewSectionStartsWithSomethingToShow() {
        let generator = DashboardSectionGenerator(context: context)
        #expect(generator.stub(.entities) == [
            "type": "entities", "entity_types": ["light"], "target": ["area_id": "living_room"],
        ])
        #expect(generator.stub(.device)["device_id"]?.stringValue?.isEmpty == false)
        #expect(generator.stub(.commonControls) == ["type": "common-controls"])
        for type in DashboardSectionStrategyType.builtIn {
            #expect(!cards(generator.stub(type)).isEmpty)
        }
    }

    @Test func kindsOfEntitiesAreNamed() {
        let names = DashboardEntityTypeNames(context: context).names([
            "light", "sensor/battery", "binary_sensor/battery", "sensor/none", "future",
        ].map(DashboardEntityType.init(key:)))
        #expect(names[DashboardEntityType(key: "light")] == "Light")
        #expect(names[DashboardEntityType(key: "sensor/battery")] == "Sensor · Battery")
        #expect(names[DashboardEntityType(key: "binary_sensor/battery")] == "Binary Sensor · Battery")
        #expect(names[DashboardEntityType(key: "sensor/none")]?.hasPrefix("Sensor · ") == true)
        #expect(DashboardEntityType(key: "sensor/battery").key == "sensor/battery")
    }
}
