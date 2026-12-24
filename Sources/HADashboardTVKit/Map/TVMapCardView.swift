#if os(tvOS)
import MapKit
import SwiftUI

/// The `map` card: where people, things and zones are. Selecting it opens the map over the whole screen.
struct TVMapCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @State private var places: [TVMapPlace] = []
    @State private var camera = MapCameraPosition.automatic
    @State private var isOpen = false

    /// Not observed: the places are worked out again when the states move, and the map is only drawn again
    /// when one of them did.
    private let states: DashboardStateStore
    private let card: HADashboardMapCard

    private static let defaultHeightOverWidth: CGFloat = 0.55

    init(card: HADashboardMapCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        Button {
            isOpen = true
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                        .padding(28)
                }
                Color.clear
                    .aspectRatio(
                        1 / (WebFrameAspectRatio.heightOverWidth(card.aspectRatio) ?? Self.defaultHeightOverWidth),
                        contentMode: .fit
                    )
                    .frame(maxWidth: .infinity, maxHeight: TVDashboardMetrics.maximumPictureHeight)
                    .overlay { TVMapView(places: places, camera: $camera) }
                    .clipped()
            }
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .onReceive(states.$revision) { _ in
            refresh()
        }
        .fullScreenCover(isPresented: $isOpen) {
            TVMapDetailsView(places: TVMapPlace.listed(places))
                .environmentObject(context)
                .environment(\.dashboardTheme, theme)
        }
    }

    private func refresh() {
        let found = MapRules.places(for: card, entities: Array(states.all), presenter: context.presenter)
            .map { TVMapPlace($0, card: card, theme: theme) }
        if found != places {
            places = found
        }
    }

    private var accessibilityLabel: String {
        ([card.title].compactMap { $0 } + places.filter { !$0.isZone }.map(\.name)).joined(separator: ", ")
    }
}

#Preview {
    TVMapCardView(
        card: HADashboardMapCard(value: ["entities": ["zone.home"]]),
        states: TVDashboardPreviewFixtures.context.states
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
