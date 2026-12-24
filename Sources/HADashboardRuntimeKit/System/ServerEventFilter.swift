import Foundation

/// The events tool's filter, as `event-subscribe-card` reads it: an event passes when the text is
/// found, in this very case, in one of its keys or values, at any depth.
public struct ServerEventFilter: Equatable, Sendable {
    public let text: String

    public init(_ text: String) {
        self.text = text
    }

    /// Whether the event is kept; an empty filter keeps them all.
    public func matches(_ event: HADashboardValue) -> Bool {
        text.isEmpty || isFound(in: event)
    }

    private func isFound(in value: HADashboardValue) -> Bool {
        switch value {
        case .null:
            "null".contains(text)
        case let .bool(value):
            (value ? "true" : "false").contains(text)
        case .number, .string:
            value.stringValue?.contains(text) == true
        case let .array(items):
            // The positions count as keys, as they do for the web.
            items.enumerated().contains { "\($0.offset)".contains(text) || isFound(in: $0.element) }
        case let .object(object):
            object.contains { $0.key.contains(text) || isFound(in: $0.value) }
        }
    }
}
