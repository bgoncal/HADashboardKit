import Foundation

/// How a Matter node is connected (`NetworkType`).
public enum MatterNetworkType: String, CaseIterable, Sendable {
    case thread
    case wifi
    case ethernet
    /// What the server says when it does not know, and what any other word is read as.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
