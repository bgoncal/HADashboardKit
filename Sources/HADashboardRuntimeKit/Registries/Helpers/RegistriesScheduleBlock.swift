import Foundation

/// One time block of a schedule's day: when it starts, when it ends, and the extra attributes the
/// schedule's entity shows while it is on. The frontend's `ScheduleBlock`.
public struct RegistriesScheduleBlock: Equatable, Sendable {
    public var from: String
    public var to: String
    public var data: [String: HADashboardValue]?

    public init(from: String, to: String, data: [String: HADashboardValue]? = nil) {
        self.from = from
        self.to = to
        self.data = data
    }

    /// Reads a block as the server lists it. `nil` without a start and an end.
    public init?(_ value: HADashboardValue) {
        guard let from = value["from"]?.stringValue, let to = value["to"]?.stringValue else {
            return nil
        }
        self.init(from: from, to: to, data: value["data"]?.objectValue)
    }

    /// The block as it is sent: `{from, to}`, with `data` when it has any.
    public var value: HADashboardValue {
        var value: [String: HADashboardValue] = ["from": .string(from), "to": .string(to)]
        value["data"] = data.map(HADashboardValue.object)
        return .object(value)
    }

    /// The block with its times as `HH:MM`, an end at midnight as `24:00`: `normalizeScheduleBlock`.
    public var normalized: RegistriesScheduleBlock {
        RegistriesScheduleBlock(
            from: RegistriesScheduleTime.normalized(from),
            to: RegistriesScheduleTime.normalized(to, isEnd: true),
            data: data
        )
    }

    /// Minutes since midnight the block starts at.
    public var start: Double {
        RegistriesScheduleTime.minutes(from)
    }

    /// Minutes since midnight the block ends at.
    public var end: Double {
        RegistriesScheduleTime.minutes(to)
    }

    /// Whether a value can be a block's additional data: a mapping whose values are texts, numbers
    /// or booleans, all the server takes (`isScheduleBlockData`).
    public static func isData(_ value: HADashboardValue) -> Bool {
        guard let object = value.objectValue else {
            return false
        }
        return object.values.allSatisfy { item in
            switch item {
            case .string, .bool: true
            case let .number(number): number.isFinite
            case .null, .array, .object: false
            }
        }
    }
}
