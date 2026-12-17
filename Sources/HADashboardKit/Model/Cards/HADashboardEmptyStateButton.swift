import Foundation

/// A button under an empty state's message: the frontend's `EmptyStateButtonConfig`.
public struct HADashboardEmptyStateButton: Equatable, Sendable, Identifiable {
    public let id: String
    public let text: String
    public let icon: String?
    /// The frontend's button appearance: `filled`, `plain`, `outlined` or `accent`.
    public let appearance: String?
    public let tapAction: HADashboardAction?
    public let variant: HADashboardButtonVariant?

    init(value: HADashboardValue, index: Int) {
        self.text = value["text"]?.stringValue ?? ""
        self.id = "\(index):\(text)"
        self.icon = value["icon"]?.stringValue
        self.appearance = value["appearance"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.variant = value.word("variant", unknown: .unknown)
    }
}
