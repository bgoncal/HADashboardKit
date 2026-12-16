import Foundation

/// What a heading badge is.
public enum HADashboardHeadingBadgeContent: Equatable, Sendable {
    case button(HADashboardHeadingButtonBadge)
    case entity(HADashboardHeadingEntityBadge)
    /// A badge type with no model, or one whose configuration is missing what it cannot do
    /// without. Its type and configuration are in ``HADashboardHeadingBadge/type`` and
    /// ``HADashboardHeadingBadge/raw``.
    case unknown
}
