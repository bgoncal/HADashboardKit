import Foundation
@testable import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

/// What a logbook card follows and says, against the frontend's `hui-logbook-card`.
struct LogbookCardBehaviourTests {
    private var hass: HomeAssistantSnapshot {
        var hass = HomeAssistantSnapshot()
        hass.areas = [
            DashboardArea(areaId: "kitchen", name: "Kitchen"), DashboardArea(areaId: "hall", name: "Hall"),
        ]
        hass.devices = [
            "hue": DashboardDevice(id: "hue", name: "Hue bulb", areaId: "kitchen"),
            "plug": DashboardDevice(id: "plug", name: "Plug", areaId: "kitchen"),
            "bell": DashboardDevice(id: "bell", name: "Bell", areaId: "hall"),
        ]
        let entries = [
            ("light.ceiling", "hue"), ("sensor.ceiling_power", "hue"), ("switch.plug", "plug"), ("event.bell", "bell"),
        ]
        hass.entities = Dictionary(uniqueKeysWithValues: entries.map { entityId, device in
            (entityId, DashboardEntityRegistryEntry(entityId: entityId, deviceId: device))
        })
        for entityId in hass.entities.keys {
            hass.states[entityId] = DashboardEntityState(entityId: entityId, state: "on", attributes: [:])
        }
        return hass
    }

    private func card(_ options: [String: HADashboardValue]) -> HADashboardLogbookCard {
        HADashboardLogbookCard(value: .object(options))
    }

    @Test func theCardFollowsWhatItsTargetHolds() {
        #expect(card(["entities": ["light.ceiling"]]).followedEntities(in: hass) == ["light.ceiling"])
        #expect(card(["target": ["entity_id": "switch.plug"]]).followedEntities(in: hass) == ["switch.plug"])
        let area = card(["target": ["area_id": "kitchen"]]).followedEntities(in: hass)
        #expect(Set(area) == ["light.ceiling", "sensor.ceiling_power", "switch.plug"])
        #expect(card([:]).followedEntities(in: hass).isEmpty)
    }

    @Test(arguments: [
        (["light.ceiling"], HADashboardLogbookNameDetail.none),
        (["light.ceiling", "sensor.ceiling_power"], .entity),
        (["light.ceiling", "switch.plug"], .device),
        (["light.ceiling", "event.bell"], .area),
        // Nothing is known of either, so they have nothing in common.
        (["light.gone", "light.away"], .area),
    ])
    func theLeastThatTellsTheEntitiesApartIsSaid(entities: [String], expected: HADashboardLogbookNameDetail) {
        let card = card(["entities": HADashboardValue(entities), "name_detail": "auto"])
        #expect(card.shownNameDetail(in: hass) == expected)
    }

    @Test func aCardCanSayHowMuchItWants() {
        let wanted = card(["entities": ["light.ceiling"], "name_detail": "area"])
        #expect(wanted.shownNameDetail(in: hass) == .area)
        let newer = card(["entities": ["light.ceiling"], "name_detail": "galaxy"])
        #expect(newer.shownNameDetail(in: hass) == .none)
    }

    @Test func onlyTheStatesTheCardAsksForAreShown() {
        let on: HADashboardValue = ["state": "on"]
        let message: HADashboardValue = ["message": "started"]
        #expect(card([:]).shows(message))
        #expect(card(["state_filter": []]).shows(message))
        let filtered = card(["state_filter": ["on", "open"]])
        #expect(filtered.shows(on))
        #expect(!filtered.shows(["state": "off"]))
        #expect(!filtered.shows(message))
    }

    @Test func showMoreLeadsToTheActivitySinceYesterday() throws {
        // 2026-12-17 23:30 UTC, which is already the 18th in Tokyo.
        let now = Date(timeIntervalSince1970: 1_797_550_200)
        let address = LogbookAddress.path(
            entities: ["light.a", "light.b"], now: now, timeZone: try #require(TimeZone(identifier: "Asia/Tokyo"))
        )
        let components = try #require(URLComponents(string: address))
        #expect(components.path == "/logbook")
        #expect(components.queryItems == [
            URLQueryItem(name: "start_date", value: "2026-12-16T15:00:00.000Z"),
            URLQueryItem(name: "back", value: "1"),
            URLQueryItem(name: "entity_id", value: "light.a,light.b"),
        ])
    }
}
