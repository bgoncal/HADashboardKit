@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// What an alarm panel card offers for its alarm.
struct AlarmPanelRulesTests {
    @Test func aDisarmedAlarmOffersHomeAndAwayAsFarAsItSupportsThem() throws {
        // Arm home (1) and arm night (4) only.
        let alarm = try #require(Fixtures.entity("alarm_control_panel.home", "disarmed", ["supported_features": 1 | 4]))
        #expect(AlarmPanelRules(entity: alarm, states: nil).modes == [.armedHome])
        // The card's own list is taken as it is.
        #expect(AlarmPanelRules(entity: alarm, states: [.armNight, .armAway, .unknown]).modes == [
            .armedNight, .armedAway,
        ])
    }

    @Test func anArmedAlarmOffersOnlyToDisarmAndAskedForDigitsShowsTheKeypad() throws {
        let alarm = try #require(Fixtures.entity("alarm_control_panel.home", "armed_away", [
            "supported_features": 3, "code_format": "number",
        ]))
        let rules = AlarmPanelRules(entity: alarm, states: nil)
        #expect(rules.modes == [.disarmed])
        #expect(rules.showsKeypad)

        let text = try #require(Fixtures.entity("alarm_control_panel.home", "disarmed", ["code_format": "text"]))
        #expect(!AlarmPanelRules(entity: text, states: nil).showsKeypad)
    }

    @Test func aCodeIsAskedForUnlessTheAlarmHasADefaultOne() throws {
        let alarm = try #require(Fixtures.entity("alarm_control_panel.home", "disarmed", ["code_format": "text"]))
        #expect(AlarmPanelRules(entity: alarm, states: nil).asksForCode)
        #expect(AlarmPanelRules(entity: alarm, states: nil, defaultCode: "").asksForCode)
        #expect(!AlarmPanelRules(entity: alarm, states: nil, defaultCode: "1234").asksForCode)
        let open = try #require(Fixtures.entity("alarm_control_panel.home", "disarmed"))
        #expect(!AlarmPanelRules(entity: open, states: nil).asksForCode)

        #expect(AlarmPanelRules.defaultCode(inSettings: [
            "options": ["alarm_control_panel": ["default_code": "1234"]],
        ]) == "1234")
        #expect(AlarmPanelRules.defaultCode(inSettings: [
            "options": ["alarm_control_panel": ["default_code": ""]],
        ]) == nil)
        #expect(AlarmPanelRules.defaultCode(inSettings: nil) == nil)
    }

    @Test(arguments: [("triggered", true), ("arming", true), ("pending", true), ("armed_home", false)])
    func anAlarmAboutToChangeIsChanging(state: String, expected: Bool) throws {
        let alarm = try #require(Fixtures.entity("alarm_control_panel.home", state))
        #expect(AlarmPanelRules(entity: alarm, states: nil).isChanging == expected)
    }

    @Test func aButtonSaysWhatItDoes() {
        let modes: [AlarmMode] = [.armedHome, .armedAway, .armedNight, .armedVacation, .armedCustomBypass, .disarmed]
        #expect(modes.map { $0.actionLabel(DashboardStrings()) } == [
            "Arm home", "Arm away", "Arm night", "Arm vacation", "Custom bypass", DashboardStrings().alarmDisarm,
        ])
    }

    @Test func theCodeIsSentOnlyWhenOneWasTyped() {
        #expect(AlarmPanelRules.data(code: "").isEmpty)
        #expect(AlarmPanelRules.data(code: "1234") == ["code": .string("1234")])
        #expect(AlarmPanelRules.defaultStates == [.armHome, .armAway])
    }
}
