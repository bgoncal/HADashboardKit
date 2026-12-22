import Foundation

/// How the infrared devices are doing, as the dashboard says it.
public enum InfraredStatus: String, CaseIterable, Sendable {
    case online
    case warning
    case offline
}
