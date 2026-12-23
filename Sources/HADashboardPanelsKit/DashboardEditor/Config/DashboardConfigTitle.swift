import HADashboardRuntimeKit
import HADashboardUIKit

/// What the page that edits a card is called.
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
}
