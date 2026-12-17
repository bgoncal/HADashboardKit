import Foundation

/// How an entity that is a moment in time is written: the frontend's `TimestampRenderingFormat`,
/// a card's or a row's `time_format`.
public struct HADashboardTimestampFormat: Equatable, Sendable {
    public let kind: HADashboardTimestampKind
    public let style: HADashboardTimestampStyle?

    public init(kind: HADashboardTimestampKind, style: HADashboardTimestampStyle? = nil) {
        self.kind = kind
        self.style = style
    }

    /// - Parameter value: a format's name, or a mapping with its `type` and `style`.
    init?(value: HADashboardValue?) {
        guard let value else {
            return nil
        }
        if let name = value.stringValue {
            self.init(kind: HADashboardTimestampKind(rawValue: name) ?? .unknown)
            return
        }
        guard let name = value["type"]?.stringValue else {
            return nil
        }
        self.init(
            kind: HADashboardTimestampKind(rawValue: name) ?? .unknown,
            style: value["style"]?.stringValue.map { HADashboardTimestampStyle(rawValue: $0) ?? .unknown }
        )
    }
}
