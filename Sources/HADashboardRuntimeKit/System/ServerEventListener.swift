import Foundation

/// An event type something in Home Assistant listens to, and how many do (REST
/// `GET /api/events`).
public struct ServerEventListener: Identifiable, Equatable, Sendable {
    public let event: String
    public let listenerCount: Int

    public var id: String {
        event
    }

    public init(event: String, listenerCount: Int) {
        self.event = event
        self.listenerCount = listenerCount
    }

    /// The event types of an answer, by name, as `events-list` sorts them.
    public static func list(from value: HADashboardValue) -> [ServerEventListener] {
        (value.arrayValue ?? [])
            .compactMap { item in
                item["event"]?.stringValue.map {
                    ServerEventListener(event: $0, listenerCount: item["listener_count"]?.doubleValue.map { Int($0) } ?? 0)
                }
            }
            .sorted { $0.event.localizedStandardCompare($1.event) == .orderedAscending }
    }
}
