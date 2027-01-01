import Foundation

/// What a message of `config_entries/subscribe` says happened to an entry (`ConfigEntryUpdate.type`).
public enum MarketplaceEntryChange: String, CaseIterable, Sendable {
    case added
    case updated
    case removed
    /// How the entry is as the subscription starts, which the server sends without a type.
    case current
    /// One the server added after this was written.
    case unknown

    public init(_ value: String?) {
        guard let value else {
            self = .current
            return
        }
        self = Self(rawValue: value) ?? .unknown
    }
}
