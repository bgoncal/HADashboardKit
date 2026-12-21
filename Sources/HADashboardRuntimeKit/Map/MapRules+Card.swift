import Foundation
import HAKit

public extension MapRules {
    /// What a `map` card shows: the entities it lists (a zone as its area, anything else where it
    /// says it is), with `show_all` every person, tracker and zone, and the `geo_location`
    /// entities of the sources it names (`all` for any), as `hui-map-card` tracks them. A card
    /// draws passive zones too.
    static func places(
        for card: HADashboardMapCard,
        entities: [HAEntity],
        presenter: DashboardEntityPresenter
    ) -> [MapPlace] {
        let byId = Dictionary(entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        var places: [MapPlace] = []
        var seen: Set<String> = []
        func add(_ place: MapPlace?) {
            if let place, seen.insert(place.entityId).inserted {
                places.append(place)
            }
        }
        for configured in card.entities {
            guard let entity = byId[configured.entity] else {
                continue
            }
            let found = Domain(entityId: entity.entityId) == .zone
                ? Self.places(entities: [entity], presenter: presenter, includesPassiveZones: true).first
                : place(of: entity, presenter: presenter, states: byId)
            add(found.map { relabelled($0, configured: configured, entity: entity, presenter: presenter) })
        }
        if card.showsAll == true {
            let domains: Set<Domain> = [.person, .deviceTracker, .zone]
            let shown = entities.filter { Domain(entityId: $0.entityId).map(domains.contains) == true }
            Self.places(entities: shown, presenter: presenter, includesPassiveZones: true).forEach(add)
        }
        let sources = Set(card.geoLocationSources.map(\.source))
        if !sources.isEmpty {
            let shown = entities.filter { entity in
                Domain(entityId: entity.entityId) == .geoLocation
                    && (sources.contains("all")
                        || (entity.attributes.dictionary["source"] as? String).map(sources.contains) == true)
            }
            Self.places(entities: shown, presenter: presenter).forEach(add)
        }
        return places
    }

    /// A listed entity's marker as its configuration labels it: its own name's initials, its
    /// state, or an attribute.
    private static func relabelled(
        _ place: MapPlace,
        configured: HADashboardMapEntity,
        entity: HAEntity,
        presenter: DashboardEntityPresenter
    ) -> MapPlace {
        let name = configured.name ?? place.name
        let label: String = switch configured.labelMode {
        case .state:
            presenter.stateText(entity)
        case .attribute:
            configured.attribute.flatMap { attribute in
                entity.attributes.dictionary[attribute].map { "\($0)\(configured.unit.map { " \($0)" } ?? "")" }
            } ?? place.label
        case .name, .icon, .unknown, nil:
            configured.name.map { initials(of: $0, count: place.kind == .zone ? 2 : 3) } ?? place.label
        }
        return MapPlace(
            entityId: place.entityId,
            kind: place.kind,
            name: name,
            label: label,
            latitude: place.latitude,
            longitude: place.longitude,
            radius: place.radius,
            isPassive: place.isPassive,
            color: place.color,
            icon: place.icon
        )
    }
}
