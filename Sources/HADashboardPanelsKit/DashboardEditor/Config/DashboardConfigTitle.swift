import HADashboardRuntimeKit
import HADashboardUIKit

/// What the page that edits a card or a badge is called.
@MainActor
enum DashboardConfigTitle {
    static func card(_ value: HADashboardValue, words: DashboardFrontendWords) -> String {
        guard let type = value["type"]?.stringValue, !type.isEmpty else {
            return words.text("edit_card.header")
        }
        return words.text(
            "edit_card.typed_header",
            ["type": DashboardCardCatalog.name(ofType: type, words: words)]
        )
    }

    static func badge(_ value: HADashboardValue, words: DashboardFrontendWords) -> String {
        let type = value["type"]?.stringValue ?? "entity"
        guard !type.isEmpty else {
            return words.text("edit_badge.header")
        }
        return words.text(
            "edit_badge.typed_header",
            ["type": DashboardBadgeCatalog.name(ofType: type, words: words)]
        )
    }
}
