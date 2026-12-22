import Foundation

/// What a Matter lock can do with users and credentials, from the action `matter.get_lock_info`
/// (`MatterLockInfo`).
public struct MatterLockInfo: Equatable, Sendable {
    public var supportsUserManagement: Bool
    public var supportedCredentialTypes: [MatterLockCredentialType]
    public var maxUsers: Int?
    public var maxPinUsers: Int?
    public var maxRfidUsers: Int?
    public var maxCredentialsPerUser: Int?
    public var minPinLength: Int?
    public var maxPinLength: Int?
    public var minRfidLength: Int?
    public var maxRfidLength: Int?

    public init(
        supportsUserManagement: Bool = false,
        supportedCredentialTypes: [MatterLockCredentialType] = [],
        maxUsers: Int? = nil,
        maxPinUsers: Int? = nil,
        maxRfidUsers: Int? = nil,
        maxCredentialsPerUser: Int? = nil,
        minPinLength: Int? = nil,
        maxPinLength: Int? = nil,
        minRfidLength: Int? = nil,
        maxRfidLength: Int? = nil
    ) {
        self.supportsUserManagement = supportsUserManagement
        self.supportedCredentialTypes = supportedCredentialTypes
        self.maxUsers = maxUsers
        self.maxPinUsers = maxPinUsers
        self.maxRfidUsers = maxRfidUsers
        self.maxCredentialsPerUser = maxCredentialsPerUser
        self.minPinLength = minPinLength
        self.maxPinLength = maxPinLength
        self.minRfidLength = minRfidLength
        self.maxRfidLength = maxRfidLength
    }

    public init(value: HADashboardValue) {
        self.init(
            supportsUserManagement: value["supports_user_management"]?.boolValue ?? false,
            supportedCredentialTypes: (value["supported_credential_types"]?.stringArrayValue ?? [])
                .map { MatterLockCredentialType(name: $0) },
            maxUsers: value["max_users"]?.intValue,
            maxPinUsers: value["max_pin_users"]?.intValue,
            maxRfidUsers: value["max_rfid_users"]?.intValue,
            maxCredentialsPerUser: value["max_credentials_per_user"]?.intValue,
            minPinLength: value["min_pin_length"]?.intValue,
            maxPinLength: value["max_pin_length"]?.intValue,
            minRfidLength: value["min_rfid_length"]?.intValue,
            maxRfidLength: value["max_rfid_length"]?.intValue
        )
    }

    /// What an action that answers by entity answered for one entity (`result.response[entity_id]`):
    /// the answer is `{ "response": { "<entity_id>": … } }`, or the inner object where the host
    /// already unwrapped it.
    public static func response(in value: HADashboardValue, entityId: String) -> HADashboardValue? {
        (value["response"] ?? value)[entityId]
    }

    public var supportsPin: Bool {
        supportedCredentialTypes.contains(.pin)
    }

    /// The fewest digits a PIN has: the lock's, or 4 (`min_pin_length || 4`).
    public var pinMinimum: Int {
        minPinLength.flatMap { $0 == 0 ? nil : $0 } ?? 4
    }

    /// The most digits a PIN has: the lock's, or 8 (`max_pin_length || 8`).
    public var pinMaximum: Int {
        maxPinLength.flatMap { $0 == 0 ? nil : $0 } ?? 8
    }
}
