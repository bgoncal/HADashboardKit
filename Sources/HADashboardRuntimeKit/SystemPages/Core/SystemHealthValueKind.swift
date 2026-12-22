import Foundation

/// What kind of value a system health check answers with when it is not a plain one (`type` of
/// `SystemCheckValueObject`).
public enum SystemHealthValueKind: String, CaseIterable, Sendable {
    case date
    case failed
    case pending
    case unknown
}
