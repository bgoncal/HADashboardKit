import Foundation

/// The seven days of a schedule, each with its time blocks sorted by start: the frontend's
/// `ScheduleWeek`, and what its `src/data/schedule.ts` does to one.
public struct RegistriesScheduleWeek: Equatable, Sendable {
    private var days: [RegistriesScheduleWeekday: [RegistriesScheduleBlock]]

    /// Reads the week of a schedule as the server lists it, or of a form's data, its times
    /// normalized and its blocks sorted: `getScheduleWeek`. A day left out has no blocks.
    public init(_ schedule: [String: HADashboardValue] = [:]) {
        days = [:]
        for day in RegistriesScheduleWeekday.allCases {
            let blocks = (schedule[day.rawValue]?.arrayValue ?? []).compactMap(RegistriesScheduleBlock.init)
            days[day] = Self.sorted(blocks.map(\.normalized))
        }
    }

    /// The blocks of a day, sorted by start.
    public subscript(day: RegistriesScheduleWeekday) -> [RegistriesScheduleBlock] {
        days[day] ?? []
    }

    /// The block a reference points at, `nil` when the day has none there.
    public subscript(ref: RegistriesScheduleBlockRef) -> RegistriesScheduleBlock? {
        let blocks = self[ref.day]
        return blocks.indices.contains(ref.index) ? blocks[ref.index] : nil
    }

    /// Whether any day has a block: `hasScheduleBlocks`.
    public var hasBlocks: Bool {
        RegistriesScheduleWeekday.allCases.contains { !self[$0].isEmpty }
    }

    /// The week as it is sent: every day by its name, with its blocks.
    public var values: [String: HADashboardValue] {
        var values: [String: HADashboardValue] = [:]
        for day in RegistriesScheduleWeekday.allCases {
            values[day.rawValue] = .array(self[day].map(\.value))
        }
        return values
    }

    /// The week without a block: `removeScheduleBlock`.
    public func removing(_ ref: RegistriesScheduleBlockRef) -> RegistriesScheduleWeek {
        var week = self
        week.days[ref.day] = self[ref.day].enumerated().filter { $0.offset != ref.index }.map(\.element)
        return week
    }

    /// The week with a block on the given days. A block that was edited is taken from the day it
    /// was on first, so it is only on `days` afterwards: `applyScheduleBlock`.
    public func applying(
        _ block: RegistriesScheduleBlock,
        to days: [RegistriesScheduleWeekday],
        replacing source: RegistriesScheduleBlockRef? = nil
    ) -> RegistriesScheduleWeek {
        var week = source.map(removing) ?? self
        for day in days {
            week.days[day] = Self.sorted(week[day] + [block])
        }
        return week
    }

    /// The week with the blocks of the target days replaced by those of a day: `copyScheduleDay`.
    public func copying(
        _ source: RegistriesScheduleWeekday,
        to targets: [RegistriesScheduleWeekday]
    ) -> RegistriesScheduleWeek {
        var week = self
        for day in targets where day != source {
            week.days[day] = self[source]
        }
        return week
    }

    /// The week with a day emptied: the timeline's "Clear day".
    public func clearing(_ day: RegistriesScheduleWeekday) -> RegistriesScheduleWeek {
        var week = self
        week.days[day] = []
        return week
    }

    /// The days on which a block would overlap another, leaving out the block it replaces:
    /// `getConflictingDays`.
    public func conflictingDays(
        for block: RegistriesScheduleBlock,
        on days: [RegistriesScheduleWeekday],
        replacing source: RegistriesScheduleBlockRef? = nil
    ) -> [RegistriesScheduleWeekday] {
        days.filter { day in
            self[day].enumerated().contains { index, other in
                if source == RegistriesScheduleBlockRef(day: day, index: index) {
                    return false
                }
                return block.start < other.end && other.start < block.end
            }
        }
    }

    /// Blocks by start, those that start together left in their order, as JavaScript's sort does.
    private static func sorted(_ blocks: [RegistriesScheduleBlock]) -> [RegistriesScheduleBlock] {
        blocks.enumerated()
            .sorted { ($0.element.start, $0.offset) < ($1.element.start, $1.offset) }
            .map(\.element)
    }
}
