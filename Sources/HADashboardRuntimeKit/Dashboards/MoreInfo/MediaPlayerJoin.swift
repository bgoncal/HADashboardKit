import Foundation

/// Grouping media players from one's details (`dialog-join-media-players`): which players can
/// join, which already have, and the actions that make the group what was chosen.
public enum MediaPlayerJoin {
    /// `MediaPlayerEntityFeature.GROUPING`.
    public static let groupingFeature = 524_288

    /// The players that can join one (`_mediaPlayerEntities`): the other media players of its
    /// integration that have a state and support grouping, by entity id.
    public static func candidates(for entityId: String, hass: HomeAssistantSnapshot) -> [String] {
        guard let platform = hass.entities[entityId]?.platform else {
            return []
        }
        return hass.entities.values
            .filter { entry in
                entry.entityId != entityId && entry.entityId.hasPrefix("media_player.") && entry.platform == platform
                    && hass.states[entry.entityId]?.supportsFeature(groupingFeature) == true
            }
            .map(\.entityId)
            .sorted()
    }

    /// The players already grouped with one: its `group_members` without itself.
    public static func members(of entityId: String, hass: HomeAssistantSnapshot) -> [String] {
        (hass.states[entityId]?.attributes["group_members"]?.arrayValue ?? [])
            .compactMap(\.stringValue)
            .filter { $0 != entityId }
    }

    /// What "Apply" does (`_submit`): the player is joined by what is chosen, and what was a
    /// member and is no longer chosen leaves.
    public static func calls(entityId: String, selected: [String], members: [String]) -> [HADashboardServiceCall] {
        let join = HADashboardServiceCall(
            domain: "media_player",
            service: "join",
            target: ["entity_id": .string(entityId)],
            data: ["group_members": .array(selected.map(HADashboardValue.string))]
        )
        let unjoin = members.filter { !selected.contains($0) }.map { member in
            HADashboardServiceCall(domain: "media_player", service: "unjoin", target: ["entity_id": .string(member)])
        }
        return [join] + unjoin
    }
}
