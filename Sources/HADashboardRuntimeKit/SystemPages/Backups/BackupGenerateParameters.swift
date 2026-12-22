import Foundation

/// What a manual backup is made of (`GenerateBackupParams` of `backup/generate`): where it is
/// kept, what it holds, its name and the password it is encrypted with.
public struct BackupGenerateParameters: Equatable, Sendable {
    public var agentIds: [String]
    public var includeAddons: [String]?
    public var includeAllAddons: Bool?
    public var includeDatabase: Bool?
    public var includeFolders: [String]?
    public var includeHomeAssistant: Bool?
    public var name: String?
    public var password: String?

    public init(
        agentIds: [String],
        includeAddons: [String]? = nil,
        includeAllAddons: Bool? = nil,
        includeDatabase: Bool? = nil,
        includeFolders: [String]? = nil,
        includeHomeAssistant: Bool? = nil,
        name: String? = nil,
        password: String? = nil
    ) {
        self.agentIds = agentIds
        self.includeAddons = includeAddons
        self.includeAllAddons = includeAllAddons
        self.includeDatabase = includeDatabase
        self.includeFolders = includeFolders
        self.includeHomeAssistant = includeHomeAssistant
        self.name = name
        self.password = password
    }

    /// The fields `backup/generate` is sent with: only what is set.
    public var value: HADashboardValue {
        var fields: [String: HADashboardValue] = ["agent_ids": HADashboardValue(agentIds)]
        if let includeAddons {
            fields["include_addons"] = HADashboardValue(includeAddons)
        }
        if let includeAllAddons {
            fields["include_all_addons"] = .bool(includeAllAddons)
        }
        if let includeDatabase {
            fields["include_database"] = .bool(includeDatabase)
        }
        if let includeFolders {
            fields["include_folders"] = HADashboardValue(includeFolders)
        }
        if let includeHomeAssistant {
            fields["include_homeassistant"] = .bool(includeHomeAssistant)
        }
        if let name {
            fields["name"] = .string(name)
        }
        if let password {
            fields["password"] = .string(password)
        }
        return .object(fields)
    }
}
