#if os(tvOS)
import SwiftUI

/// One view of a dashboard on a television: its sections one under the other, each the whole width
/// of the screen, so that the remote goes down through the sections and sideways through their cards.
///
/// Whoever shows it hands over the ``DashboardContext`` as an environment object, and carries out
/// what the cards ask of it.
public struct TVDashboardView<Header: View>: View {
    @EnvironmentObject private var context: DashboardContext

    private let view: HADashboardView
    private let title: String?
    private let theme: ResolvedTheme
    private let header: Header

    /// - Parameters:
    ///   - title: what to call the page at its top. `nil` for one that needs no name.
    ///   - theme: the theme the app is drawn in, which the view's own replaces.
    ///   - header: what goes above the dashboard and scrolls away with it.
    public init(
        view: HADashboardView,
        title: String? = nil,
        theme: ResolvedTheme,
        @ViewBuilder header: () -> Header = { EmptyView() }
    ) {
        self.view = view
        self.title = title
        self.theme = theme
        self.header = header()
    }

    public var body: some View {
        ScrollView {
            // Not lazy: a lazy stack guesses the height of what it has not drawn, and the page then
            // moves under the focus as the guesses are put right.
            VStack(alignment: .leading, spacing: TVDashboardMetrics.sectionSpacing) {
                header
                if let title {
                    TVCardText(text: title)
                        .font(.system(size: 57, weight: .bold))
                }
                if let header = view.header?.card {
                    TVDashboardCardView(card: header)
                }
                if !badges.isEmpty {
                    TVDashboardBadgesView(badges: badges)
                }
                ForEach(sections) { section in
                    TVDashboardSectionView(section: section)
                }
                if !view.cards.isEmpty {
                    TVDashboardCardsView(cards: view.cards)
                }
            }
            .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
            .padding(.vertical, TVDashboardMetrics.verticalMargin)
        }
        // The focused card grows and casts a shadow past the edges of the page.
        .scrollClipDisabled()
        .background { TVDashboardBackground() }
        .dashboardTheme(named: view.theme)
        .environment(\.dashboardTheme, theme)
    }

    private var badges: [HADashboardBadge] {
        view.badges.filter { !$0.isDisabled }
    }

    /// The sections, with those of the sidebar after them. One hidden by a condition is settled when
    /// the view is laid out, as in the iOS renderer.
    private var sections: [HADashboardSection] {
        let conditions = context.conditionContext(viewColumns: TVDashboardMetrics.viewColumns)
        let sidebar = view.sidebar.flatMap { $0.visibility.areMet(in: conditions) ? $0.sections : nil } ?? []
        return (view.sections + sidebar).filter { section in
            !section.isDisabled && section.visibility.areMet(in: conditions) && section.hasCardsOnTV
        }
    }
}

#Preview {
    TVDashboardView(view: TVDashboardPreviewFixtures.view, theme: .dark)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
