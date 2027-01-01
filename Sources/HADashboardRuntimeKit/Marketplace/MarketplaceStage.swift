import Foundation

/// How far the Marketplace got since the server started (`MarketplaceInfo.stage`).
public enum MarketplaceStage: String, CaseIterable, Sendable {
    case startup
    case waiting
    case running
    case setup
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceStage.init(rawValue:)) ?? .unknown
    }
}
