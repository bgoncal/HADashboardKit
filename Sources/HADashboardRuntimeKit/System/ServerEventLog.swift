import Foundation

/// What the events tool has heard: the newest events, numbered in the order they came, and how
/// many the filter left out (`event-subscribe-card`).
public struct ServerEventLog: Equatable, Sendable {
    /// An event that came while listening, numbered from 1.
    public struct Entry: Identifiable, Equatable, Sendable {
        public let id: Int
        public let value: HADashboardValue
    }

    /// `MAX_BUFFERED_EVENTS`: older events are dropped as new ones come.
    public static let maximumCount = 100

    /// Newest first.
    public private(set) var entries: [Entry] = []
    public private(set) var ignoredCount = 0
    private var receivedCount = 0

    public init() {}

    public var isEmpty: Bool {
        entries.isEmpty
    }

    /// Whether events were dropped to make room for newer ones.
    public var hasRolledOver: Bool {
        entries.last.map { $0.id > 1 } ?? false
    }

    public mutating func receive(_ event: HADashboardValue, filter: ServerEventFilter) {
        guard filter.matches(event) else {
            ignoredCount += 1
            return
        }
        receivedCount += 1
        entries.insert(Entry(id: receivedCount, value: event), at: 0)
        if entries.count > Self.maximumCount {
            entries.removeLast(entries.count - Self.maximumCount)
        }
    }

    /// Forgets the events, their numbers and how many were left out.
    public mutating func clear() {
        self = ServerEventLog()
    }
}
