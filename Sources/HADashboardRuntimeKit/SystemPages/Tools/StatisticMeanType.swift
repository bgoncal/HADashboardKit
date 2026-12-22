import Foundation

/// How the recorder averages a statistic (`StatisticMeanType`), as the server numbers it.
public enum StatisticMeanType: Int, CaseIterable, Sendable {
    case none = 0
    case arithmetic = 1
    case circular = 2
    /// A kind this version does not know.
    case unknown = -1

    /// The kind the server's number names; `none` when it sent none.
    public init(value: HADashboardValue?) {
        guard let number = value?.intValue else {
            self = .none
            return
        }
        self = StatisticMeanType(rawValue: number) ?? .unknown
    }
}
