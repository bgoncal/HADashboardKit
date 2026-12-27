#if os(watchOS)
import SwiftUI

/// Keeps the entities a view is about up to date for as long as it is on screen, see
/// ``WatchDashboardEntityUpdates``.
struct WatchDashboardEntityUpdatesModifier: ViewModifier {
    @Environment(\.watchDashboardEntityUpdates) private var updates
    /// What was started and has yet to be stopped.
    @State private var started: [String] = []
    let entityIds: [String]

    func body(content: Content) -> some View {
        content
            .onAppear {
                start(entityIds)
            }
            .onDisappear {
                start([])
            }
            .onChange(of: entityIds) { newValue in
                start(newValue)
            }
    }

    private func start(_ entityIds: [String]) {
        guard entityIds != started else {
            return
        }
        let previous = started
        started = entityIds
        // In this order, so that an entity in both is never without.
        updates.start(entityIds)
        updates.stop(previous)
    }
}

extension View {
    /// Keeps these entities up to date while the view is on screen.
    func updatesEntities(_ entityIds: [String?]) -> some View {
        modifier(WatchDashboardEntityUpdatesModifier(entityIds: entityIds.compactMap { $0 }.filter { !$0.isEmpty }))
    }
}
#endif
