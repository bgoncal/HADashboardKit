import Foundation

/// What kind of user a lock's user is (`MatterLockUserType`).
public enum MatterLockUserType: String, CaseIterable, Sendable {
    case unrestrictedUser = "unrestricted_user"
    case yearDayScheduleUser = "year_day_schedule_user"
    case weekDayScheduleUser = "week_day_schedule_user"
    case programmingUser = "programming_user"
    case nonAccessUser = "non_access_user"
    case forcedUser = "forced_user"
    case disposableUser = "disposable_user"
    case expiringUser = "expiring_user"
    case scheduleRestrictedUser = "schedule_restricted_user"
    case remoteOnlyUser = "remote_only_user"
    /// A type this version does not know.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The types a user can be given from the edit dialog (`SIMPLE_USER_TYPES`).
    public static let simple: [MatterLockUserType] = [.unrestrictedUser, .disposableUser]
}
