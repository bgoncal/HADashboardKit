import Foundation

/// A user who can sign in (`User` of `config/auth/list`).
public struct ConfigUser: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let username: String?
    public let isOwner: Bool
    public let isActive: Bool
    /// Only allowed to sign in from the home's network.
    public let isLocalOnly: Bool
    /// Made by Home Assistant for an integration or an add-on, not by a person.
    public let isSystemGenerated: Bool
    public let groups: [ConfigUserGroup]

    public init(
        id: String,
        name: String,
        username: String? = nil,
        isOwner: Bool = false,
        isActive: Bool = true,
        isLocalOnly: Bool = false,
        isSystemGenerated: Bool = false,
        groups: [ConfigUserGroup] = []
    ) {
        self.id = id
        self.name = name
        self.username = username
        self.isOwner = isOwner
        self.isActive = isActive
        self.isLocalOnly = isLocalOnly
        self.isSystemGenerated = isSystemGenerated
        self.groups = groups
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? "",
            username: value["username"]?.stringValue,
            isOwner: value["is_owner"]?.boolValue ?? false,
            isActive: value["is_active"]?.boolValue ?? true,
            isLocalOnly: value["local_only"]?.boolValue ?? false,
            isSystemGenerated: value["system_generated"]?.boolValue ?? false,
            groups: (value["group_ids"]?.stringArrayValue ?? []).map(ConfigUserGroup.init(value:))
        )
    }

    /// Reads the reply to `config/auth/list`, sorted by name.
    public static func list(from value: HADashboardValue) -> [ConfigUser] {
        (value.arrayValue ?? []).compactMap(ConfigUser.init(value:))
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// Whether it is in the administrators' group.
    public var isAdmin: Bool {
        groups.contains(.admin)
    }
}
