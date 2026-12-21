import Foundation

/// A group of the devices table's rows: those with one value of the column it is grouped by, or
/// those without one (`title` `nil`).
public struct DevicesTableGroup: Identifiable, Equatable, Sendable {
    public var id: String {
        title ?? ""
    }

    public let title: String?
    public let rows: [DevicesTableRow]

    public init(title: String?, rows: [DevicesTableRow]) {
        self.title = title
        self.rows = rows
    }
}
