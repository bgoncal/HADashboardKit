#if os(tvOS)
import SwiftUI

/// A list of cards on the grid.
struct TVDashboardCardsView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvShowsCustomCards) private var showsCustomCards

    let cards: [HADashboardCard]

    var body: some View {
        TVDashboardGrid {
            ForEach(cards.filter { !$0.isDisabled && $0.isOnTV(showsCustomCards: showsCustomCards) }) { card in
                if card.visibility.isEmpty {
                    cell(card)
                } else {
                    TVDashboardConditional(conditions: card.visibility, states: context.states) {
                        cell(card)
                    }
                }
            }
        }
        // Without it, going down from the end of a short row finds nothing right below and stays.
        .focusSection()
    }

    private func cell(_ card: HADashboardCard) -> some View {
        TVDashboardCardView(card: card)
            .frame(minHeight: card.tvRows.map(TVDashboardMetrics.height(rows:)))
            .layoutValue(key: TVDashboardGrid.Span.self, value: card.tvColumns)
    }
}

#Preview {
    TVDashboardCardsView(cards: TVDashboardPreviewFixtures.view.sections[0].cards)
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
