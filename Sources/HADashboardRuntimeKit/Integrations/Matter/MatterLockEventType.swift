import Foundation

/// What a Matter lock did or met with, among the events a device's page lists
/// (`ha-device-info-matter-lock`'s `EVENT_ICONS`).
public enum MatterLockEventType: String, CaseIterable, Sendable {
    case lock
    case unlock
    case lockJammed = "lock_jammed"
    case lockFailure = "lock_failure"
    case invalidPin = "invalid_pin"
    /// An event the page does not list.
    case unknown

    /// The case an event entity's `event_type` stands for; ``unknown`` for one that stands for none.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The event a lock's state counts as (`LOCK_STATE_EVENTS`): locked, unlocked or jammed;
    /// ``unknown`` for any other state.
    public init(lockState: String?) {
        switch lockState {
        case "locked": self = .lock
        case "unlocked": self = .unlock
        case "jammed": self = .lockJammed
        default: self = .unknown
        }
    }
}
