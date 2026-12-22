import Foundation

/// How a device is included (`InclusionStrategy`): what the add-device flow sends.
public enum ZWaveJSInclusionStrategy: Int, CaseIterable, Sendable {
    /// Security S2 if supported, S0 where a device needs it, none otherwise: the recommended one.
    case `default` = 0
    /// SmartStart, which requires Security S2.
    case smartStart = 1
    /// No encryption, even if supported.
    case insecure = 2
    /// Security S0, even if a higher one is supported.
    case securityS0 = 3
    /// Security S2.
    case securityS2 = 4
}
