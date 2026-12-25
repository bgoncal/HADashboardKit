import HAKit

/// The switch in an entities card's header, which works everything listed that can be switched:
/// the frontend's `hui-entities-toggle` and `turn-on-off-entities.ts`.
public enum EntitiesHeaderToggle {
    /// The states an entity is turned on from (`STATES_OFF`).
    private static let offStates: Set<String> = [
        Domain.State.closed.rawValue,
        Domain.State.locked.rawValue,
        Domain.State.off.rawValue,
    ]

    /// A card with a title has it from two switchable entities on, unless it says otherwise.
    public static func isShown(on card: HADashboardEntitiesCard) -> Bool {
        if card.title != nil, card.showsHeaderToggle == nil {
            return entityIds(of: card).count > 1
        }
        return card.showsHeaderToggle == true
    }

    /// What the switch works, whether or not the server knows it.
    public static func entityIds(of card: HADashboardEntitiesCard) -> [String] {
        card.entityRows.map(\.entity).filter {
            Domain(rawValue: DashboardEntityState.domain(of: $0))?.togglesOnTap == true
        }
    }

    /// On as soon as one of them is.
    public static func isOn(_ entities: [HAEntity]) -> Bool {
        entities.contains { $0.state == Domain.State.on.rawValue }
    }

    /// The actions that turn them on or off, one for each kind that is worked its own way. What is
    /// already there is left alone.
    public static func calls(turningOn: Bool, _ entities: [HAEntity]) -> [HADashboardServiceCall] {
        let changing = entities.filter { offStates.contains($0.state) == turningOn }
        let groups = Dictionary(grouping: changing) { entity in
            GroupEntities.toggleService(domain: entity.domain, isOn: true) == .turnOn
                ? homeAssistantDomain
                : entity.domain
        }
        return groups.sorted { $0.key < $1.key }.map { domain, entities in
            HADashboardServiceCall(
                domain: domain,
                service: GroupEntities.toggleService(domain: domain, isOn: turningOn).rawValue,
                target: ["entity_id": HADashboardValue(entities.map(\.entityId))],
                data: nil
            )
        }
    }

    /// The domain whose actions turn on and off anything that has the ordinary two.
    private static let homeAssistantDomain = "homeassistant"
}
