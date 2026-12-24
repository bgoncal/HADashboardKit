import Foundation

/// What a row has in a column of a table: what the rows are sorted and grouped by.
public enum TableValue: Hashable, Sendable {
    case text(String)
    case number(Double)

    /// The order the frontend's tables sort in: numbers by their size, words as people read them.
    public func precedes(_ other: TableValue) -> Bool {
        switch (self, other) {
        case let (.number(first), .number(second)): first < second
        case let (.text(first), .text(second)): first.localizedStandardCompare(second) == .orderedAscending
        case (.number, .text): true
        case (.text, .number): false
        }
    }

    /// What titles a group of the rows that have it.
    public var title: String {
        switch self {
        case let .text(text): text
        case let .number(number): number.formatted(.number.grouping(.never))
        }
    }
}
