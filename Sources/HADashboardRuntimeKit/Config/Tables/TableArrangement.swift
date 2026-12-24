import Foundation

/// How a table's rows are laid out (`ha-data-table`): the column they are sorted by, which way,
/// and the column they are grouped by, if any.
public struct TableArrangement<Column: Hashable & Sendable>: Equatable, Sendable {
    public private(set) var sort: Column
    public private(set) var isAscending = true
    public var group: Column?

    public init(sort: Column, group: Column? = nil) {
        self.sort = sort
        self.group = group
    }

    /// Sorts by a column; choosing the one the table is sorted by turns it round.
    public mutating func choose(_ column: Column) {
        isAscending = column == sort ? !isAscending : true
        sort = column
    }

    /// The rows by the groups' titles, those without one last, each group sorted; what a row lacks
    /// comes after what the others have, whichever way they are sorted.
    public func groups<Row: Identifiable>(
        of rows: [Row],
        value: (Row, Column) -> TableValue?
    ) -> [TableGroup<Row>] {
        let sorted = rows.map { (row: $0, value: value($0, sort)) }.sorted { first, second in
            switch (first.value, second.value) {
            case let (first?, second?): isAscending ? first.precedes(second) : second.precedes(first)
            case (.some, nil): true
            case (nil, _): false
            }
        }.map(\.row)
        guard let group else {
            return sorted.isEmpty ? [] : [TableGroup(title: nil, rows: sorted)]
        }
        return TableGroup.groups(of: sorted) { value($0, group) }
    }
}
