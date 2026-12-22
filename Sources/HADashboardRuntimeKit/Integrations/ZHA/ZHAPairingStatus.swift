import Foundation

/// How far a device that is joining is (`pairing_status`), in the order it goes through them.
public enum ZHAPairingStatus: String, CaseIterable, Sendable {
    case paired = "PAIRED"
    case interviewComplete = "INTERVIEW_COMPLETE"
    case configured = "CONFIGURED"
    case initialized = "INITIALIZED"
    /// A status this version does not know.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// Whether the device is still being set up (`INCOMPLETE_PAIRING_STATUSES`).
    public var isIncomplete: Bool {
        switch self {
        case .paired, .interviewComplete, .configured: true
        case .initialized, .unknown: false
        }
    }
}
