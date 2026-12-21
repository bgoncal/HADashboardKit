import Foundation

/// How a select selector shows its options: `mode` of the frontend's `SelectSelector`.
public enum HADashboardSelectSelectorMode: String, CaseIterable, Sendable {
    case list
    case dropdown
    case box
    case unknown
}
