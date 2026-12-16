import Foundation

/// A row shown only while its conditions hold: the frontend's `ConditionalRowConfig`.
public struct HADashboardConditionalRow: Equatable, Sendable {
    public let conditions: [HADashboardCondition]
    public let row: HADashboardRow

    init?(value: HADashboardValue, index: Int) {
        guard let row = value["row"] else {
            return nil
        }
        self.conditions = HADashboardCondition.list(from: value["conditions"])
        self.row = HADashboardRow(value: row, index: index)
    }
}
