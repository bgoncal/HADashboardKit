import Foundation

/// A row that casts a dashboard to a Google Cast device: the frontend's `CastConfig`.
public struct HADashboardCastRow: Equatable, Sendable {
    public let name: String?
    public let icon: String?
    /// The view to cast: its path, or its place among the views.
    public let view: String?
    /// The dashboard to cast, by its URL path. `nil` is the one the row is on.
    public let dashboard: String?
    /// Leaves the row out where casting is not possible.
    public let hidesIfUnavailable: Bool?

    init(value: HADashboardValue) {
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.view = value["view"]?.stringValue
        self.dashboard = value["dashboard"]?.stringValue
        self.hidesIfUnavailable = value["hide_if_unavailable"]?.boolValue
    }
}
