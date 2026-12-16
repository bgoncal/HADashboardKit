import Foundation

/// A `strategy:` entry of a dashboard, view or section: which strategy generates it, and with what.
public struct HADashboardStrategyReference: Equatable, Sendable {
    /// The strategy's `type`, for example `home` or `home-area`.
    public let type: String
    /// The whole `strategy:` mapping, `type` included, which is what a strategy is handed.
    public let options: HADashboardValue

    public init(type: String, options: HADashboardValue) {
        self.type = type
        self.options = options
    }

    init?(value: HADashboardValue?) {
        guard let value, let type = value["type"]?.stringValue else {
            return nil
        }
        self.init(type: type, options: value)
    }
}
