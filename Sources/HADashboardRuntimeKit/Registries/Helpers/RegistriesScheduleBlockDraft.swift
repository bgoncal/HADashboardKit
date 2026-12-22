import Foundation

/// A time block as the block editor holds it while it is edited (`ha-schedule-block-editor`): its
/// times as typed, the days it goes on and its additional data, with what is wrong with it.
public struct RegistriesScheduleBlockDraft: Equatable, Sendable {
    /// What a new block starts as: `NEW_BLOCK`.
    public static let newBlock = RegistriesScheduleBlock(from: "08:00", to: "17:00")

    public var from: String
    public var to: String
    public var days: [RegistriesScheduleWeekday]
    /// The additional data as written, `nil` when there is none.
    public var data: HADashboardValue?

    /// The draft of a block of the week, or of a new one: an end at `24:00` shows as midnight, a
    /// block that exists starts on its own day and a new one on none.
    public init(block: RegistriesScheduleBlock = newBlock, source: RegistriesScheduleBlockRef? = nil) {
        from = block.from
        to = RegistriesScheduleTime.endAsMidnight(block.to)
        days = source.map { [$0.day] } ?? []
        data = block.data.map(HADashboardValue.object)
    }

    /// The block the draft makes: its times normalized, its data left out when empty (`_draft`).
    public var block: RegistriesScheduleBlock {
        var block = RegistriesScheduleBlock(from: from.isEmpty ? "00:00" : from, to: to.isEmpty ? "00:00" : to)
            .normalized
        if let data = data?.objectValue, !data.isEmpty {
            block.data = data
        }
        return block
    }

    /// Whether the additional data is none, or a mapping the server takes.
    public var isDataValid: Bool {
        data.map(RegistriesScheduleBlock.isData) ?? true
    }

    /// What keeps the draft out of the week, the first of: a time that is not one, an end not
    /// after the start, no day, a day where it overlaps another block (`_problem`).
    public func problem(
        in week: RegistriesScheduleWeek,
        replacing source: RegistriesScheduleBlockRef? = nil
    ) -> RegistriesScheduleBlockProblem? {
        guard RegistriesScheduleTime.isValid(from), RegistriesScheduleTime.isValid(to, isEnd: true) else {
            return .invalidTime
        }
        let made = block
        if made.end <= made.start {
            return .endBeforeStart
        }
        if days.isEmpty {
            return .noDays
        }
        let conflicts = week.conflictingDays(for: made, on: days, replacing: source)
        return conflicts.isEmpty ? nil : .overlap(conflicts)
    }

    /// Whether the draft can be applied: nothing wrong with it and its data.
    public func isValid(in week: RegistriesScheduleWeek, replacing source: RegistriesScheduleBlockRef? = nil) -> Bool {
        problem(in: week, replacing: source) == nil && isDataValid
    }

    /// Whether the draft differs from the block it started as, so that closing loses changes
    /// (`_isDirty`).
    public func isDirty(from block: RegistriesScheduleBlock, source: RegistriesScheduleBlockRef? = nil) -> Bool {
        self != RegistriesScheduleBlockDraft(block: block, source: source)
    }

    /// The week with the draft applied, `nil` while it is not valid.
    public func applied(
        to week: RegistriesScheduleWeek,
        replacing source: RegistriesScheduleBlockRef? = nil
    ) -> RegistriesScheduleWeek? {
        guard isValid(in: week, replacing: source) else {
            return nil
        }
        return week.applying(block, to: days, replacing: source)
    }
}
