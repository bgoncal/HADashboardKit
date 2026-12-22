import Foundation

/// What a device that was made ready to be added to another controller is added with, from
/// `matter/open_commissioning_window` (`MatterCommissioningParameters`).
public struct MatterCommissioningParameters: Equatable, Sendable {
    public var setupPinCode: Int
    public var setupManualCode: String
    public var setupQRCode: String
    /// `nil` when the Matter server does not report it.
    public var discriminator: Int?
    public var vendorId: Int?
    public var productId: Int?
    /// For how many seconds the device stays ready.
    public var commissioningTimeout: Double?

    public init(
        setupPinCode: Int,
        setupManualCode: String,
        setupQRCode: String,
        discriminator: Int? = nil,
        vendorId: Int? = nil,
        productId: Int? = nil,
        commissioningTimeout: Double? = nil
    ) {
        self.setupPinCode = setupPinCode
        self.setupManualCode = setupManualCode
        self.setupQRCode = setupQRCode
        self.discriminator = discriminator
        self.vendorId = vendorId
        self.productId = productId
        self.commissioningTimeout = commissioningTimeout
    }

    public init?(value: HADashboardValue) {
        guard let manualCode = value["setup_manual_code"]?.stringValue,
              let qrCode = value["setup_qr_code"]?.stringValue else {
            return nil
        }
        self.init(
            setupPinCode: value["setup_pin_code"]?.intValue ?? 0,
            setupManualCode: manualCode,
            setupQRCode: qrCode,
            discriminator: value["discriminator"]?.intValue,
            vendorId: value["vendor_id"]?.intValue,
            productId: value["product_id"]?.intValue,
            commissioningTimeout: value["commissioning_timeout"]?.doubleValue
        )
    }

    /// The manual code as it is shown: its first four digits, the next three, then the rest, with
    /// dashes between (`1234-567-8901`).
    public var formattedManualCode: String {
        let code = Array(setupManualCode)
        return [code.prefix(4), code.dropFirst(4).prefix(3), code.dropFirst(7)].map { String($0) }
            .joined(separator: "-")
    }

    /// How long before the device stops being ready the code is said to have expired: no
    /// countdown is shown, so whoever pairs is left the time to start (`EXPIRY_MARGIN_SECONDS`).
    public static let expiryMargin: TimeInterval = 30

    /// How long after the window was asked for the code is said to have expired. `nil` when the
    /// server did not say for how long the device stays ready.
    public var expiresAfter: TimeInterval? {
        commissioningTimeout.map { $0 - Self.expiryMargin }
    }

    /// The seconds the device stays ready for, `elapsed` seconds after the window was asked for:
    /// never more than the timeout, in case the clock went back (`matterShareRemainingSeconds`).
    public func remainingSeconds(after elapsed: TimeInterval) -> Int? {
        commissioningTimeout.map { Int(min($0, ($0 - elapsed).rounded(.down))) }
    }

    /// What the companion app is handed to share the device with another app on the phone
    /// (`matter/share_device` on the external bus, `MatterShareDeviceParams`): not a server
    /// command. Fields the server did not report are left out.
    public func sharePayload(deviceName: String?, remainingSeconds: Int?) -> HADashboardValue {
        var payload: [String: HADashboardValue] = [
            "setup_qr_code": .string(setupQRCode),
            "setup_pin_code": .number(Double(setupPinCode)),
        ]
        payload["discriminator"] = discriminator.map { .number(Double($0)) }
        payload["vendor_id"] = vendorId.map { .number(Double($0)) }
        payload["product_id"] = productId.map { .number(Double($0)) }
        payload["device_name"] = deviceName.map(HADashboardValue.string)
        payload["remaining_seconds"] = remainingSeconds.map { .number(Double($0)) }
        return .object(payload)
    }
}
