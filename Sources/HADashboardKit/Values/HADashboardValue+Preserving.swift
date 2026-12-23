import Foundation

public extension HADashboardValue {
    /// Reads a value as it is, with the keys of an object whose value is null, for a configuration
    /// that is edited and written back whole. ``init(any:)`` leaves those keys out, which a
    /// configuration that is only read treats alike, but a card this package does not know can mean
    /// something by them.
    init(preserving value: Any?) {
        switch value {
        case let value as HADashboardValue:
            self = value
        case let value as [Any?]:
            self = .array(value.map { HADashboardValue(preserving: $0) })
        case let value as [String: Any?]:
            self = .object(value.mapValues { HADashboardValue(preserving: $0) })
        case let value as [AnyHashable: Any?]:
            var object: [String: HADashboardValue] = [:]
            for (key, item) in value {
                object[String(describing: key.base)] = HADashboardValue(preserving: item)
            }
            self = .object(object)
        default:
            self = HADashboardValue(any: value)
        }
    }
}
