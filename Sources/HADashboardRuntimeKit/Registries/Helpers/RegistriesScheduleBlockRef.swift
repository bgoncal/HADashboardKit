import Foundation

/// Points at one time block of a schedule's week: the frontend's `ScheduleBlockRef`.
public struct RegistriesScheduleBlockRef: Hashable, Sendable {
    public let day: RegistriesScheduleWeekday
    public let index: Int

    public init(day: RegistriesScheduleWeekday, index: Int) {
        self.day = day
        self.index = index
    }
}
