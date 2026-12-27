public extension AlarmMode {
    /// What the button that puts an alarm in the mode says: "Arm home", where `label(_:)` names the
    /// mode itself ("Home").
    func actionLabel(_ strings: DashboardStrings) -> String {
        switch self {
        case .armedHome: strings.frontendString("ui.card.alarm_control_panel.arm_home") ?? "Arm home"
        case .armedAway: strings.frontendString("ui.card.alarm_control_panel.arm_away") ?? "Arm away"
        case .armedNight: strings.frontendString("ui.card.alarm_control_panel.arm_night") ?? "Arm night"
        case .armedVacation: strings.frontendString("ui.card.alarm_control_panel.arm_vacation") ?? "Arm vacation"
        case .armedCustomBypass:
            strings.frontendString("ui.card.alarm_control_panel.arm_custom_bypass") ?? "Custom bypass"
        case .disarmed: strings.alarmDisarm
        }
    }
}
