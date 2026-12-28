/// Does the card moves of a dashboard one after the other.
///
/// A dashboard is saved as a whole. Of two moves that read it at the same time, the last one saved
/// would undo the other, so each only begins once the one before it is stored and drawn.
///
/// The app keeps one for as long as it shows dashboards: a ``DashboardCardMover`` is made again each
/// time the dashboard is drawn.
@MainActor
public final class DashboardCardMoveQueue {
    /// The last move of each dashboard, by its address.
    private var last: [String?: Task<Void, Never>] = [:]

    public init() {}

    /// Does a move once those of the same dashboard before it are done.
    @discardableResult
    func add(urlPath: String?, _ move: @escaping @MainActor () async -> Void) -> Task<Void, Never> {
        let previous = last[urlPath]
        let task = Task {
            await previous?.value
            await move()
        }
        last[urlPath] = task
        return task
    }
}
