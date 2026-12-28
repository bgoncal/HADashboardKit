import SwiftUI

/// A masonry view: its cards flowed into as many columns as fit, by the frontend's rules.
struct DashboardMasonryView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    let view: HADashboardView
    let width: CGFloat
    @StateObject private var drag = DashboardCardDrag()

    var body: some View {
        let cards = view.cards.filter { !$0.isDisabled }
        let count = HADashboardMasonry.columnCount(width: width, cardCount: cards.count)
        let columns = HADashboardMasonry.columns(
            sizes: cards.map { $0.masonrySize(needsKeypad: needsKeypad) },
            count: count
        )
        let metrics = HADashboardMasonryMetrics(
            palette: palette ?? HAThemeStore.current,
            isDark: colorScheme == .dark,
            width: width
        )
        let arrangement = DashboardCardArrangement(Dictionary(uniqueKeysWithValues: columns.enumerated().map { index, column in
            (
                DashboardCardCollection(list: ["cards"], column: index),
                column.map { DashboardReorderableCard(cards[$0], scope: "card") }
            )
        }))
        VStack(spacing: DesignSystem.Spaces.one) {
            DashboardViewHeaderView(view: view)
            HStack(alignment: .top, spacing: metrics.columnSpacing) {
                ForEach(columns.indices, id: \.self) { index in
                    let collection = DashboardCardCollection(list: ["cards"], column: index)
                    DashboardCardColumn(
                        cards: (drag.preview ?? arrangement).cards[collection] ?? [],
                        spacing: metrics.cardSpacing,
                        collection: collection,
                        drag: drag
                    )
                        .frame(maxWidth: metrics.maximumColumnWidth)
                }
            }
        }
        .modifier(DashboardCardReorderModifier(arrangement: arrangement, drag: drag))
        .environment(\.dashboardViewColumns, count)
        .padding(EdgeInsets(
            top: metrics.top,
            leading: metrics.leading,
            bottom: metrics.bottom,
            trailing: metrics.trailing
        ))
        .frame(maxWidth: .infinity)
    }

    /// An alarm that is not known yet counts as one with a keypad, as in the frontend.
    private func needsKeypad(_ entityId: String) -> Bool {
        guard let entity = context.states.entity(entityId) else { return true }
        return DashboardEntityAttributes(entity).string("code_format") == AlarmPanelRules.numberCodeFormat
    }
}

#Preview {
    GeometryReader { proxy in
        ScrollView {
            DashboardMasonryView(view: DashboardPreviewFixtures.overview, width: proxy.size.width)
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
