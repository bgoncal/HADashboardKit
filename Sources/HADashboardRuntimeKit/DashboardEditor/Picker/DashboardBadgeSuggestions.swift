import HADashboardKit
import HAKit

/// The badges suggested for an entity (`generateBadgeSuggestions`).
@MainActor
public struct DashboardBadgeSuggestions {
    private let context: DashboardContext

    public init(context: DashboardContext) {
        self.context = context
    }

    public func badges(for entityId: String) -> [DashboardCardSuggestion] {
        guard let entity = context.states.entity(entityId) else {
            return []
        }
        let id: HADashboardValue = .string(entityId)
        var badges = [
            DashboardCardSuggestion(config: ["type": "entity", "entity": id], label: nil, kind: .badge),
            DashboardCardSuggestion(
                config: ["type": "entity", "entity": id, "label": DashboardConfigMigrations.defaultName],
                label: context.strings.form.words.text("badge_picker.with_name"),
                kind: .badge
            ),
        ]
        if DashboardCardStubs.alertDomains.contains(entity.domain) {
            badges.append(DashboardCardSuggestion(config: ["type": "alert", "entity": id], label: nil, kind: .badge))
        }
        return badges
    }
}
