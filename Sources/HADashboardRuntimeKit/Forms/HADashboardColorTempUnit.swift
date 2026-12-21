import Foundation

/// The unit a colour temperature selector works in: `unit` of the frontend's `ColorTempSelector`.
public enum HADashboardColorTempUnit: String, CaseIterable, Sendable {
    case kelvin
    case mired
    case unknown
}
