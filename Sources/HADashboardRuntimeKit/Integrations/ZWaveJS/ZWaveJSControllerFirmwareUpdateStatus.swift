import Foundation

/// How a firmware update of the adapter ended (`ControllerFirmwareUpdateStatus`).
public enum ZWaveJSControllerFirmwareUpdateStatus: Int, CaseIterable, Sendable {
    /// An expected response was not received from the controller in time.
    case errorTimeout = 0
    case errorRetryLimitReached = 1
    /// The update was aborted by the bootloader.
    case errorAborted = 2
    case errorNotSupported = 3
    case ok = 255
    /// A value this version does not know.
    case unknown = -100

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The case a value the server sent stands for.
    public init(value: HADashboardValue?) {
        self.init(number: value?.intValue)
    }

    /// The name the frontend's translations know the status by.
    public var name: String {
        switch self {
        case .errorTimeout: "Error_Timeout"
        case .errorRetryLimitReached: "Error_RetryLimitReached"
        case .errorAborted: "Error_Aborted"
        case .errorNotSupported: "Error_NotSupported"
        case .ok: "OK"
        case .unknown: "Unknown"
        }
    }
}
