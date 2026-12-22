import Foundation

/// The kinds of entity that can be an alert of the security summary (`ALERT_DOMAINS`): the ones
/// with a state that says something is wrong. Any other kind is `unknown` and is not offered.
public enum SecurityAlertDomain: String, CaseIterable, Sendable {
    case alarmControlPanel = "alarm_control_panel"
    case binarySensor = "binary_sensor"
    case cover
    case lock
    case unknown

    /// The kind an entity is, by its id.
    public init(entityId: String) {
        self = entityId.split(separator: ".").first.flatMap { SecurityAlertDomain(rawValue: String($0)) } ?? .unknown
    }
}
