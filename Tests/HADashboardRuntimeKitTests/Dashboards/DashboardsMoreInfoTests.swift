import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The entity details' leftovers: grouping media players and the zone made where a person is, as
/// the frontend's `dialog-join-media-players` and `more-info-person` do them.
struct DashboardsMoreInfoTests {
    private func player(_ entityId: String, features: Int, members: [String] = []) -> DashboardEntityState {
        DashboardEntityState(entityId: entityId, state: "playing", attributes: [
            "supported_features": .number(Double(features)),
            "group_members": .array(members.map(HADashboardValue.string)),
        ])
    }

    private var hass: HomeAssistantSnapshot {
        let grouping = MediaPlayerJoin.groupingFeature
        let states = [
            player(
                "media_player.kitchen",
                features: grouping | 1,
                members: ["media_player.kitchen", "media_player.bath"]
            ),
            player("media_player.living", features: grouping),
            player("media_player.bath", features: grouping),
            player("media_player.tv", features: grouping),
            player("media_player.old", features: 1),
        ]
        let entries = [
            ("media_player.kitchen", "sonos"), ("media_player.living", "sonos"), ("media_player.bath", "sonos"),
            ("media_player.tv", "cast"), ("media_player.old", "sonos"), ("media_player.gone", "sonos"),
            ("sensor.sonos_battery", "sonos"),
        ]
        return HomeAssistantSnapshot(
            states: states,
            entities: entries.map { DashboardEntityRegistryEntry(entityId: $0.0, platform: $0.1) }
        )
    }

    @Test func thePlayersThatCanJoinAreTheIntegrationsOwnThatGroup() {
        #expect(MediaPlayerJoin.groupingFeature == 524_288)
        // Not the player itself, another integration's, one that cannot group, one without a state
        // or what is no media player.
        #expect(MediaPlayerJoin.candidates(for: "media_player.kitchen", hass: hass) == [
            "media_player.bath", "media_player.living",
        ])
        #expect(MediaPlayerJoin.candidates(for: "media_player.tv", hass: hass).isEmpty)
        #expect(MediaPlayerJoin.candidates(for: "media_player.unknown", hass: hass).isEmpty)
    }

    @Test func thePlayersAlreadyGroupedAreItsMembersWithoutItself() {
        #expect(MediaPlayerJoin.members(of: "media_player.kitchen", hass: hass) == ["media_player.bath"])
        #expect(MediaPlayerJoin.members(of: "media_player.living", hass: hass).isEmpty)
        #expect(MediaPlayerJoin.members(of: "media_player.unknown", hass: hass).isEmpty)
    }

    @Test func applyingJoinsWhatIsChosenAndReleasesWhatNoLongerIs() {
        let calls = MediaPlayerJoin.calls(
            entityId: "media_player.kitchen",
            selected: ["media_player.living"],
            members: ["media_player.bath", "media_player.living"]
        )
        #expect(calls == [
            HADashboardServiceCall(
                domain: "media_player",
                service: "join",
                target: ["entity_id": "media_player.kitchen"],
                data: ["group_members": ["media_player.living"]]
            ),
            HADashboardServiceCall(
                domain: "media_player",
                service: "unjoin",
                target: ["entity_id": "media_player.bath"]
            ),
        ])
        // Nothing chosen still joins, with no members, as the frontend sends it.
        #expect(MediaPlayerJoin.calls(entityId: "media_player.kitchen", selected: [], members: []).map(\.service) == [
            "join",
        ])
    }

    @Test func aZoneIsMadeWhereThePersonIs() {
        #expect(PersonZoneLink.newZonePath == "/config/zone/new")
        #expect(
            PersonZoneLink.newZoneAddress(latitude: 52.37, longitude: 4.89)
                == "/config/zone/new?latitude=52.37&longitude=4.89"
        )
        #expect(PersonZoneLink.newZoneAddress(latitude: nil, longitude: 4.89) == "/config/zone/new")
        let sydney: [String: Any] = ["latitude": NSNumber(value: -33.5), "longitude": NSNumber(value: 151)]
        #expect(PersonZoneLink.newZoneAddress(of: sydney) == "/config/zone/new?latitude=-33.5&longitude=151.0")
        #expect(PersonZoneLink.newZoneAddress(of: ["latitude": "x"]) == "/config/zone/new")
    }
}
