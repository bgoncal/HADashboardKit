import Foundation

public extension DashboardHistoryPoint {
    /// The states an entity went through from `start` on, oldest first: the one it was in at
    /// `start` begins there, and what came before is left out.
    ///
    /// For a host that answers in whole hours, a card that shows fewer cuts its own stretch out of
    /// the answer, as the frontend's history starts each entity at the window's start.
    static func clipped(_ points: [DashboardHistoryPoint], from start: Date) -> [DashboardHistoryPoint] {
        guard let firstInside = points.firstIndex(where: { $0.date >= start }) else {
            return points.last.map { [DashboardHistoryPoint(date: start, state: $0.state)] } ?? []
        }
        guard firstInside > 0, points[firstInside].date > start else {
            return Array(points[firstInside...])
        }
        return [DashboardHistoryPoint(date: start, state: points[firstInside - 1].state)] + points[firstInside...]
    }
}
