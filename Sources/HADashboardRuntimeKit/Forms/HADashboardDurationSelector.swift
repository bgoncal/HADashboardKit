import Foundation

/// The options of a duration selector: which of days, seconds and milliseconds it asks for, and
/// whether it may be negative. The frontend's `DurationSelector`.
public struct HADashboardDurationSelector: Equatable, Sendable {
    public let enableDay: Bool
    public let enableSecond: Bool
    public let enableMillisecond: Bool
    public let allowNegative: Bool

    public init(
        enableDay: Bool = false,
        enableSecond: Bool = true,
        enableMillisecond: Bool = false,
        allowNegative: Bool = false
    ) {
        self.enableDay = enableDay
        self.enableSecond = enableSecond
        self.enableMillisecond = enableMillisecond
        self.allowNegative = allowNegative
    }

    init(_ value: HADashboardValue) {
        let mode = value["mode"]?.stringValue
        self.init(
            enableDay: value.flag("enable_day"),
            enableSecond: value["enable_second"]?.boolValue ?? true,
            enableMillisecond: value.flag("enable_millisecond"),
            allowNegative: mode.map { $0 != "positive" } ?? value.flag("allow_negative")
        )
    }
}
