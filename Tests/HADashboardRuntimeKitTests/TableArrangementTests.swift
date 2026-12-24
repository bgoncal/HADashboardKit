import Foundation
import HADashboardRuntimeKit
import Testing

struct TableArrangementTests {
    private enum Column: Sendable {
        case name
        case signal
        case source
    }

    private struct Row: Identifiable, Equatable {
        let id: String
        var signal: Double?
        var source: String?
    }

    private let rows = [
        Row(id: "lamp 10", signal: -70, source: "Hall"),
        Row(id: "Lamp 2", signal: -100, source: "attic"),
        Row(id: "clock", signal: nil, source: nil),
        Row(id: "TV", signal: -55, source: "Hall"),
    ]

    private func value(of row: Row, in column: Column) -> TableValue? {
        switch column {
        case .name: .text(row.id)
        case .signal: row.signal.map { .number($0) }
        case .source: row.source.map { .text($0) }
        }
    }

    private func names(_ arrangement: TableArrangement<Column>) -> [[String]] {
        arrangement.groups(of: rows, value: value).map { $0.rows.map(\.id) }
    }

    @Test func wordsAreSortedAsPeopleReadThem() {
        #expect(names(TableArrangement(sort: .name)) == [["clock", "Lamp 2", "lamp 10", "TV"]])
    }

    @Test func choosingTheSameColumnTurnsItRoundAndWhatIsMissingStaysLast() {
        var arrangement = TableArrangement(sort: Column.name)
        arrangement.choose(.signal)
        #expect(arrangement.isAscending)
        #expect(names(arrangement) == [["Lamp 2", "lamp 10", "TV", "clock"]])

        arrangement.choose(.signal)
        #expect(!arrangement.isAscending)
        #expect(names(arrangement) == [["TV", "lamp 10", "Lamp 2", "clock"]])

        arrangement.choose(.name)
        #expect(arrangement.isAscending)
    }

    @Test func theGroupsAreInOrderWithTheUngroupedLast() {
        let groups = TableArrangement(sort: Column.name, group: .source).groups(of: rows, value: value)
        #expect(groups.map(\.title) == ["attic", "Hall", nil])
        #expect(groups.map { $0.rows.map(\.id) } == [["Lamp 2"], ["lamp 10", "TV"], ["clock"]])
        #expect(groups.map(\.id) == ["attic", "Hall", ""])
    }

    @Test func aTableWithoutRowsHasNoGroups() {
        let none: [Row] = []
        #expect(TableArrangement(sort: Column.name).groups(of: none, value: value).isEmpty)
        #expect(TableArrangement(sort: Column.name, group: .source).groups(of: none, value: value).isEmpty)
    }

    @Test func numbersComeBeforeWordsAndTitleTheirGroup() {
        #expect(TableValue.number(80).precedes(.text("a")))
        #expect(!TableValue.text("a").precedes(.number(80)))
        #expect(TableValue.number(8123).title == "8123")
        #expect(TableValue.text("Hall").title == "Hall")
    }
}
