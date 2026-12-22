import Foundation

/// The users' dialogs (`dialog-add-user`, `dialog-user-detail`, `dialog-admin-change-password`):
/// their fields, their rules, and what they send.
public enum RegistriesUserEditor {
    // MARK: Adding a user

    /// Display name, username, password twice, then local access only and administrator.
    public static let addFields: [HADashboardFormField] = [
        HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
        HADashboardFormField(
            name: "username",
            kind: .selector(.text(HADashboardTextSelector(autocomplete: "username"))),
            isRequired: true
        ),
    ] + passwordFields + [
        HADashboardFormField(name: "local_only", kind: .selector(.boolean)),
        HADashboardFormField(name: "admin", kind: .selector(.boolean)),
    ]

    /// A new password, and the same again.
    public static let passwordFields: [HADashboardFormField] = [
        HADashboardFormField(
            name: "password",
            kind: .selector(.text(HADashboardTextSelector(type: .password, autocomplete: "new-password"))),
            isRequired: true
        ),
        HADashboardFormField(
            name: "password_confirm",
            kind: .selector(.text(HADashboardTextSelector(type: .password, autocomplete: "new-password"))),
            isRequired: true
        ),
    ]

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        [
            "name": strings.userDisplayName,
            "username": strings.userUsername,
            "password": strings.userPassword,
            "password_confirm": strings.userPasswordConfirm,
            "local_only": strings.userLocalOnly,
            "admin": strings.userAdmin,
            "is_active": strings.userActive,
        ]
    }

    public static func helpers(_ strings: RegistriesStrings) -> [String: String] {
        [
            "local_only": strings.userLocalOnlyDescription,
            "admin": strings.userAdminDescription,
            "is_active": strings.userActiveDescription,
        ]
    }

    /// What is wrong with a form that asks a password twice: the two differ. `nil` when nothing is.
    public static func passwordProblem(_ data: [String: HADashboardValue], strings: RegistriesStrings) -> String? {
        data["password"]?.stringValue == data["password_confirm"]?.stringValue ? nil : strings.userPasswordsDoNotMatch
    }

    /// The group a user is put in: administrators, or users.
    static func groupIds(isAdmin: Bool) -> [String] {
        [(isAdmin ? ConfigUserGroup.admin : .users).rawValue]
    }

    /// Makes the user. Their username and password are given next (``credentialsRequest``), once
    /// the server said the user's id.
    public static func createRequest(_ data: [String: HADashboardValue]) -> RegistriesServerRequest {
        .createUser(
            name: data["name"]?.stringValue ?? "",
            groupIds: groupIds(isAdmin: data["admin"]?.boolValue ?? false),
            isLocalOnly: data["local_only"]?.boolValue ?? false
        )
    }

    /// Gives the new user their username and password. When the server refuses them, the user
    /// just made is deleted again (``RegistriesServerRequest/deleteUser(userId:)``), as the dialog
    /// does.
    public static func credentialsRequest(
        _ data: [String: HADashboardValue],
        userId: String
    ) -> RegistriesServerRequest {
        .createCredentials(
            userId: userId,
            username: data["username"]?.stringValue ?? "",
            password: data["password"]?.stringValue ?? ""
        )
    }

    /// The id of the user `config/auth/create` answered with.
    public static func createdUserId(_ answer: HADashboardValue) -> String? {
        answer["user"]?["id"]?.stringValue
    }

    // MARK: A user's details

    /// Display name, then active, local access only and administrator. A user the system made
    /// has no name to change and none of its switches can be; the owner stays active and an
    /// administrator.
    public static func detailFields(of user: ConfigUser) -> [HADashboardFormField] {
        var fields: [HADashboardFormField] = []
        if !user.isSystemGenerated {
            fields.append(HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector()))))
        }
        fields.append(HADashboardFormField(
            name: "is_active",
            kind: .selector(.boolean),
            isDisabled: user.isSystemGenerated || user.isOwner
        ))
        fields.append(HADashboardFormField(
            name: "local_only",
            kind: .selector(.boolean),
            isDisabled: user.isSystemGenerated
        ))
        fields.append(HADashboardFormField(
            name: "admin",
            kind: .selector(.boolean),
            isDisabled: user.isSystemGenerated || user.isOwner
        ))
        return fields
    }

    public static func data(of user: ConfigUser) -> [String: HADashboardValue] {
        [
            "name": .string(user.name),
            "is_active": .bool(user.isActive),
            "local_only": .bool(user.isLocalOnly),
            "admin": .bool(user.isAdmin),
        ]
    }

    /// Saves a user's details: all four, as the dialog sends them.
    public static func updateRequest(_ data: [String: HADashboardValue], userId: String) -> RegistriesServerRequest {
        .updateUser(userId: userId, changes: [
            "name": .string(RegistriesFormValues.text(data["name"])),
            "is_active": .bool(data["is_active"]?.boolValue ?? true),
            "group_ids": .array(groupIds(isAdmin: data["admin"]?.boolValue ?? false).map(HADashboardValue.string)),
            "local_only": .bool(data["local_only"]?.boolValue ?? false),
        ])
    }

    /// Whether a user can be saved or deleted: not one the system made, and never the owner
    /// deleted.
    public static func canDelete(_ user: ConfigUser) -> Bool {
        !user.isSystemGenerated && !user.isOwner
    }

    /// Whether the user's username and password can be changed by who is looking: only the owner
    /// changes them, and a system user has none.
    public static func canChangeCredentials(of user: ConfigUser, viewerIsOwner: Bool) -> Bool {
        viewerIsOwner && !user.isSystemGenerated && user.username != nil
    }

    /// "Owner", "System user", "Local user", "Disabled": what the user's badges say
    /// (`computeUserBadges`).
    public static func badges(of user: ConfigUser, strings: RegistriesStrings) -> [String] {
        [
            user.isOwner ? strings.userOwner : nil,
            user.isSystemGenerated ? strings.userSystem : nil,
            user.isLocalOnly ? strings.userLocal : nil,
            user.isActive ? nil : strings.userNotActive,
        ].compactMap { $0 }
    }
}
