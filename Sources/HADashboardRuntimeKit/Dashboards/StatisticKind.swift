import Foundation

/// The kinds of long-term statistics the recorder lists (`statistic_type` of
/// `recorder/list_statistic_ids`).
public enum StatisticKind: String, CaseIterable, Sendable {
    /// Ever-growing totals: meters.
    case sum
    /// Measurements: averages with their lowest and highest.
    case mean
}
