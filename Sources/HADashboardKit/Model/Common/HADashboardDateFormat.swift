import Foundation

/// How a clock or a date card writes the date: a ready-made way of writing it, or its pieces
/// in the order they are shown. The frontend's `ClockCardDateFormat`.
public enum HADashboardDateFormat: Equatable, Sendable {
    case preset(HADashboardDatePreset)
    case parts([HADashboardDatePart])

    init?(value: HADashboardValue?) {
        guard let value else {
            return nil
        }
        if let name = value.stringValue {
            self = .preset(HADashboardDatePreset(rawValue: name) ?? .unknown)
        } else if let parts = value.arrayValue {
            self = .parts(parts.compactMap(\.stringValue).map { HADashboardDatePart(rawValue: $0) ?? .unknown })
        } else {
            return nil
        }
    }
}
