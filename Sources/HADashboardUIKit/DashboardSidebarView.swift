import SwiftUI

/// A sidebar view: a wide column, and a narrow one beside it for the cards placed there. A narrow
/// screen has them all in one column, in the order they were written.
struct DashboardSidebarView: View {
    /// The frontend's `hui-sidebar-view`, less the margins around its cards.
    private static let twoColumnsWidth: CGFloat = 760
    private static let maximumMainWidth: CGFloat = 1612
    private static let sidebarWidth: CGFloat = 372

    let view: HADashboardView
    let width: CGFloat

    var body: some View {
        let cards = view.cards.filter { !$0.isDisabled }
        let hasSidebar = width >= Self.twoColumnsWidth
        VStack(spacing: DesignSystem.Spaces.one) {
            DashboardViewHeaderView(view: view)
            if hasSidebar {
                HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
                    DashboardCardColumn(cards: cards.filter { !Self.isInSidebar($0) }, list: ["cards"])
                        .frame(maxWidth: Self.maximumMainWidth)
                    DashboardCardColumn(cards: cards.filter(Self.isInSidebar), list: ["cards"])
                        .frame(width: Self.sidebarWidth)
                }
            } else {
                DashboardCardColumn(cards: cards, list: ["cards"])
            }
        }
        .environment(\.dashboardViewColumns, hasSidebar ? 2 : 1)
        .padding(DesignSystem.Spaces.one)
        .frame(maxWidth: .infinity)
    }

    private static func isInSidebar(_ card: HADashboardCard) -> Bool {
        card.viewLayout?["position"]?.stringValue == "sidebar"
    }
}

#Preview {
    GeometryReader { proxy in
        ScrollView {
            DashboardSidebarView(view: DashboardPreviewFixtures.overview, width: proxy.size.width)
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
