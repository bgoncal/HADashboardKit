import Foundation

/// Rows of a table that have the same in the column it is grouped by; `title` is `nil` for those
/// that have nothing there, and for the only group of a table that is not grouped.
public struct TableGroup<Row: Identifiable>: Identifiable {
    public var id: String {
        title ?? ""
    }

    public let title: String?
    public let rows: [Row]

    public init(title: String?, rows: [Row]) {
        self.title = title
        self.rows = rows
    }

    /// Rows by what they have in a column, in its order, those with nothing there last; the rows
    /// of a group keep the order they come in.
    public static func groups(of rows: [Row], by value: (Row) -> TableValue?) -> [TableGroup<Row>] {
        Dictionary(grouping: rows, by: value).sorted { first, second in
            switch (first.key, second.key) {
            case let (first?, second?): first.precedes(second)
            case (.some, nil): true
            case (nil, _): false
            }
        }.map { TableGroup(title: $0.key?.title, rows: $0.value) }
    }
}

extension TableGroup: Equatable where Row: Equatable {}
