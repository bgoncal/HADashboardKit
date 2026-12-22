import Foundation

/// What a system health check says (`SystemCheckValue`): a plain value, a date, that it is still
/// being checked, or that the check failed.
public enum SystemHealthValue: Equatable, Sendable {
    case text(String)
    case date(Date)
    case pending
    /// Why the check failed, and an address that says more when the integration gives one.
    case failed(error: String, moreInfo: String?)

    public init(value: HADashboardValue) {
        switch value {
        case .object:
            switch SystemHealthValueKind(rawValue: value["type"]?.stringValue ?? "") ?? .unknown {
            case .pending:
                self = .pending
            case .failed:
                self = .failed(
                    error: value["error"]?.stringValue ?? "",
                    moreInfo: value["more_info"]?.stringValue
                )
            case .date:
                let text = value["value"]?.stringValue ?? ""
                self = Self.date(from: text).map(SystemHealthValue.date) ?? .text(text)
            case .unknown:
                self = .text("")
            }
        case let .bool(flag):
            // As JavaScript writes a boolean.
            self = .text(flag ? "true" : "false")
        case .null:
            self = .text("")
        default:
            self = .text(value.stringValue ?? "")
        }
    }

    private static func date(from text: String) -> Date? {
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return withFraction.date(from: text) ?? ISO8601DateFormatter().date(from: text)
    }

    /// The value as the copied report writes it (`_copyInfo`); a date is written by `formatDate`.
    public func reportText(formatDate: (Date) -> String) -> String {
        switch self {
        case let .text(text): text
        case let .date(date): formatDate(date)
        case .pending: "pending"
        case let .failed(error, _): "failed to load: \(error)"
        }
    }
}
