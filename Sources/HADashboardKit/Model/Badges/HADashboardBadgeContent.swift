import Foundation

/// What a view badge is.
public enum HADashboardBadgeContent: Equatable, Sendable {
    case entity(HADashboardEntityBadge)
    case shortcut(HADashboardShortcutBadge)
    case alert(HADashboardAlertBadge)
    case stateLabel(HADashboardStateLabelBadge)
    case entityFilter(HADashboardEntityFilterBadge)
    case energyTotal(HADashboardEnergyTotalBadge)
    /// What the frontend puts where a badge could not be made, with what went wrong.
    case error(String?)
    /// A badge type with no model, or one whose configuration is missing what it cannot do
    /// without. Its type and configuration are in ``HADashboardBadge/type`` and ``HADashboardBadge/raw``.
    case unknown
}
