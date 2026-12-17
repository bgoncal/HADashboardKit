import HADashboardKit
import Testing

/// Every badge a view can hold is read into its own model.
struct BadgeTests {
    private func badges(_ yaml: String) throws -> [HADashboardBadge] {
        HADashboardParser.view(from: try HADashboardValue(yaml: "badges:\n\(yaml)")).badges
    }

    @Test func theOlderAndTheEnergyBadgesAreRead() throws {
        let read = try badges("""
          - type: state-label
            entity: sensor.temperature
            name: Inside
            show_name: true
            tap_action:
              action: more-info
          - type: entity-filter
            entities: [light.a, light.b]
            state_filter: ["on"]
          - type: power-total
            title: Power
            collection_key: energy_dashboard
          - type: water-total
          - type: gas-total
          - type: error
            error: Unknown badge
          - type: entity
            entity: light.a
            disabled: true
        """)
        #expect(read.map { caseName($0.content) } == [
            "stateLabel", "entityFilter", "energyTotal", "energyTotal", "energyTotal", "error", "entity",
        ])
        guard case let .stateLabel(label) = read[0].content, case let .entityFilter(filter) = read[1].content,
              case let .energyTotal(power) = read[2].content, case let .energyTotal(water) = read[3].content,
              case let .energyTotal(gas) = read[4].content else {
            Issue.record("a badge was not read into its case")
            return
        }
        #expect(label.entity == "sensor.temperature")
        #expect(label.name == "Inside")
        #expect(label.showsName == true)
        #expect(label.tapAction == .moreInfo(entityId: nil))
        #expect(filter.entities.map(\.entity) == ["light.a", "light.b"])
        #expect(filter.stateFilter?.map(\.values) == [["on"]])
        #expect(power.kind == .power)
        #expect(power.title == "Power")
        #expect(power.collectionKey == "energy_dashboard")
        #expect(water.kind == .water)
        #expect(gas.kind == .gas)
        #expect(read[5].content == .error("Unknown badge"))
        #expect(read[6].isDisabled)
        #expect(!read[0].isDisabled)
    }

    @Test func aHeadingBadgeTheFrontendCouldNotMakeSaysWhy() {
        let badge = HADashboardHeadingBadge(value: ["type": "error", "error": "Unknown type"])
        #expect(badge.content == .error("Unknown type"))
    }
}
