import Foundation

/// The dialog that adds a Z-Wave device, as the frontend's `dialog-zwave_js-add-node` goes through
/// it: where it is, what the inclusion said so far, and what each message of the
/// `zwave_js/add_node` subscription changes. Whoever draws the dialog sends what the flow asks
/// for (``Effect``) and opens and closes the subscription.
public struct ZWaveJSAddNodeFlow: Equatable, Sendable {
    /// What the flow asks whoever drives it to do.
    public enum Effect: Equatable, Sendable {
        /// Grant the security classes the device asked for, without asking the user: what the
        /// frontend does when no security strategy was chosen.
        case grantSecurityClasses([ZWaveJSSecurityClass], clientSideAuth: Bool?)
        /// Close the subscription, which also stops the inclusion (``ZWaveJSAddNodeFlow/stopRequests(entryId:)``).
        case unsubscribe
        /// The search is no longer waited on: drop the timeout.
        case cancelTimeout
    }

    public private(set) var stage: ZWaveJSAddNodeStage = .loading
    /// Whether the controller supports SmartStart, which is what offers the QR code's ways.
    public var supportsSmartStart = false
    /// Whether the app can scan a QR code (`hasBarCodeScanner`).
    public var hasScanner = false
    public var inclusionStrategy: ZWaveJSInclusionStrategy?
    /// The device's key as the controller read it, with the digits the user types left out.
    public private(set) var dsk: String?
    public var error: String?
    public private(set) var lowSecurity = false
    public private(set) var lowSecurityReason: Int?
    /// How far the interview is, in percent; `nil` until the server says.
    public private(set) var interviewProgress: Double?
    /// The device once the registry has it.
    public private(set) var deviceId: String?
    public var deviceName = ""
    /// What a SmartStart QR code said of the device, as the server parsed it.
    public var provisioningInfo: HADashboardValue?
    /// The security classes the device asked for.
    public private(set) var requestedSecurityClasses: [ZWaveJSSecurityClass] = []
    /// The security classes ticked, sent when the user submits.
    public var selectedSecurityClasses: [ZWaveJSSecurityClass] = []

    /// How long a search goes on before it fails, in minutes (`INCLUSION_TIMEOUT_MINUTES`).
    public static let timeoutMinutes = 5
    /// The length a QR code has at least (`MINIMUM_QR_STRING_LENGTH`).
    public static let minimumQRCodeLength = 52

    public init(supportsSmartStart: Bool = false, hasScanner: Bool = false) {
        self.supportsSmartStart = supportsSmartStart
        self.hasScanner = hasScanner
    }

    /// `_validateQrCode`: long enough, and starting with `90`.
    public static func isValidQRCode(_ code: String) -> Bool {
        code.count >= minimumQRCodeLength && code.hasPrefix("90")
    }

    /// Whether the PIN can be submitted: five digits.
    public static func isCompletePIN(_ pin: String) -> Bool {
        pin.count == 5
    }

    /// `_showFirstStep`: the ways to add a device where SmartStart offers them (the scanner first
    /// where there is one), a plain search otherwise. `true` when an inclusion is to be started.
    @discardableResult
    public mutating func showFirstStep() -> Bool {
        if supportsSmartStart {
            stage = hasScanner ? .qrScan : .selectMethod
            return false
        }
        stage = .searchDevices
        return true
    }

    /// Moves to a step the user chose (a method, the security options, the code's field).
    public mutating func go(to stage: ZWaveJSAddNodeStage) {
        self.stage = stage
    }

    /// An inclusion is being started: the flow waits for the controller.
    public mutating func startInclusion() {
        lowSecurity = false
        error = nil
        stage = .loading
    }

    /// The search took too long, or the subscription was refused: the flow failed, saying why.
    public mutating func fail(_ message: String?) {
        error = message
        stage = .failed
    }

    /// The PIN or the security classes were sent: the device is waited for.
    public mutating func waitForDevice() {
        error = nil
        stage = .waitingForDevice
    }

    /// The server refused the PIN or the classes: back to the step, saying why.
    public mutating func refused(_ message: String?, at stage: ZWaveJSAddNodeStage) {
        error = message
        self.stage = stage
    }

