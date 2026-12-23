import HADashboardKit

/// The kinds of value a configuration holds, by the names an error gives them.
public enum DashboardConfigValueKind: String, CaseIterable, Sendable {
    case string
    case number
    case boolean
    case array
    case object
    case null

    public init(_ value: HADashboardValue) {
        switch value {
        case .null: self = .null
        case .bool: self = .boolean
        case .number: self = .number
        case .string: self = .string
        case .array: self = .array
        case .object: self = .object
        }
    }
}
