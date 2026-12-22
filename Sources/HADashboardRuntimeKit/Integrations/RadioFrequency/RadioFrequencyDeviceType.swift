import Foundation

/// What a radio frequency entity does (`RadioFrequencyDeviceType`).
public enum RadioFrequencyDeviceType: String, CaseIterable, Sendable {
    case transmitter
    case receiver
}
