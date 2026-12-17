import Foundation

/// What a `light-color` feature's slider sets: the frontend's `LIGHT_COLOR_CONTROLS`.
public enum HADashboardLightColorControl: String, Equatable, Sendable, CaseIterable {
    case hue
    case saturation
    case hueSaturation = "hue_saturation"
    /// A value this version of the package does not know.
    case unknown
}
