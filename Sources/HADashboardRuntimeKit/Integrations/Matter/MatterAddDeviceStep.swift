import Foundation

/// A step of the add Matter device dialog (`MatterAddDeviceStep`).
public enum MatterAddDeviceStep: String, CaseIterable, Sendable {
    case main
    case new
    case existing
    case googleHome = "google_home"
    case googleHomeFallback = "google_home_fallback"
    case appleHome = "apple_home"
    case generic
    case commissioning
    case deviceAdded = "device_added"

    /// The step the back button leads to (`BACK_STEP`); `nil` where there is none.
    public var back: MatterAddDeviceStep? {
        switch self {
        case .main, .commissioning, .deviceAdded: nil
        case .new, .existing: .main
        case .googleHome, .appleHome, .generic: .existing
        case .googleHomeFallback: .googleHome
        }
    }

    /// Whether the step takes a setup code and offers to add the device with it.
    public var takesCode: Bool {
        self == .appleHome || self == .googleHomeFallback || self == .generic
    }
}
