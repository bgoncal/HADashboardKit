import Foundation
import HADashboardUIKit

public extension DashboardCardMover {
    /// Lets the cards of a view of a dashboard the server keeps be dragged to each other's places.
    ///
    /// - Parameters:
    ///   - host: Reads the dashboard's configuration afresh and saves it.
    ///   - urlPath: The dashboard's address, `nil` for the overview.
    ///   - viewIndex: The view's place in the dashboard's configuration.
    ///   - drawn: The configuration on the screen, as the server keeps it: what a strategy makes of it
    ///     is not in it, and does not move.
    ///   - queue: Keeps moves that overlap from undoing each other. It outlives the mover.
    ///   - onFinish: Called after a drop, with whether the server has the card in its new place. The
    ///     dashboard is then to be read again: either way, what is on the screen may be old. The next
    ///     move waits for it.
    @MainActor
    init<Host: DashboardEditorHost>(
        host: Host,
        urlPath: String?,
        viewIndex: Int,
        drawn: HADashboardValue,
        queue: DashboardCardMoveQueue,
        onFinish: @escaping @MainActor (Bool) async -> Void
    ) {
        self.init(
            viewIndex: viewIndex,
            token: { Self.token(urlPath: urlPath, drawn: drawn) },
            canMove: { DashboardCardMove.isCard(at: $0, in: drawn) },
            move: { move in
                queue.add(urlPath: urlPath) {
                    let store = DashboardEditorServerStore(host: host, urlPath: urlPath)
                    await onFinish(move.save(to: store, drawn: drawn))
                }
            }
        )
    }

    /// Tells the drawing a drag began on from one of another dashboard, or of the same one after it
    /// changed: places are counted, so a card's place then belongs to another card.
    private static func token(urlPath: String?, drawn: HADashboardValue) -> String {
        let text = try? JSONSerialization.data(
            withJSONObject: drawn.anyValue,
            options: [.sortedKeys, .fragmentsAllowed]
        )
        return "\(urlPath ?? "")#\(text.hashValue)"
    }
}
