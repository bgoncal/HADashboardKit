@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The switch in an entities card's header, as the frontend's `hui-entities-toggle` works it.
struct EntitiesHeaderToggleTests {
    private static func card(_ members: [String: HADashboardValue]) -> HADashboardEntitiesCard {
        HADashboardEntitiesCard(value: .object(members))
    }

    @Test func aTitledCardHasItFromTwoSwitchableEntitiesOn() {
        #expect(EntitiesHeaderToggle.isShown(on: Self.card([
            "title": "Lights", "entities": ["light.desk", "switch.fan", "sensor.power"],
        ])))
        #expect(!EntitiesHeaderToggle.isShown(on: Self.card([
            "title": "Lights", "entities": ["light.desk", "sensor.power"],
        ])))
        #expect(!EntitiesHeaderToggle.isShown(on: Self.card(["entities": ["light.desk", "switch.fan"]])))
    }

    @Test func theConfigurationHasTheLastWord() {
        #expect(!EntitiesHeaderToggle.isShown(on: Self.card([
            "title": "Lights", "show_header_toggle": false, "entities": ["light.desk", "switch.fan"],
        ])))
        #expect(EntitiesHeaderToggle.isShown(on: Self.card([
            "show_header_toggle": true, "entities": ["light.desk"],
        ])))
    }

    @Test func itWorksOnlyWhatCanBeSwitched() {
        let card = Self.card(["entities": ["light.desk", "sensor.power", "cover.garage", "valve.garden"]])
        #expect(EntitiesHeaderToggle.entityIds(of: card) == ["light.desk", "valve.garden"])
    }

    @Test func itIsOnAsSoonAsOneOfThemIs() throws {
        let on = try #require(Fixtures.entity("light.desk", "on", [:]))
        let off = try #require(Fixtures.entity("light.hall", "off", [:]))
        #expect(EntitiesHeaderToggle.isOn([off, on]))
        #expect(!EntitiesHeaderToggle.isOn([off]))
        #expect(!EntitiesHeaderToggle.isOn([]))
    }

    @Test func turningOnLeavesAloneWhatIsOnAlready() throws {
        let entities = try [
            #require(Fixtures.entity("light.desk", "on", [:])),
            #require(Fixtures.entity("light.hall", "off", [:])),
            #require(Fixtures.entity("switch.fan", "off", [:])),
            #require(Fixtures.entity("valve.garden", "closed", [:])),
        ]
        #expect(EntitiesHeaderToggle.calls(turningOn: true, entities) == [
            HADashboardServiceCall(
                domain: "homeassistant", service: "turn_on", target: ["entity_id": ["light.hall", "switch.fan"]]
            ),
            HADashboardServiceCall(domain: "valve", service: "open_valve", target: ["entity_id": ["valve.garden"]]),
        ])
    }

    @Test func turningOffTakesWhatIsNotOff() throws {
        let entities = try [
            #require(Fixtures.entity("light.desk", "on", [:])),
            #require(Fixtures.entity("light.hall", "off", [:])),
            #require(Fixtures.entity("valve.garden", "open", [:])),
        ]
        #expect(EntitiesHeaderToggle.calls(turningOn: false, entities) == [
            HADashboardServiceCall(domain: "homeassistant", service: "turn_off", target: ["entity_id": ["light.desk"]]),
            HADashboardServiceCall(domain: "valve", service: "close_valve", target: ["entity_id": ["valve.garden"]]),
        ])
    }
}
