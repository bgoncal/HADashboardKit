import Foundation

/// The dot a line of a trace's timeline is drawn with, by the icon the frontend gives it.
public enum AutomationTraceTimelineIcon: String, CaseIterable, Sendable {
    /// `mdiCircle`: what triggered, and a run that finished.
    case circle
    /// `mdiCircleOffOutline`: a trigger that did not fire.
    case circleOff
    /// `mdiRecordCircleOutline`: a step.
    case record
    /// `mdiCircleOutline`: what the logbook says happened.
    case circleOutline
    /// `mdiProgressClock`: a run still going.
    case progressClock
    /// `mdiProgressWrench`: a run that was debugged.
    case progressWrench
    /// `mdiAlertCircle`: a run that stopped before its end.
    case alertCircle
}
