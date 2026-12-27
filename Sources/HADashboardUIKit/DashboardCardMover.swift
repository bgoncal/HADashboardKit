import SwiftUI

/// Lets the cards of a view be dragged to each other's places. The app sets it, with
/// ``SwiftUI/EnvironmentValues/dashboardCardMover``, where the user may edit the dashboard.
public struct DashboardCardMover {
    private let viewIndex: Int
    private let token: () -> String
    private let canMove: (DashboardConfigPath) -> Bool
    private let move: @MainActor (DashboardCardMove) -> Void

    /// - Parameters:
    ///   - viewIndex: The view's place in the dashboard's configuration.
    ///   - token: Tells the dashboard, as it is drawn now, apart from any other. A card dragged from
    ///     another one, or before this one changed, is not taken.
    ///   - canMove: Whether what is at a place is a card of the configuration.
    ///   - move: Called when a card is dropped on another.
    public init(
        viewIndex: Int,
        token: @escaping () -> String,
        canMove: @escaping (DashboardConfigPath) -> Bool,
        move: @escaping @MainActor (DashboardCardMove) -> Void
    ) {
        self.viewIndex = viewIndex
        self.token = token
        self.canMove = canMove
        self.move = move
    }

    /// Where a card is in the configuration, when it can be moved.
    ///
    /// - Parameter list: The list the card is in, from its view on.
    func place(of card: HADashboardCard, in list: DashboardConfigPath?) -> DashboardConfigPath? {
        guard let list, let index = card.configIndex else {
            return nil
        }
        let path = DashboardConfigPath.view(viewIndex).appending(list).appending(.index(index))
        return canMove(path) ? path : nil
    }

    /// What is dragged when the card at a place is.
    func payload(for place: DashboardConfigPath) -> String {
        DashboardDragPayload(path: place, token: token()).string
    }

    /// Whether what was dropped on the card at a place is another card of the view, which then moves
    /// there.
    @MainActor
    func drop(_ dropped: [String], on place: DashboardConfigPath) -> Bool {
        let token = token()
        guard let source = dropped.lazy.compactMap({ DashboardDragPayload(string: $0, token: token)?.path }).first,
              source != place, source.itemKind == .card, source.viewIndex == viewIndex else {
            return false
        }
        move(DashboardCardMove(from: source, to: place))
        return true
    }
}
