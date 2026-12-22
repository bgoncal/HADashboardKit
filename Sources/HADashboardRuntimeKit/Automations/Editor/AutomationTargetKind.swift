import Foundation

/// What an action's target names its subjects by (`HassServiceTarget`), in the order a row says
/// them.
public enum AutomationTargetKind: String, CaseIterable, Sendable {
    case entity = "entity_id"
    case device = "device_id"
    case area = "area_id"
    case floor = "floor_id"
    case label = "label_id"
    case unknown

    public init(rawValue: String) {
        self = Self.allCases.first { $0.rawValue == rawValue } ?? .unknown
    }
}
