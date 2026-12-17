import Foundation

/// A period counted on the calendar: this week, last month, tomorrow. The `calendar` of a
/// statistic's period or of a to-do list's due dates.
public struct HADashboardCalendarPeriod: Equatable, Sendable {
    /// The unit: `day`, `week`, `month`, `year`…
    public let period: String
    /// How many of them away from now: `-1` is the one before the current one.
    public let offset: Double?

    init?(value: HADashboardValue?) {
        guard let period = value?["period"]?.stringValue else {
            return nil
        }
        self.period = period
        self.offset = value?["offset"]?.doubleValue
    }
}
