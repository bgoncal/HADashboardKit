import Foundation

/// The rows of one category of an automations page, or those in none (`category` `nil`).
public struct AutomationsTableGroup: Identifiable, Equatable, Sendable {
    public var id: String {
        category?.categoryId ?? ""
    }

    public let category: ConfigCategory?
    public let rows: [AutomationsTableRow]

    public init(category: ConfigCategory?, rows: [AutomationsTableRow]) {
        self.category = category
        self.rows = rows
    }
}
