import Foundation

/// A named feature of the Z-Wave stack a controller may support (`ZWaveFeature`).
public enum ZWaveJSFeature: Int, CaseIterable, Sendable {
    /// Available starting with Z-Wave SDK 6.81.
    case smartStart = 0
}
