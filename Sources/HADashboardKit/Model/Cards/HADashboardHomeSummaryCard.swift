import Foundation

/// One of the home dashboard's summaries ("2 lights on"): the frontend's `HomeSummaryCard`.
public struct HADashboardHomeSummaryCard: Equatable, Sendable {
    public let summary: HomeSummary
    public let alertEntities: [SecurityAlertEntity]
    public let hiddenEntities: [String]
    public let isVertical: Bool
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init(value: HADashboardValue) {
        self.summary = HomeSummary(rawValue: value["summary"]?.stringValue ?? "") ?? .unknown
        self.alertEntities = SecurityAlertEntity.list(from: value["alert_entities"])
        self.hiddenEntities = value["hidden_entities"]?.stringArrayValue ?? []
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
