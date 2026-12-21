import Foundation

/// How a number selector asks for its number: `mode` of the frontend's `NumberSelector`.
public enum HADashboardNumberSelectorMode: String, CaseIterable, Sendable {
    case box
    case slider
    case unknown
}
