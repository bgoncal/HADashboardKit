import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

@Suite("A card's layout")
struct DashboardCardLayoutDraftTests {
    private let tile = HADashboardGridOptions(columns: .count(6), rows: .count(1), minColumns: 6, minRows: 1)

    @Test func whatTheTypeAsksForIsRecommended() {
        let draft = DashboardCardLayoutDraft(config: ["type": "tile"], defaults: tile)
        #expect(!draft.isCustom)
        #expect(!draft.isUnsupported)
        #expect(draft.columns == .count(6))
        #expect(draft.rows == .count(1))
        #expect(draft.columnLimits == 6...12)
        #expect(draft.rowLimits == 1...12)
    }

    @Test func aSizeKeepsTheOtherOptions() {
        var draft = DashboardCardLayoutDraft(
            config: ["type": "tile", "grid_options": ["min_columns": 3, "future": true]],
            defaults: tile
        )
        draft.setColumns(9)
        draft.setRows(2)
        #expect(draft.isCustom)
        #expect(draft.config["grid_options"] == ["min_columns": 3, "future": true, "columns": 9, "rows": 2])
        draft.useRecommended()
        #expect(draft.config["grid_options"] == ["min_columns": 3, "future": true])
    }

    @Test func nothingLeftRemovesTheKey() {
        var draft = DashboardCardLayoutDraft(
            config: ["type": "tile", "grid_options": ["columns": 12]],
            defaults: tile
        )
        draft.useRecommended()
        #expect(draft.config == ["type": "tile"])
    }

    @Test func theOlderSpellingIsReadAndReplaced() {
        var draft = DashboardCardLayoutDraft(
            config: ["type": "tile", "layout_options": ["grid_columns": 4, "grid_rows": "auto"]],
            defaults: tile
        )
        #expect(draft.columns == .count(12))
        #expect(draft.rows == .auto)
        draft.setRows(3)
        #expect(draft.config == ["type": "tile", "grid_options": ["columns": 12, "rows": 3]])
    }

    @Test func fullWidthAndFittingTheContentGoBackToAnumber() {
        let defaults = HADashboardGridOptions(columns: .full, rows: .auto, minColumns: 3)
        var draft = DashboardCardLayoutDraft(config: ["type": "heading"], defaults: defaults, sectionSpan: 2)
        #expect(draft.totalColumns == 24)
        #expect(draft.columnCount == 24)
        draft.setFullWidth(false)
        #expect(draft.columns == .count(24))
        draft.setFitsContent(false, contentRows: 40)
        #expect(draft.rows == .count(12))
        draft.setFullWidth(true)
        draft.setFitsContent(true)
        #expect(draft.config["grid_options"] == ["columns": "full", "rows": "auto"])
    }

    @Test func columnsAreRoundedUpToAStep() {
        var draft = DashboardCardLayoutDraft(
            config: ["type": "tile", "grid_options": ["columns": 7]],
            defaults: tile
        )
        #expect(draft.needsPreciseColumns)
        draft.roundColumns()
        #expect(draft.columns == .count(9))
        #expect(!draft.needsPreciseColumns)
    }

    @Test func limitsThatContradictEachOtherAreNoCrash() {
        let draft = DashboardCardLayoutDraft(
            config: ["grid_options": ["min_columns": 20, "max_columns": 4, "min_rows": 9, "max_rows": 0]],
            defaults: HADashboardGridOptions()
        )
        #expect(draft.columnLimits == 4...4)
        #expect(draft.rowLimits == 1...1)
        #expect(draft.isUnsupported)
    }
}
