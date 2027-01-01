import Foundation

/// What the server tells about the Marketplace (`MarketplaceDispatchEvent`). All but the progress of
/// an installation only say that something changed.
public enum MarketplaceSignal: String, CaseIterable, Sendable {
    case config = "marketplace_config"
    case reload = "marketplace_reload"
    case repository = "marketplace_repository"
    case installProgress = "marketplace_repository_install_progress"
    case stage = "marketplace_stage"
    case status = "marketplace_status"
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(MarketplaceSignal.init(rawValue:)) ?? .unknown
    }
}
