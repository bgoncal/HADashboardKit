import HADashboardKit
import Testing

/// The options of a `todo-list` card the frontend reads besides the ones its type declares.
struct TodoListCardOptionsTests {
    private func card(_ yaml: String) throws -> HADashboardTodoListCard? {
        guard case let .todoList(card) = try HADashboardParser.card(yaml: yaml).content else {
            return nil
        }
        return card
    }

    @Test func theOrderAndTheTapAreRead() throws {
        let todo = try card("""
        type: todo-list
        entity: todo.shopping
        display_order: duedate_desc
        item_tap_action: toggle
        """)
        #expect(todo?.displayOrder == .duedateDesc)
        #expect(todo?.itemTapAction == .toggle)
    }

    @Test func sortIsReadWhenThereIsNoDisplayOrder() throws {
        try #expect(card("type: todo-list\nentity: todo.shopping\nsort: alpha_asc")?.displayOrder == .alphaAsc)
        try #expect(card("type: todo-list\nentity: todo.shopping")?.displayOrder == nil)
    }

    @Test func wordsNotKnownYetAreUnknown() throws {
        let todo = try card("""
        type: todo-list
        entity: todo.shopping
        display_order: by_colour
        item_tap_action: archive
        """)
        #expect(todo?.displayOrder == .unknown)
        #expect(todo?.itemTapAction == .unknown)
    }

    @Test func theWordsAreTheFrontends() {
        #expect(HADashboardTodoListDisplayOrder.allCases.map(\.rawValue) == [
            "none", "alpha_asc", "alpha_desc", "duedate_asc", "duedate_desc", "unknown",
        ])
        #expect(HADashboardTodoListItemTapAction.allCases.map(\.rawValue) == ["edit", "toggle", "unknown"])
    }
}
