import SwiftUI

/// Lets a card of a view be held and dragged onto another, whose place it takes.
struct DashboardCardDragModifier: ViewModifier {
    private static let targetedOpacity = 0.5

    @Environment(\.dashboardCardMover) private var mover
    @State private var isTargeted = false

    let card: HADashboardCard
    /// The list the card is in, from its view on. `nil` for a card that stays where it is.
    let list: DashboardConfigPath?

    func body(content: Content) -> some View {
        if let mover, let place = mover.place(of: card, in: list) {
            draggable(content, mover: mover, place: place)
                .dropDestination(for: String.self) { dropped, _ in
                    mover.drop(dropped, on: place)
                } isTargeted: { isTargeted in
                    self.isTargeted = isTargeted
                }
                .opacity(isTargeted ? Self.targetedOpacity : 1)
        } else {
            content
        }
    }

    /// A card whose configuration says what a hold does keeps the hold for that. It still makes room
    /// for the others.
    @ViewBuilder
    private func draggable(
        _ content: Content,
        mover: DashboardCardMover,
        place: DashboardConfigPath
    ) -> some View {
        if card.raw["hold_action"] == nil {
            content.draggable(mover.payload(for: place))
        } else {
            content
        }
    }
}

extension View {
    /// Lets the card be dragged to the place of another in its view, where the user may edit it.
    func dashboardCardDrag(_ card: HADashboardCard, in list: DashboardConfigPath?) -> some View {
        modifier(DashboardCardDragModifier(card: card, list: list))
    }
}
