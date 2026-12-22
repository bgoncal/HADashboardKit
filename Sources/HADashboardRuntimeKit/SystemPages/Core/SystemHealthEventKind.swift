import Foundation

/// What a message of the system health subscription is (`type` of `SystemHealthEvent`):
/// everything known at once, one check that ended, or that there is no more.
public enum SystemHealthEventKind: String, CaseIterable, Sendable {
    case initial
    case update
    case finish
    case unknown
}
