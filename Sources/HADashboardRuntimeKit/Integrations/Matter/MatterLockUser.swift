import Foundation

/// A user of a Matter lock, from the action `matter.get_lock_users` (`MatterLockUser`).
public struct MatterLockUser: Equatable, Identifiable, Sendable {
    /// A credential a user has: its kind, and its slot on the lock (`MatterLockCredentialRef`).
    public struct Credential: Equatable, Sendable {
        public var type: MatterLockCredentialType
        public var index: Int?

        public init(type: MatterLockCredentialType, index: Int? = nil) {
            self.type = type
            self.index = index
        }
    }

    public var userIndex: Int?
    public var userName: String?
    public var userUniqueId: Int?
    public var userStatus: MatterLockUserStatus
    public var userType: MatterLockUserType
    public var credentialRule: MatterLockCredentialRule
    public var credentials: [Credential]
    public var nextUserIndex: Int?

    public var id: Int {
        userIndex ?? -1
    }

    public init(
        userIndex: Int?,
        userName: String? = nil,
        userUniqueId: Int? = nil,
        userStatus: MatterLockUserStatus = .unknown,
        userType: MatterLockUserType = .unrestrictedUser,
        credentialRule: MatterLockCredentialRule = .unknown,
        credentials: [Credential] = [],
        nextUserIndex: Int? = nil
    ) {
        self.userIndex = userIndex
        self.userName = userName
        self.userUniqueId = userUniqueId
        self.userStatus = userStatus
        self.userType = userType
        self.credentialRule = credentialRule
        self.credentials = credentials
        self.nextUserIndex = nextUserIndex
    }

    public init(value: HADashboardValue) {
        self.init(
            userIndex: value["user_index"]?.intValue,
            userName: value["user_name"]?.stringValue,
            userUniqueId: value["user_unique_id"]?.intValue,
            userStatus: MatterLockUserStatus(name: value["user_status"]?.stringValue),
            userType: MatterLockUserType(name: value["user_type"]?.stringValue),
            credentialRule: MatterLockCredentialRule(name: value["credential_rule"]?.stringValue),
            credentials: (value["credentials"]?.arrayValue ?? []).map {
                Credential(type: MatterLockCredentialType(name: $0["type"]?.stringValue), index: $0["index"]?.intValue)
            },
            nextUserIndex: value["next_user_index"]?.intValue
        )
    }

    /// The users of a `matter.get_lock_users` answer for one entity (`MatterLockUsersResponse.users`).
    public static func list(from value: HADashboardValue) -> [MatterLockUser] {
        (value["users"]?.arrayValue ?? []).map(MatterLockUser.init(value:))
    }
}
