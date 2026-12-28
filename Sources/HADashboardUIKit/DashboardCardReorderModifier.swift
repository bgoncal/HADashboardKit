import SwiftUI
import UniformTypeIdentifiers

/// Lets the cards of a view be held and dragged between the others, which make room for it as it goes.
struct DashboardCardReorderModifier: ViewModifier {
    static let space = "dashboard-cards"

    @Environment(\.dashboardCardMover) private var mover
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The cards as the configuration has them.
    let arrangement: DashboardCardArrangement
    let drag: DashboardCardDrag

    func body(content: Content) -> some View {
        if let mover {
            content
                .coordinateSpace(name: Self.space)
                .onPreferenceChange(DashboardCardFramesKey.self) { frames in
                    MainActor.assumeIsolated {
                        drag.frames = frames
                    }
                }
                // The gaps between the cards are the view's too.
                .contentShape(.interaction, Rectangle())
                .onDrop(of: [.text], delegate: DashboardCardDropDelegate(
                    drag: drag,
                    arrangement: arrangement,
                    mover: mover,
                    animation: reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85)
                ))
        } else {
            content
        }
    }
}
