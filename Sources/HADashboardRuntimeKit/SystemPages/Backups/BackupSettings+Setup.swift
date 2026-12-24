import Foundation

/// The first setup of the automatic backups (`dialog-backup-onboarding`).
public extension BackupSettings {
    /// `RECOMMENDED_CONFIG`: everything, every day at the time the system picks, the last three
    /// kept, in every location a backup can go to without setting one up.
    static func recommended(agentIds: [String], password: String?) -> BackupSettings {
        BackupSettings(
            agentIds: agentIds,
            includeAllAddons: true,
            includeDatabase: true,
            password: password,
            retention: BackupRetention(copies: 3),
            recurrence: .daily
        )
    }

    /// The locations the setup starts with: the server itself, and the cloud when signed in to it.
    static func recommendedAgentIds(hasSupervisor: Bool, isSignedInToCloud: Bool) -> [String] {
        [hasSupervisor ? BackupAgent.supervisorLocal : BackupAgent.coreLocal]
            + (isSignedInToCloud ? [BackupAgent.cloud] : [])
    }

    /// What the setup saves (`_save`): the settings, whether the setup is over, and the folders
    /// and apps only with a Supervisor, the only one to have them.
    func setupUpdate(isDone: Bool, hasSupervisor: Bool) -> BackupConfigUpdate {
        var create: [String: HADashboardValue] = [
            "agent_ids": HADashboardValue(agentIds),
            "include_database": .bool(includeDatabase),
            "password": HADashboardValue(password),
        ]
        if hasSupervisor {
            create["include_folders"] = HADashboardValue(includeFolders)
            create["include_all_addons"] = .bool(includeAllAddons)
            create["include_addons"] = HADashboardValue(includeAddons)
        }
        var fields = update.value.objectValue ?? [:]
        fields["create_backup"] = .object(create)
        fields["automatic_backups_configured"] = .bool(isDone)
        return BackupConfigUpdate(value: .object(fields))
    }
}
