import Foundation

/// A dashboard: the frontend's `LovelaceConfig`.
public struct HADashboard: Equatable, Sendable {
    public let title: String?
    public let views: [HADashboardView]
    /// Set when the dashboard is generated rather than written: its views come from a strategy.
    public let strategy: HADashboardStrategyReference?

    public init(title: String? = nil, views: [HADashboardView], strategy: HADashboardStrategyReference? = nil) {
        self.title = title
        self.views = views
        self.strategy = strategy
    }

    init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.views = (value["views"]?.arrayValue ?? []).enumerated().map { index, view in
            HADashboardView(value: view, index: index)
        }
        self.strategy = HADashboardStrategyReference(value: value["strategy"])
    }

    /// The view at `path`, which is a view's `path` or, for a view without one, its index.
    public func view(atPath path: String) -> HADashboardView? {
        views.first { $0.path == path } ?? Int(path).flatMap { views.indices.contains($0) ? views[$0] : nil }
    }
}
