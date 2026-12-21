import Foundation

/// The words of a `timer-list` card: `ui.components.timer-list` of the frontend.
public struct TimerListCardStrings {
    public var addTimer = "Add timer"
    public var noTimers = "No active timers"
    public var pausedName: (_ name: String) -> String = { "\($0) (paused)" }
    public var finishedName: (_ name: String) -> String = { "\($0) (finished)" }
    public var addMinute = "Add 1 minute"
    public var addMinuteShort = "+1:00"
    public var pause = "Pause"
    public var resume = "Resume"
    public var cancel = "Cancel"
    public var remove = "Remove"
    public var unavailable = "Unavailable"
    public var start = "Start"
    public var name = "Name"
    public var duration = "Duration"

    public init() {}
}
