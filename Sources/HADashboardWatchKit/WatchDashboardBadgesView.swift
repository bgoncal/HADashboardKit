#if os(watchOS)
import HADashboardKit
import SwiftUI

/// The badges at the top of a view, in a row that scrolls sideways when it is longer than the screen.
struct WatchDashboardBadgesView: View {
    @EnvironmentObject private var context: DashboardContext
    let badges: [HADashboardBadge]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(badges) { badge in
                    if case let .entity(entity) = badge.content {
                        if badge.visibility.isEmpty {
                            reading(entity)
                        } else {
                            WatchDashboardConditional(conditions: badge.visibility, states: context.states) {
                                reading(entity)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }

    private func reading(_ badge: HADashboardEntityBadge) -> some View {
        WatchReadingView(
            entityId: badge.entity,
            content: badge.content,
            icon: badge.showsIcon ? .some(badge.icon) : nil,
            entity: context.states.observable(for: badge.entity)
        )
    }
}

#Preview {
    WatchDashboardBadgesView(badges: WatchDashboardPreviewFixtures.view.badges)
        .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
