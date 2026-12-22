import Foundation

/// A manual backup as it is being chosen (`FormData` of `dialog-generate-backup`): what it holds,
/// its name, and where it is kept.
public struct BackupGenerateDraft: Equatable, Sendable {
    public var includeHomeAssistant = true
    public var includeDatabase = true
    public var includeFolders: [String] = []
    public var includeAllAddons = true
    public var includeAddons: [String] = []
    public var name = ""
    /// Every location, or the ones chosen.
    public var usesAllAgents = true
    public var agentIds: [String] = []

    public init() {}

    /// `_noDataSelected`: nothing to back up; folders and apps only count with a Supervisor.
    public func hasNoData(hasSupervisor: Bool) -> Bool {
        if includeHomeAssistant || includeDatabase {
            return false
        }
        return !(hasSupervisor && (!includeFolders.isEmpty || includeAllAddons || !includeAddons.isEmpty))
    }

    /// `_disabledAgentIds`: Home Assistant Link only takes backups that hold the settings.
    public func disabledAgentIds(among all: [String]) -> [String] {
        includeHomeAssistant ? [] : all.filter { $0 == BackupAgent.cloud }
    }

    /// Whether the backup can be made: something to back up, and somewhere to keep it.
    public func canCreate(allAgentIds: [String]) -> Bool {
        usesAllAgents ? !allAgentIds.isEmpty : !agentIds.isEmpty
    }

    /// What `backup/generate` is sent with (`_submit`): the settings always come with the
    /// history, folders and apps are only sent with a Supervisor, and a backup without the
    /// settings is not sent to Home Assistant Link.
    public func parameters(
        allAgentIds: [String],
        password: String?,
        hasSupervisor: Bool
    ) -> BackupGenerateParameters {
        let withHomeAssistant = includeHomeAssistant || includeDatabase
        var agents = usesAllAgents ? allAgentIds : agentIds
        if !withHomeAssistant {
            agents.removeAll { $0 == BackupAgent.cloud }
        }
        return BackupGenerateParameters(
            agentIds: agents,
            includeAddons: hasSupervisor && !includeAllAddons && !includeAddons.isEmpty ? includeAddons : nil,
            includeAllAddons: hasSupervisor ? includeAllAddons : nil,
            includeDatabase: includeDatabase,
            includeFolders: hasSupervisor && !includeFolders.isEmpty ? includeFolders : nil,
            includeHomeAssistant: withHomeAssistant,
            name: name,
            password: password.flatMap { $0.isEmpty ? nil : $0 }
        )
    }
}
