import Foundation

/// The periods the developer tools ask statistics in (`StatisticPeriod`, the two they use).
public enum ToolsStatisticsPeriod: String, CaseIterable, Sendable {
    case fiveMinutes = "5minute"
    case hour

    /// How long a period lasts.
    public var duration: TimeInterval {
        switch self {
        case .fiveMinutes: 300
        case .hour: 3600
        }
    }
}
