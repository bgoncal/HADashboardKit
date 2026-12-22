import Foundation

/// What is wrong with what the lock's user dialog was filled in with, in the order the frontend
/// checks it (`dialog-matter-lock-user-edit`'s `_save`).
public enum MatterLockUserFormError: Equatable, Sendable {
    case nameRequired
    case pinRequired
    case pinLength(minimum: Int, maximum: Int)
    case pinDigitsOnly

    /// What stops a user from being saved: `nil` when nothing does. A PIN is only asked of a new
    /// user.
    public static func check(
        name: String,
        pin: String,
        isNew: Bool,
        lock: MatterLockInfo?
    ) -> MatterLockUserFormError? {
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .nameRequired
        }
        guard isNew else {
            return nil
        }
        if pin.isEmpty {
            return .pinRequired
        }
        let minimum = lock?.pinMinimum ?? 4
        let maximum = lock?.pinMaximum ?? 8
        if pin.count < minimum || pin.count > maximum {
            return .pinLength(minimum: minimum, maximum: maximum)
        }
        if !pin.allSatisfy({ $0.isASCII && $0.isNumber }) {
            return .pinDigitsOnly
        }
        return nil
    }
}
