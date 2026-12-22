import Foundation

/// The coloured dot ahead of a feature's status on the account page (`.status-dot`).
public enum CloudStatusDot: String, CaseIterable, Sendable {
    case enabled
    case warning
    case disabled
}
