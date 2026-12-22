import Foundation

/// Why a time block being edited cannot be put in the week: the block editor's `DraftProblem`.
public enum RegistriesScheduleBlockProblem: Equatable, Sendable {
    case invalidTime
    case endBeforeStart
    case noDays
    /// It would overlap another block on these days.
    case overlap([RegistriesScheduleWeekday])
}
