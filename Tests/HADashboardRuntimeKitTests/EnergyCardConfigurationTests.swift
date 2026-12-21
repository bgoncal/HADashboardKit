import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An energy card placed on any dashboard is drawn as the energy dashboard draws the same card.
struct EnergyCardConfigurationTests {
    private func card(_ yaml: String) throws -> HADashboardEnergyCard {
        let card = try HADashboardParser.card(yaml: yaml)
        guard case let .energy(energy) = card.content else {
            throw CancellationError()
        }
        return energy
    }

    @Test func aCardKeepsWhatItsConfigurationSays() throws {
        #expect(try EnergyCard(configuration: card("type: energy-distribution")) == .distribution)
        #expect(try EnergyCard(configuration: card("type: energy-usage-graph")) == .usageGraph(combine: nil))
        #expect(
            try EnergyCard(configuration: card("type: energy-solar-graph\ncombine_sources: true"))
                == .solarGraph(combine: true)
        )
        #expect(
            try EnergyCard(configuration: card("type: energy-self-sufficiency-gauge")) == .gauge(.selfSufficiency)
        )
        #expect(try EnergyCard(configuration: card("""
        type: energy-sources-table
        types: [grid, solar]
        show_only_totals: true
        """)) == .sourcesTable(types: [.grid, .solar], onlyTotals: true, combine: nil))
        #expect(
            try EnergyCard(configuration: card("type: energy-sankey\ngroup_by_floor: false\ngroup_by_area: false"))
                == .energySankey(groupByFloorAndArea: false)
        )
    }

    @Test func theDateSelectionIsNotACardOfTheData() throws {
        #expect(try EnergyCard(configuration: card("type: energy-date-selection")) == nil)
    }
}
