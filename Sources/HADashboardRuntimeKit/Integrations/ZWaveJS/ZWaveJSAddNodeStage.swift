import Foundation

/// A step of the dialog that adds a Z-Wave device (`ZWaveJSAddNodeStage`).
public enum ZWaveJSAddNodeStage: String, CaseIterable, Sendable {
    case loading
    case qrScan = "qr_scan"
    case selectMethod = "select_method"
    case selectOtherMethod = "select_other_method"
    case qrCodeInput = "qr_code_input"
    case searchDevices = "search_devices"
    case searchSmartStartDevice = "search_smart_start_device"
    case searchS2Device = "search_s2_device"
    case chooseSecurityStrategy = "choose_security_strategy"
    case configureDevice = "configure_device"
    case interviewing
    case failed
    case timedOut = "timed_out"
    case addedInsecure = "added_insecure"
    case validateDSKEnterPIN = "validate_dsk_enter_pin"
    case grantSecurityClasses = "grant_security_classes"
    case waitingForDevice = "waiting_for_device"
    case renameDevice = "rename_device"

    /// The steps whose bar goes back a step (`backButtonStages`).
    public static let backButtonStages: [ZWaveJSAddNodeStage] = [
        .qrScan, .selectOtherMethod, .qrCodeInput, .chooseSecurityStrategy, .configureDevice,
    ]

    /// The steps whose bar closes the dialog (`closeButtonStages`).
    public static let closeButtonStages: [ZWaveJSAddNodeStage] = [
        .selectMethod, .searchDevices, .searchSmartStartDevice, .searchS2Device, .failed, .interviewing,
        .validateDSKEnterPIN, .addedInsecure, .grantSecurityClasses, .renameDevice,
    ]

    /// Whether the dialog cannot be left by accident at this step (`_shouldPreventClose`).
    public var preventsClose: Bool {
        switch self {
        case .loading, .qrScan, .qrCodeInput, .searchSmartStartDevice, .searchS2Device, .chooseSecurityStrategy,
             .configureDevice, .interviewing, .validateDSKEnterPIN, .grantSecurityClasses, .waitingForDevice:
            true
        default:
            false
        }
    }

    /// The key of the step's title under `ui.panel.config.zwave_js.add_node` (`_headerText`).
    public var titleKey: String {
        switch self {
        case .qrScan: "qr.scan_code"
        case .qrCodeInput: "qr.manual.title"
        case .selectOtherMethod: "qr.other_add_options"
        case .searchDevices: "searching_devices"
        case .searchSmartStartDevice: "specific_device.title"
        case .chooseSecurityStrategy: "security_options"
        case .validateDSKEnterPIN: "validate_dsk_pin.title"
        case .configureDevice, .renameDevice: "configure_device.title"
        case .addedInsecure: "added_insecure.title"
        case .grantSecurityClasses: "grant_security_classes.title"
        case .failed: "add_device_failed"
        default: "title"
        }
    }
}
