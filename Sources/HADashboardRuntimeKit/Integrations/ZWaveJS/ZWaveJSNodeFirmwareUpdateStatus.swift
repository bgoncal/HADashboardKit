import Foundation

/// How a firmware update of a device ended (`NodeFirmwareUpdateStatus`).
public enum ZWaveJSNodeFirmwareUpdateStatus: Int, CaseIterable, Sendable {
    case errorTimeout = -1
    case errorChecksum = 0
    case errorTransmissionFailed = 1
    case errorInvalidManufacturerID = 2
    case errorInvalidFirmwareID = 3
    case errorInvalidFirmwareTarget = 4
    case errorInvalidHeaderInformation = 5
    case errorInvalidHeaderFormat = 6
    case errorInsufficientMemory = 7
    case errorInvalidHardwareVersion = 8
    case okWaitingForActivation = 253
    case okNoRestart = 254
    case okRestartPending = 255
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

    /// The name the frontend's translations know the status by
    /// (`ui.panel.config.zwave_js.update_firmware.finished_status.<name>`).
    public var name: String {
        switch self {
        case .errorTimeout: "Error_Timeout"
        case .errorChecksum: "Error_Checksum"
        case .errorTransmissionFailed: "Error_TransmissionFailed"
        case .errorInvalidManufacturerID: "Error_InvalidManufacturerID"
        case .errorInvalidFirmwareID: "Error_InvalidFirmwareID"
        case .errorInvalidFirmwareTarget: "Error_InvalidFirmwareTarget"
        case .errorInvalidHeaderInformation: "Error_InvalidHeaderInformation"
        case .errorInvalidHeaderFormat: "Error_InvalidHeaderFormat"
        case .errorInsufficientMemory: "Error_InsufficientMemory"
        case .errorInvalidHardwareVersion: "Error_InvalidHardwareVersion"
        case .okWaitingForActivation: "OK_WaitingForActivation"
        case .okNoRestart: "OK_NoRestart"
        case .okRestartPending: "OK_RestartPending"
        case .unknown: "Unknown"
        }
    }
}
