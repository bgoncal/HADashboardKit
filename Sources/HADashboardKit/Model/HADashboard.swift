import Foundation

/// A dashboard: the frontend's `LovelaceConfig`.
public struct HADashboard: Equatable, Sendable {
    public let title: String?
    /// What is behind every view that has no background of its own.
    public let background: HADashboardBackground?
    public let views: [HADashboardView]
    /// Set when the dashboard is generated rather than written: its views come from a strategy.
    public let strategy: HADashboardStrategyReference?

    public init(
        title: String? = nil,
        background: HADashboardBackground? = nil,
        views: [HADashboardView],
        strategy: HADashboardStrategyReference? = nil
    ) {
        self.title = title
        self.background = background
        self.views = views
        self.strategy = strategy
    }

    init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.background = HADashboardBackground(value: value["background"])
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
