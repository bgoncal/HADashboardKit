import Foundation

/// The person linked to the signed-in user (`getUserPerson`), which decides what they can change
/// of their own profile.
public enum ProfilePerson: Equatable, Sendable {
    /// No person is linked to the user: they have no picture to change.
    case unlinked
    /// The person is configured in YAML: neither their picture nor their name can be changed.
    case readOnly(picture: String?)
    /// The person can be changed, with their picture's address.
    case editable(picture: String?)

    /// Finds the person among the server's states.
    public init(userId: String, states: [DashboardEntityState]) {
        guard let person = states.first(where: {
            $0.domain == "person" && $0.attributes["user_id"]?.stringValue == userId
        }) else {
            self = .unlinked
            return
        }
        let picture = person.attributes["entity_picture"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        self = person.attributes["editable"]?.boolValue == true
            ? .editable(picture: picture)
            : .readOnly(picture: picture)
    }

    public var picture: String? {
        switch self {
        case .unlinked: nil
        case let .readOnly(picture), let .editable(picture): picture
        }
    }
}
