import Foundation

/// The `todo-list` card: the items of a to-do list, to check off and add to. `shopping-list` is its
/// old name. `TodoListCardConfig` in the frontend.
public struct HADashboardTodoListCard: Equatable, Sendable {
    public let title: String?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let entity: String?
    public let hidesCompleted: Bool?
    public let hidesCreate: Bool?
    public let hidesSectionHeaders: Bool?
    public let sort: String?
    /// The order of the items: `display_order`, or `sort` as the card's type declares it.
    public let displayOrder: HADashboardTodoListDisplayOrder?
    public let itemTapAction: HADashboardTodoListItemTapAction?
    /// Shows only the items due in this period.
    public let dueDatePeriod: HADashboardCalendarPeriod?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.theme = value["theme"]?.stringValue
        self.entity = value["entity"]?.stringValue
        self.hidesCompleted = value["hide_completed"]?.boolValue
        self.hidesCreate = value["hide_create"]?.boolValue
        self.hidesSectionHeaders = value["hide_section_headers"]?.boolValue
        self.sort = value["sort"]?.stringValue
        let order: HADashboardTodoListDisplayOrder? = value.word("display_order", unknown: .unknown)
        self.displayOrder = order ?? value.word("sort", unknown: .unknown)
        self.itemTapAction = value.word("item_tap_action", unknown: HADashboardTodoListItemTapAction.unknown)
        self.dueDatePeriod = HADashboardCalendarPeriod(value: value["due_date_period"]?["calendar"])
    }
}
