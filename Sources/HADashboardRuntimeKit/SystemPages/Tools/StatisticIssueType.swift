import Foundation

/// What can be wrong with a statistic (`StatisticsValidationResult["type"]`).
public enum StatisticIssueType: String, CaseIterable, Sendable {
    case noState = "no_state"
    case entityNoLongerRecorded = "entity_no_longer_recorded"
    case entityNotRecorded = "entity_not_recorded"
    case stateClassRemoved = "state_class_removed"
    case unitsChanged = "units_changed"
    case meanTypeChanged = "mean_type_changed"
    /// An issue this version does not know.
    case unknown

    public init(rawValue: String) {
        self = Self.allCases.first { $0.rawValue == rawValue && $0 != .unknown } ?? .unknown
    }

    /// Which of a statistic's issues is seen to first (`FIX_ISSUES_ORDER`): the lowest.
    public var fixOrder: Int {
        switch self {
        case .noState: 0
        case .entityNoLongerRecorded, .entityNotRecorded: 1
        case .stateClassRemoved: 2
        case .unitsChanged: 3
        case .meanTypeChanged: 4
        case .unknown: 99
        }
    }

    /// Whether the tool can do something about it (`FIXABLE_ISSUES`), or only explain it.
    public var isFixable: Bool {
        switch self {
        case .noState, .entityNoLongerRecorded, .stateClassRemoved, .unitsChanged, .meanTypeChanged: true
        case .entityNotRecorded, .unknown: false
        }
    }
}
