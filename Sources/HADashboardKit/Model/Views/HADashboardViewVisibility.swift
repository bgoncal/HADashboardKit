import Foundation

/// Who sees a view among the dashboard's tabs: a view's `visible`.
public enum HADashboardViewVisibility: Equatable, Sendable {
    case everyone
    /// Nobody: the view is only reached by its address.
    case nobody
    /// Only the users with these ids.
    case users([String])

    init(value: HADashboardValue?) {
        if let isVisible = value?.boolValue {
            self = isVisible ? .everyone : .nobody
        } else if let users = value?.arrayValue {
            self = .users(users.compactMap { $0["user"]?.stringValue })
        } else {
            self = .everyone
        }
    }

    /// Whether a user sees the view's tab.
    public func includes(userId: String?) -> Bool {
        switch self {
        case .everyone: true
        case .nobody: false
        case let .users(ids): userId.map(ids.contains) ?? false
        }
    }
}
