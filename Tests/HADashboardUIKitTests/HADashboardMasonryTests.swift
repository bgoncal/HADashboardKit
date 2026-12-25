#if os(iOS)
@testable import HADashboardUIKit
import Testing

/// Where a masonry view puts its cards, as the frontend's `hui-masonry-view` does.
struct HADashboardMasonryTests {
    @Test(arguments: [
        (299.0, 1), (402.0, 1), (599.0, 1), (600.0, 2), (834.0, 2), (900.0, 3), (1199.0, 3), (1200.0, 4), (1600.0, 4),
    ])
    func aWiderViewHasMoreColumns(width: Double, columns: Int) {
        #expect(HADashboardMasonry.columnCount(width: width, cardCount: 10) == columns)
    }

    @Test func thereAreNoMoreColumnsThanCards() {
        #expect(HADashboardMasonry.columnCount(width: 1600, cardCount: 2) == 2)
        #expect(HADashboardMasonry.columnCount(width: 1600, cardCount: 0) == 1)
    }

    @Test func aColumnFillsUpBeforeTheNextOneStarts() {
        #expect(HADashboardMasonry.columns(sizes: [2, 2, 2, 2], count: 2) == [[0, 1, 2], [3]])
    }

    @Test func fullColumnsTakeTurnsByHeight() {
        #expect(HADashboardMasonry.columns(sizes: [7, 5, 3, 1, 4], count: 2) == [[0, 3, 4], [1, 2]])
    }

    @Test func aColumnNothingFellInIsLeftOut() {
        #expect(HADashboardMasonry.columns(sizes: [1, 1], count: 2) == [[0, 1]])
        #expect(HADashboardMasonry.columns(sizes: [], count: 1).isEmpty)
    }

    @MainActor
    @Test func aCardCountsAsTallAsInTheFrontend() {
        func size(_ yaml: String, hasKeypad: Bool = false) -> Double {
            DashboardPreviewFixtures.card(yaml: yaml).masonrySize { _ in hasKeypad }
        }
        #expect(size("type: tile\nentity: light.ceiling") == 1)
        #expect(size("type: tile\nentity: light.ceiling\nvertical: true") == 2)
        #expect(size("type: thermostat\nentity: climate.living") == 7)
        #expect(size("type: alarm-panel\nentity: alarm_control_panel.home") == 4)
        #expect(size("type: alarm-panel\nentity: alarm_control_panel.home", hasKeypad: true) == 10)
        #expect(size("type: entities\ntitle: Room\nentities: [light.ceiling, switch.fan]") == 4)
        #expect(size("type: entities\nentities: [light.ceiling, switch.fan]") == 2)
        #expect(size("type: glance\ntitle: Room\nentities: [light.ceiling, switch.fan]") == 5)
        #expect(size("type: markdown\ncontent: Hello") == 1)
        #expect(size("type: map\nentities: [zone.home]") == 7)
        #expect(size("type: map\nentities: [zone.home]\naspect_ratio: 100%") == 5)
    }
}
#endif
