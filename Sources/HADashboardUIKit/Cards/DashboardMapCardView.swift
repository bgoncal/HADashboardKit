import SwiftUI

/// The `map` card: the entities it lists, with `show_all` everyone and every zone, and the
/// `geo_location` entities of its sources, on a map under its title, as the map dashboard draws
/// them (``MapRules``, ``HAMap``). A tap on a marker opens its entity's details. The frontend's
/// `hui-map-card`.
///
/// Not drawn yet: the paths of `hours_to_show`, marker clustering, a map style, and the
/// `conditions` that filter the entities.
struct DashboardMapCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// A map follows as many entities as it lists, so it is redrawn with the dashboard's
    /// aggregate cards rather than for each entity.
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardMapCard

    init(card: HADashboardMapCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        if #available(iOS 17.0, *) {
            HAMapCard(
                title: card.title,
                places: places,
                heightOverWidth: WebFrameAspectRatio.heightOverWidth(card.aspectRatio) ?? 1,
                labels: HAMap.Labels(resetFocus: context.strings.mapResetFocus),
                onSelect: { place in context.run(.moreInfo(entityId: place.id)) }
            )
        } else {
            DashboardUnsupportedCardView(type: "map")
        }
    }

    private var places: [HAMapPlace] {
        MapRules.places(for: card, entities: Array(states.all), presenter: context.presenter).map { place in
            HAMapPlace(
                id: place.entityId,
                name: place.name,
                label: place.label,
                latitude: place.latitude,
                longitude: place.longitude,
                radius: place.radius,
                isZone: place.kind == .zone,
                isPassive: place.isPassive,
                color: color(place),
                icon: place.icon
                    .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) }
            )
        }
    }

    /// A listed entity's own colour, or the map's.
    private func color(_ place: MapPlace) -> Color {
        if let configured = card.entities.first(where: { $0.entity == place.entityId })?.color,
           let color = DashboardColor.color(named: configured) {
            return color
        }
        return switch place.color {
        case .primary: Color.haPrimary
        case .secondaryText: Color(uiColor: .secondaryLabel)
        case let .palette(index): FrontendColors(rawValue: "--color-\(index)")?.color ?? .haPrimary
        }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: map\ntitle: Home\nshow_all: true"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
