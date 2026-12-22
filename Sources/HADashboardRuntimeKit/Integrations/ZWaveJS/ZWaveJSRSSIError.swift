import Foundation

/// A signal strength that is not one (`RssiError`).
public enum ZWaveJSRSSIError: Int, CaseIterable, Sendable {
    case notAvailable = 127
    case receiverSaturated = 126
    case noSignalDetected = 125
}
