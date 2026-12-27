import SwiftUI

/// One column of a view that flows its cards: they keep their own heights, one under the other.
///
/// A card its conditions hide leaves no gap.
struct DashboardCardColumn: View {
    @EnvironmentObject private var context: DashboardContext

    let cards: [HADashboardCard]
    var spacing: CGFloat = DesignSystem.Spaces.one
    /// The list of the view the cards are in, from the view on. `nil` when they stay where they are.
    var list: DashboardConfigPath?

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(cards) { card in
                if card.visibility.isEmpty {
                    drawn(card)
                } else {
                    DashboardConditional(conditions: card.visibility, states: context.states) {
                        drawn(card)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func drawn(_ card: HADashboardCard) -> some View {
        DashboardCardView(card: card)
            .dashboardTapSource(id: "card/\(card.id)")
            .dashboardCardDrag(card, in: list)
    }
}

#Preview {
    DashboardCardColumn(cards: [
        DashboardPreviewFixtures.card(yaml: "type: tile\nentity: light.ceiling"),
        DashboardPreviewFixtures.card(yaml: "type: entity\nentity: sensor.temperature"),
    ])
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
