import Foundation

/// What the action `matter.set_lock_credential` is given (`SetMatterLockCredentialParams`): only
/// what is set is sent.
public struct MatterLockCredentialParameters: Equatable, Sendable {
    public var credentialType: MatterLockCredentialType
    public var credentialData: String
    public var credentialIndex: Int?
    public var userIndex: Int?
    public var userStatus: MatterLockUserStatus?
    public var userType: MatterLockUserType?

    public init(
        credentialType: MatterLockCredentialType,
        credentialData: String,
        credentialIndex: Int? = nil,
        userIndex: Int? = nil,
        userStatus: MatterLockUserStatus? = nil,
        userType: MatterLockUserType? = nil
    ) {
        self.credentialType = credentialType
        self.credentialData = credentialData
        self.credentialIndex = credentialIndex
        self.userIndex = userIndex
        self.userStatus = userStatus
        self.userType = userType
    }

    /// The action's data.
    public var value: HADashboardValue {
        var data: [String: HADashboardValue] = [
            "credential_type": .string(credentialType.rawValue),
            "credential_data": .string(credentialData),
        ]
        data["credential_index"] = credentialIndex.map { .number(Double($0)) }
        data["user_index"] = userIndex.map { .number(Double($0)) }
        data["user_status"] = userStatus.map { .string($0.rawValue) }
        data["user_type"] = userType.map { .string($0.rawValue) }
        return .object(data)
    }
}
