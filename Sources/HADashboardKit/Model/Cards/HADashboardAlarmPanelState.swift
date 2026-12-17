import Foundation

/// A way of arming an alarm that an `alarm-panel` card offers: `AlarmPanelCardConfigState`.
public enum HADashboardAlarmPanelState: String, Equatable, Sendable, CaseIterable {
    case armAway = "arm_away"
    case armHome = "arm_home"
    case armNight = "arm_night"
    case armVacation = "arm_vacation"
    case armCustomBypass = "arm_custom_bypass"
    /// A value this version of the package does not know.
    case unknown
}
