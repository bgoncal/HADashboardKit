import Foundation

/// What the network health page reports on a device (`FindingKey`).
public enum ZHAHealthFinding: String, CaseIterable, Sendable {
    case offline
    case setupUnfinished = "setup_unfinished"
    case weakSignal = "weak_signal"
    case lowBattery = "low_battery"

    /// The findings that stop a device from working (`NEEDS_ATTENTION`).
    public static let needsAttention: [ZHAHealthFinding] = [.offline, .setupUnfinished]
    /// The findings worth knowing that stop nothing (`WORTH_A_LOOK`).
    public static let worthALook: [ZHAHealthFinding] = [.weakSignal, .lowBattery]
}