    /// What the back button does (`_handleCloseOrBack`), for the steps that have one. `true` when
    /// an inclusion is to be started again (leaving the security options).
    @discardableResult
    public mutating func back() -> Bool {
        switch stage {
        case .selectOtherMethod:
            stage = .qrScan
        case .qrScan:
            stage = .selectMethod
        case .qrCodeInput:
            stage = hasScanner ? .selectOtherMethod : .selectMethod
        case .searchDevices:
            if supportsSmartStart {
                stage = hasScanner ? .selectOtherMethod : .selectMethod
            }
        case .chooseSecurityStrategy:
            inclusionStrategy = nil
            stage = .loading
            return true
        case .configureDevice:
            return showFirstStep()
        default:
            break
        }
        return false
    }

    /// Whether the bar closes the dialog at this step, rather than going back a step
    /// (`_renderHeader`): the steps that close, which the search is one of whatever the
    /// controller supports, and naming a device that is already in the registry.
    public var closesFromBar: Bool {
        ZWaveJSAddNodeStage.closeButtonStages.contains(stage) || (stage == .configureDevice && deviceId != nil)
    }

    /// What is sent when the subscription is closed (`_unsubscribeAddZwaveNode`): the inclusion is
    /// stopped, and the S2 bootstrapping too when a device was waiting on it.
    public func stopRequests(entryId: String) -> [ZWaveJSServerRequest] {
        var requests: [ZWaveJSServerRequest] = [.stopInclusion(entryId: entryId)]
        if [.waitingForDevice, .validateDSKEnterPIN, .grantSecurityClasses].contains(stage) {
            requests.append(.cancelSecureBootstrapS2(entryId: entryId))
        }
        return requests
    }

    /// Takes a message of the `zwave_js/add_node` subscription.
    ///
    /// - Parameter isS2Device: whether the inclusion was started for one device, from its QR code
    ///   or its key.
    public mutating func handle(_ message: HADashboardValue, isS2Device: Bool) -> [Effect] {
        switch message["event"]?.stringValue {
        case "inclusion started":
            stage = isS2Device ? .searchS2Device : .searchDevices
        case "inclusion failed":
            stage = .failed
            return [.unsubscribe]
        case "inclusion stopped":
            // A device was found, or the search failed: either way it is no longer waited on.
            return [.cancelTimeout]
        case "node found":
            stage = .waitingForDevice
        case "validate dsk and enter pin":
            stage = .validateDSKEnterPIN
            dsk = message["dsk"]?.stringValue
        case "grant security classes":
            let grant = message["requested_grant"]
            let classes = (grant?["securityClasses"]?.arrayValue ?? []).map { ZWaveJSSecurityClass(value: $0) }
            if inclusionStrategy == nil {
                return [.grantSecurityClasses(classes, clientSideAuth: grant?["clientSideAuth"]?.boolValue)]
            }
            requestedSecurityClasses = classes
            selectedSecurityClasses = classes
            stage = .grantSecurityClasses
        case "device registered":
            deviceId = message["device"]?["id"]?.stringValue
            deviceName = message["device"]?["name"]?.stringValue ?? deviceName
        case "node added":
            stage = .interviewing
            interviewProgress = nil
            lowSecurity = message["node"]?["low_security"]?.boolValue ?? false
            lowSecurityReason = message["node"]?["low_security_reason"]?.intValue
        case "interview progress":
            interviewProgress = message["progress"]?.doubleValue
        case "interview completed":
            stage = .configureDevice
            return [.unsubscribe]
        default:
            break
        }
        return []
    }

    /// The device was saved (`_saveDevice` for a device that was included): the insecure warning
    /// when it joined with less security than it could, else the flow is over (`true`).
    public mutating func deviceSaved() -> Bool {
        if lowSecurity {
            stage = .addedInsecure
            return false
        }
        return true
    }

    /// A SmartStart device was provisioned under an id: it is waited for.
    public mutating func provisioned(deviceId: String?) {
        self.deviceId = deviceId
        stage = .searchSmartStartDevice
    }
}
