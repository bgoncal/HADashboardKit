import Foundation

/// A length of time as the frontend's duration fields write it: the frontend's `HaDurationData`.
public struct HADashboardDuration: Equatable, Sendable {
    public let days: Double
    public let hours: Double
    public let minutes: Double
    public let seconds: Double
    public let milliseconds: Double

    init?(value: HADashboardValue?) {
        guard let value, value.objectValue != nil else {
            return nil
        }
        self.days = value["days"]?.doubleValue ?? 0
        self.hours = value["hours"]?.doubleValue ?? 0
        self.minutes = value["minutes"]?.doubleValue ?? 0
        self.seconds = value["seconds"]?.doubleValue ?? 0
        self.milliseconds = value["milliseconds"]?.doubleValue ?? 0
    }

    /// The whole of it, in seconds.
    public var timeInterval: TimeInterval {
        days * 86400 + hours * 3600 + minutes * 60 + seconds + milliseconds / 1000
    }
}
