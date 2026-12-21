import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// What a map card shows, against what `hui-map-card` tracks for the same configuration.
@MainActor
struct MapCardPlacesTests {
    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any]) -> HAEntity? {
        try? HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }

    private var entities: [HAEntity] {
        [
            entity("zone.home", "1", ["friendly_name": "Home", "latitude": 52.37, "longitude": 4.89, "radius": 100.0]),
            entity("zone.office", "0", [
                "friendly_name": "Office", "latitude": 52.36, "longitude": 4.9, "radius": 50.0, "passive": true,
            ]),
            entity("person.anne", "home", ["friendly_name": "Anne Smith", "latitude": 52.371, "longitude": 4.891]),
            entity("device_tracker.car", "not_home", ["friendly_name": "Car", "latitude": 52.4, "longitude": 4.8]),
            entity("geo_location.quake", "12", [
                "friendly_name": "Quake", "latitude": 52.5, "longitude": 4.7, "source": "usgs_earthquakes_feed",
            ]),
            entity("sensor.temperature", "21", ["friendly_name": "Temperature"]),
        ].compactMap { $0 }
    }

    private func places(_ yaml: String) throws -> [String] {
        let card = try HADashboardParser.card(yaml: yaml)
        guard case let .map(map) = card.content else {
            throw CancellationError()
        }
        return MapRules.places(for: map, entities: entities, presenter: DashboardContext().presenter).map(\.entityId)
    }

    @Test func aCardShowsWhatItListsThatSaysWhereItIs() throws {
        #expect(try places("""
        type: map
        entities:
          - person.anne
          - zone.office
          - sensor.temperature
        """) == ["person.anne", "zone.office"])
    }

    @Test func showAllIsEveryPersonTrackerAndZone() throws {
        let shown = try Set(places("type: map\nshow_all: true"))
        #expect(shown.isSuperset(of: ["zone.office", "person.anne", "device_tracker.car"]))
        #expect(!shown.contains("sensor.temperature"))
        #expect(!shown.contains("geo_location.quake"))
    }

    @Test func geoLocationSourcesAddTheirEntities() throws {
        #expect(try places("type: map\ngeo_location_sources:\n  - usgs_earthquakes_feed") == ["geo_location.quake"])
        #expect(try places("type: map\ngeo_location_sources:\n  - other") == [])
        #expect(try places("type: map\ngeo_location_sources:\n  - all") == ["geo_location.quake"])
    }

    @Test func aListedEntityIsLabelledAsConfigured() throws {
        let card = try HADashboardParser.card(yaml: """
        type: map
        entities:
          - entity: person.anne
            name: Mum
          - entity: device_tracker.car
            label_mode: state
        """)
        guard case let .map(map) = card.content else {
            Issue.record("not a map card")
            return
        }
        let places = MapRules.places(for: map, entities: entities, presenter: DashboardContext().presenter)
        let presenter = DashboardContext().presenter
        let car = try #require(entities.first { $0.entityId == "device_tracker.car" })
        #expect(places.map(\.label) == ["M", presenter.stateText(car)])
        #expect(places.first?.name == "Mum")
    }
}
