import Foundation

/// What a template rendered to, as the frontend's template editor names it.
public enum DashboardTemplateResultType: String, CaseIterable, Equatable, Sendable {
    case string
    case number
    case boolean
    case list
    case dict
    /// Nothing: a template that renders to `None`.
    case unknown

    public init(of result: HADashboardValue) {
        self = switch result {
        case .null: .unknown
        case .bool: .boolean
        case .number: .number
        case .string: .string
        case .array: .list
        case .object: .dict
        }
    }
}
