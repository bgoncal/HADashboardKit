import HADashboardKit
import Testing

/// Actions are read into what they do, with what they ask before doing it around them.
struct ActionTests {
    private func tapAction(_ yaml: String) throws -> HADashboardAction? {
        let card = try HADashboardParser.card(yaml: "type: tile\nentity: lock.door\ntap_action:\n\(yaml)")
        guard case let .tile(tile) = card.content else {
            return nil
        }
        return tile.tapAction
    }

    @Test func anActionWithAConfirmationWrapsWhatItDoes() throws {
        let action = try tapAction("""
          action: toggle
          confirmation:
            text: Unlock the door?
            title: Front door
            confirm_text: Unlock
            dismiss_text: Leave it
            exemptions:
              - user: user-1
              - user: user-2
        """)
        let confirmation = HADashboardActionConfirmation(
            text: "Unlock the door?",
            title: "Front door",
            confirmText: "Unlock",
            dismissText: "Leave it",
            exemptedUserIds: ["user-1", "user-2"]
        )
        #expect(action == .confirmed(.toggle, confirmation))
        #expect(action?.unconfirmed == .toggle)
        #expect(action?.confirmation == confirmation)
        #expect(action?.isActionable == true)
    }

    @Test func confirmationTrueAsksTheFrontendsOwnQuestion() throws {
        let action = try tapAction("  action: toggle\n  confirmation: true")
        #expect(action == .confirmed(.toggle, HADashboardActionConfirmation()))
    }

    @Test func confirmationFalseAndNoConfirmationAreTheActionAlone() throws {
        #expect(try tapAction("  action: toggle\n  confirmation: false") == .toggle)
        let plain = try tapAction("  action: toggle")
        #expect(plain == .toggle)
        #expect(plain?.confirmation == nil)
        #expect(plain?.unconfirmed == .toggle)
    }

    @Test func anActionThatDoesNothingAsksNothing() throws {
        let action = try tapAction("  action: none\n  confirmation: true")
        #expect(action == HADashboardAction.none)
        #expect(action?.isActionable == false)
    }

    @Test func aRowWithAButtonKeepsItsConfirmation() throws {
        let card = try HADashboardParser.card(yaml: """
        type: entities
        entities:
          - entity: script.restart
            action_name: Run
            confirmation:
              text: Restart now?
        """)
        guard case let .entities(entities) = card.content else {
            Issue.record("not an entities card")
            return
        }
        #expect(entities.entityRows.first?.confirmation == HADashboardActionConfirmation(text: "Restart now?"))
    }
}
