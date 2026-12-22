import Foundation

/// What the action `matter.set_lock_user` is given (`SetMatterLockUserParams`): only what is set
/// is sent.
public struct MatterLockUserParameters: Equatable, Sendable {
    public var userIndex: Int?
    public var userName: String?
    public var userType: MatterLockUserType?
    public var credentialRule: MatterLockCredentialRule?

    public init(
        userIndex: Int? = nil,
        userName: String? = nil,
        userType: MatterLockUserType? = nil,
        credentialRule: MatterLockCredentialRule? = nil
    ) {
        self.userIndex = userIndex
        self.userName = userName
        self.userType = userType
        self.credentialRule = credentialRule
    }

    /// The action's data.
    public var value: HADashboardValue {
        var data: [String: HADashboardValue] = [:]
        data["user_index"] = userIndex.map { .number(Double($0)) }
        data["user_name"] = userName.map(HADashboardValue.string)
        data["user_type"] = userType.map { .string($0.rawValue) }
        data["credential_rule"] = credentialRule.map { .string($0.rawValue) }
        return .object(data)
    }
}
