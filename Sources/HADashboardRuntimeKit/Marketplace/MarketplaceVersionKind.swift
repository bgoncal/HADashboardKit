import Foundation

/// Whether a repository is installed by a release or by a commit (`version_or_commit`).
public enum MarketplaceVersionKind: String, CaseIterable, Sendable {
    case version
    /// It has no releases, so there is no version to choose.
    case commit
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceVersionKind.init(rawValue:)) ?? .unknown
    }
}
