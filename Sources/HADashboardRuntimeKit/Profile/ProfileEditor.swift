import Foundation

/// What the user changes of their own profile (`dialog-edit-profile`): their name and picture, of
/// which only what changed is sent.
public struct ProfileEditor: Equatable, Sendable {
    public var name: String
    /// The picture's address, `nil` for none.
    public var picture: String?
    public let person: ProfilePerson
    private let initialName: String

    public init(user: ProfileUser, person: ProfilePerson) {
        self.name = user.name
        self.picture = person.picture
        self.person = person
        self.initialName = user.name
    }

    /// The name as it is saved.
    public var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var isNameMissing: Bool {
        trimmedName.isEmpty
    }

    public var isDirty: Bool {
        name != initialName || picture != person.picture
    }

    public var canSave: Bool {
        isDirty && !isNameMissing
    }

    /// What is sent to save it.
    public var request: ProfileServerRequest {
        let change: ProfilePictureChange = if picture == person.picture {
            .unchanged
        } else {
            picture.map(ProfilePictureChange.set) ?? .cleared
        }
        return .updateOwnProfile(name: trimmedName == initialName ? nil : trimmedName, picture: change)
    }
}
