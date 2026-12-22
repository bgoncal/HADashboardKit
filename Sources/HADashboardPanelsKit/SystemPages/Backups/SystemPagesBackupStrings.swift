import Foundation

/// The words of the backups' pages, in English: the frontend's (`src/translations/en.json`, under
/// `ui.panel.config.backup` unless said otherwise), key by key. A value with arguments is a
/// function of them.
public struct SystemPagesBackupStrings {
    // MARK: Overview (`overview.*`)

    /// `caption`
    public var title = "Backups"
    /// `overview.new_backup`, `dialogs.new.title`
    public var backupNow = "Backup now"
    /// `dialogs.new.automatic.title`
    public var newAutomatic = "Automatic backup"
    /// `dialogs.new.automatic.description`
    public var newAutomaticDescription = "Create a backup with the data and locations you have configured."
    /// `dialogs.new.manual.title`
    public var newManual = "Manual backup"
    /// `dialogs.new.manual.description`
    public var newManualDescription = "Select data and locations for a manual backup."
    /// `overview.create_backup_failed`
    public var createFailed = "Failed to create backup"
    /// `overview.summary.backup_success_heading`
    public var summarySuccess = "Backed up"
    /// `overview.summary.last_successful_backup_description`
    public var summaryLastSuccessful: (_ relativeTime: String, _ count: Int) -> String = { time, count in
        "Last successful automatic backup \(time) and stored in \(count) \(count == 1 ? "location" : "locations")."
    }

    /// `overview.summary.last_backup_failed_heading`
    public var summaryFailed = "Last automatic backup failed"
    /// `overview.summary.last_backup_failed_description`
    public var summaryFailedDescription: (_ relativeTime: String) -> String = {
        "The last automatic backup triggered \($0) wasn't successful."
    }

    /// `overview.summary.no_backup_heading`
    public var summaryNoBackup = "No automatic backup available"
    /// `overview.summary.no_backup_description`
    public var summaryNoBackupDescription = "You have no automatic backups yet."
    /// `overview.summary.no_automatic_backup`
    public var summaryNoAutomatic = "No automatic backups scheduled"
    /// `overview.summary.next_automatic_backup`
    public var summaryNext: (_ day: String, _ time: String) -> String = { "Next automatic backup \($0) at \($1)" }
    /// `overview.summary.today`
    public var today = "today"
    /// `overview.summary.tomorrow`
    public var tomorrow = "tomorrow"
    /// `overview.progress.heading.create_backup`
    public var progressCreating = "Creating backup"
    /// `overview.progress.heading.restore_backup`
    public var progressRestoring = "Restoring backup"
    /// `overview.progress.heading.receive_backup`
    public var progressReceiving = "Receiving backup"
    /// `overview.backups.title`, `backups.header`
    public var myBackups = "My backups"
    /// `overview.backups.automatic`
    public var countAutomatic: (_ count: Int) -> String = { "\($0) automatic \($0 == 1 ? "backup" : "backups")" }
    /// `overview.backups.manual`
    public var countManual: (_ count: Int) -> String = { "\($0) manual \($0 == 1 ? "backup" : "backups")" }
    /// `overview.backups.app_update`
    public var countAppUpdate: (_ count: Int) -> String = { "\($0) app update \($0 == 1 ? "backup" : "backups")" }
    /// `overview.backups.total_size`
    public var totalSize: (_ size: String) -> String = { "\($0) in total" }
    /// `overview.backups.show_all`
    public var showAll = "Show all backups"
    /// `overview.settings.title`
    public var automaticBackup = "Automatic backup"
    /// `overview.settings.configure`
    public var configure = "Configure backup settings"
    /// `overview.settings.schedule`
    public var settingsSchedule = "Automatic backup schedule and retention"
    /// `overview.settings.schedule_never`
    public var scheduleNever = "Automatic backups are not scheduled"
    /// `overview.settings.schedule_optimized_daily`, `overview.settings.schedule_daily`
    public var scheduleDaily: (_ time: String?) -> String = { $0.map { "Daily at \($0)" } ?? "Daily" }
    /// `overview.settings.schedule_optimized_days`, `overview.settings.schedule_days`
    public var scheduleDays: (_ days: String, _ time: String?) -> String = { days, time in
        time.map { "Every \(days) at \($0)" } ?? "Every \(days)"
    }

    /// `overview.settings.schedule_copies_all`
    public var keepAll = "and keep all backups"
    /// `overview.settings.schedule_copies_backups`
    public var keepBackups: (_ count: Int) -> String = { "and keep \($0) \($0 == 1 ? "backup" : "backups")" }
    /// `overview.settings.schedule_copies_days`
    public var keepDays: (_ count: Int) -> String = { "and keep \($0) \($0 == 1 ? "day" : "days")" }
    /// `overview.settings.data`
    public var settingsData = "Home Assistant data that is included"
    /// `overview.settings.data_settings_history`
    public var dataSettingsHistory = "Settings and history"
    /// `overview.settings.data_settings_only`
    public var dataSettingsOnly = "Settings only"
    /// `overview.settings.locations`
    public var settingsLocations = "Locations where backup is stored to"
    /// `overview.settings.locations_one`
    public var locationsOne: (_ name: String) -> String = { "Store in \($0)" }
    /// `overview.settings.locations_many`
    public var locationsMany: (_ count: Int) -> String = {
        "Store in \($0) off-site \($0 == 1 ? "location" : "locations")"
    }

    /// `overview.settings.locations_local_only`
    public var locationsLocalOnly = "Local backup only"
    /// `overview.settings.locations_none`, `agents.no_agents`
    public var locationsNone = "No locations configured"
    /// `overview.settings.short_weekdays.*`, by the day's raw value.
    public var shortWeekdays = [
        "mon": "Mo", "tue": "Tu", "wed": "We", "thu": "Th", "fri": "Fr", "sat": "Sa", "sun": "Su",
    ]

    // MARK: The list and a backup's details (`backups.*`, `details.*`, `type.*`, `data_picker.*`)

    /// `no_backups`
    public var noBackups = "You don't have any backups yet."
    /// `backup_type`
    public var type = "Type"
    /// `type.automatic`
    public var typeAutomatic = "Automatic"
    /// `type.manual`
    public var typeManual = "Manual"
    /// `type.app_update`
    public var typeAppUpdate = "App update"
    /// `ui.components.subpage-data-table.filters` "All", the filter that keeps every type.
    public var typeAll = "All"
    /// `details.header`, `details.summary.title`
    public var backup = "Backup"
    /// `details.not_found`
    public var notFound = "Not found"
    /// `details.not_found_description`
    public var notFoundDescription: (_ backupId: String) -> String = { "Backup matching '\($0)' not found" }
    /// `details.error`
    public var detailsError = "Could not fetch backup details"
    /// `details.summary.size`
    public var size = "Size"
    /// `details.summary.created`
    public var created = "Created"
    /// `details.summary.error.title`
    public var summaryError = "This backup was not created successfully. Some data is missing."
    /// `details.summary.error.failed_locations`
    public var failedLocations = "Failed locations"
    /// `details.summary.error.failed_apps`
    public var failedApps = "Failed apps"
    /// `details.summary.error.failed_folders`
    public var failedFolders = "Failed folders"
    /// `details.restore.title`
    public var restoreTitle = "Select what to restore"
    /// `details.restore.action`, `dialogs.restore.actions.restore`
    public var restore = "Restore"
    /// `details.locations.title`, `settings.locations.title`, `dialogs.generate.sync.locations`
    public var locations = "Locations"
    /// `details.locations.backup_failed`
    public var locationFailed = "Backup failed"
    /// `details.locations.unencrypted`
    public var unencrypted = "Unencrypted"
    /// `details.locations.encrypted`
    public var encrypted = "Encrypted"
    /// `details.locations.download`
    public var downloadFromLocation = "Download from this location"
    /// `ui.common.download`, `dialogs.download.download`
    public var download = "Download"
    /// `ui.common.delete`
    public var delete = "Delete"
    /// `agents.local_agent`
    public var thisSystem = "This system"
    /// `data_picker.settings`
    public var pickerSettings = "Settings"
    /// `data_picker.settings_and_history`
    public var pickerSettingsAndHistory = "Settings and history"
    /// `data_picker.media`, `data.media`
    public var media = "Media"
    /// `data_picker.share_folder`, `data.share_folder`
    public var shareFolder = "Share folder"
    /// `data_picker.local_apps`, `data.local_apps`
    public var localApps = "Local apps folder"
    /// `data_picker.ssl`
    public var ssl = "SSL certificates"
    /// `data_picker.apps`, `data.apps`
    public var apps = "Apps"

    // MARK: Dialogs (`dialogs.*`)

    /// `dialogs.delete.title`
    public var deleteTitle = "Delete backup"
    /// `dialogs.delete.text`
    public var deleteText = "This backup will be permanently deleted."
    /// `dialogs.delete.failed`
    public var deleteFailed = "Failed to delete backup"
    /// `dialogs.restore.title`
    public var restoreDialogTitle = "Restore backup"
    /// `dialogs.restore.confirm.description`
    public var restoreConfirm = "Your backup will be restored and all current data will be overwritten. "
        + "Depending on the size of the backup, this can take a while."
    /// `dialogs.restore.restore_failed`
    public var restoreFailed = "Backup restore failed"
    /// `dialogs.restore.encryption.different_key`
    public var restoreDifferentKey = "The backup is encrypted. Provide the encryption key to decrypt the backup."
    /// `dialogs.restore.encryption.incorrect_key`
    public var restoreIncorrectKey = "The provided encryption key was incorrect, please try again."
    /// `dialogs.restore.encryption.description`
    public var restoreKeyDescription = "The backup is encrypted with a different encryption key than the one "
        + "stored on this system. Please enter the encryption key for this backup."
    /// `dialogs.restore.encryption.warning`
    public var restoreKeyWarning = "After restoring this backup, all new backups will be encrypted using the "
        + "same key that was used to restore this backup."
    /// `dialogs.restore.encryption.input_label`, `dialogs.download.encryption_key`,
    /// `settings.encryption_key.title`
    public var encryptionKey = "Encryption key"
    /// `dialogs.restore.progress.restarting`
    public var restoreRestarting = "Restarting Home Assistant"
    /// `dialogs.restore.progress.restoring`
    public var restoreRestoring = "Restoring backup"
    /// `overview.progress.description.restore_backup.*`, by the stage's name.
    public var restoreStages = [
        "addon_repositories": "Restoring app repositories",
        "app_repositories": "Restoring app repositories",
        "addons": "Restoring apps",
        "apps": "Restoring apps",
        "await_addon_restarts": "Waiting for apps to restart",
        "await_app_restarts": "Waiting for apps to restart",
        "await_home_assistant_restart": "Waiting for Home Assistant to restart",
        "check_home_assistant": "Checking Home Assistant",
        "docker_config": "Restoring Docker configuration",
        "download_from_agent": "Downloading from location",
        "folders": "Restoring folders",
        "home_assistant": "Restoring Home Assistant",
        "remove_delta_addons": "Removing delta apps",
        "remove_delta_apps": "Removing delta apps",
    ]
    /// `dialogs.download.title`
    public var downloadTitle = "Download backup"
    /// `dialogs.download.description`
    public var downloadDescription = "This backup is encrypted with a different encryption key than the current "
        + "one, please enter the encryption key of this backup."
    /// `dialogs.download.download_backup_encrypted` with `dialogs.download.download_it_encrypted`
    public var downloadEncryptedNote = "You can still download the backup encrypted. To restore it, you will "
        + "need the encryption key."
    /// `dialogs.download.download_it_encrypted`, as a button's name.
    public var downloadEncrypted = "Download the backup encrypted"
    /// `dialogs.download.incorrect_encryption_key`
    public var incorrectKey = "Incorrect encryption key"
    /// `dialogs.download.decryption_not_supported`
    public var decryptionNotSupported = "Decryption not supported"
    /// `dialogs.download.decryption_unsupported_title`
    public var decryptionUnsupportedTitle = "Decryption unsupported"
    /// `dialogs.download.decryption_unsupported`
    public var decryptionUnsupported = "Decryption is not supported for this backup. The downloaded backup will "
        + "remain encrypted and can't be opened. To restore it, you will need the encryption key."
    /// `dialogs.download.error_check_title`
    public var checkErrorTitle = "Error checking backup"
    /// `dialogs.download.error_check_description`
    public var checkErrorDescription: (_ error: String) -> String = {
        "An error occurred while checking the backup, please try again. Error message: \($0)"
    }

    /// `dialogs.generate.data.title`, `settings.data.title`
    public var backupData = "Backup data"
    /// `dialogs.generate.sync.title`
    public var synchronization = "Synchronization"
    /// `dialogs.generate.sync.name`
    public var backupName = "Backup name"
    /// `dialogs.generate.sync.locations_description`
    public var locationsDescription = "What locations you want to automatically backup to."
    /// `dialogs.generate.sync.locations_options.all`
    public var locationsAll: (_ count: Int) -> String = { "All (\($0))" }
    /// `dialogs.generate.sync.locations_options.custom`, `data.apps_custom`,
    /// `schedule.time_options.custom`, `schedule.retention_presets.custom`
    public var custom = "Custom"
    /// `dialogs.generate.sync.ha_cloud_alert.title`
    public var cloudAlertTitle = "Home Assistant Link cannot synchronize"
    /// `dialogs.generate.sync.ha_cloud_alert.description`
    public var cloudAlertDescription = "Add Home Assistant settings data to synchronize this backup to Home "
        + "Assistant Link."
    /// `dialogs.generate.actions.create`
    public var createBackup = "Create backup"
    /// `ui.common.next`
    public var next = "Next"

    // MARK: What a backup holds (`data.*`)

    /// `data.ha_settings`
    public var dataSettings = "Home Assistant settings"
    /// `data.ha_settings_description`
    public var dataSettingsDescription = "The bare minimum needed to restore the system."
    /// `data.ha_settings_included_description`
    public var dataSettingsIncludedDescription = "The bare minimum needed to restore the system. It is always "
        + "included in automatic backup data."
    /// `data.history`
    public var dataHistory = "History"
    /// `data.history_description`
    public var dataHistoryDescription = "Historical data of your sensors, including your energy dashboard."
    /// `data.media_description`
    public var dataMediaDescription = "For example, camera recordings."
    /// `data.share_folder_desc`
    public var dataShareDescription = "Folder that is often used by apps for custom or older configurations."
    /// `data.local_apps_description`
    public var dataLocalAppsDescription = "Folder that contains the data of your local apps."
    /// `data.apps_description`
    public var dataAppsDescription = "Select what apps you want to include."
    /// `data.apps_all`
    public var appsAll = "All"
    /// `data.apps_none`
    public var appsNone = "None"

    // MARK: Settings (`settings.*`, `schedule.*`, `encryption_key.*`, `location.encryption.*`)

    /// `settings.header`
    public var settingsTitle = "Automatic backups"
    /// `settings.schedule.title`
    public var cycleTitle = "Backup cycle"
    /// `settings.schedule.description`
    public var cycleDescription = "Let Home Assistant take care of your backups by creating a scheduled backup "
        + "that also removes older backups."
    /// `schedule.schedule`
    public var schedule = "Schedule"
    /// `schedule.schedule_description`
    public var scheduleDescription = "How often you want to create a backup."
    /// `schedule.schedule_options.never`
    public var optionNever = "Never"
    /// `schedule.schedule_options.daily`
    public var optionDaily = "Daily"
    /// `schedule.schedule_options.custom_days`
    public var optionCustomDays = "Custom days"
    /// `schedule.backup_every`
    public var backupEvery = "Backup every"
    /// `schedule.time`
    public var time = "Time"
    /// `schedule.schedule_time_description`
    public var timeDescription: (_ start: String, _ end: String) -> String = {
        "When the backup creation starts. By default Home Assistant picks the optimal time between \($0) and \($1)."
    }

    /// `schedule.time_options.default`
    public var timeDefault = "System optimal"
    /// `schedule.custom_time_label`
    public var customTimeLabel = "Backup at"
    /// `schedule.retention`
    public var retention = "Retention"
    /// `schedule.retention_description`
    public var retentionDescription = "Based on the maximum number of backups or how many days they should be "
        + "kept. Only applies to automatic backups, in the locations they are stored in."
    /// `schedule.retention_presets.copies_3`
    public var retentionThree = "3 backups"
    /// `schedule.retention_presets.forever`
    public var retentionForever = "Forever"
    /// `schedule.custom_retention_label`
    public var keepOnly = "Keep only"
    /// `schedule.retention_units.copies`
    public var unitBackups = "backups"
    /// `schedule.retention_units.days`
    public var unitDays = "days"
    /// `settings.locations.description`
    public var settingsLocationsDescription = "Your backup will be stored on these locations when this default "
        + "backup is created. You can use all locations for custom backups."
    /// `settings.locations.no_location`
    public var noLocation = "No location selected"
    /// `settings.locations.no_location_description`
    public var noLocationDescription = "You have to select at least one location to create a backup."
    /// `agents.encryption_turned_off`, `location.encryption.warning_encryption_turn_off`
    public var encryptionTurnedOff = "Encryption turned off"
    /// `agents.network_mount_agent_description`
    public var networkStorage = "Additional storage"
    /// `settings.encryption_key.description`
    public var encryptionKeyDescription = "Keep this encryption key in a safe place, as you will need it to "
        + "access your backup, allowing it to be restored."
    /// `encryption_key.show_encryption_key`
    public var showKey = "Show my encryption key"
    /// `encryption_key.show_encryption_key_description`
    public var showKeyDescription = "Please keep your encryption key private."
    /// `encryption_key.show_encryption_key_action`
    public var show = "Show"
    /// `ui.common.copy`
    public var copy = "Copy"
    /// `ui.common.menu`
    public var menu = "Menu"
    /// `ui.common.back`
    public var back = "Back"
    /// `ui.common.hide`, what puts the key away again.
    public var hide = "Hide"

    // MARK: A location (`location.*`)

    /// `location.header`
    public var locationTitle = "Location"
    /// `location.not_found`
    public var locationNotFound = "Not found"
    /// `location.not_found_description`
    public var locationNotFoundDescription: (_ id: String) -> String = { "Location matching '\($0)' not found" }
    /// `location.configuration.title`
    public var locationConfiguration = "Configuration"
    /// `location.configuration.cloud_description`
    public var locationCloudDescription = "Home Assistant Link backup stores only one backup. The oldest backups "
        + "are deleted."
    /// `location.encryption.title`
    public var locationEncryption = "Encryption"
    /// `location.encryption.description`
    public var locationEncryptionDescription = "All your backups are encrypted by default to keep your data "
        + "private and secure."
    /// `location.encryption.location_encrypted`
    public var locationEncrypted = "Backups made to this location will be encrypted"
    /// `location.encryption.location_unencrypted`
    public var locationUnencrypted = "Backups made to this location will be unencrypted"
    /// `location.encryption.location_encrypted_description`
    public var locationEncryptedDescription = "Your data is private and secure by encrypting backups with your "
        + "encryption key."
    /// `location.encryption.location_encrypted_cloud_description`
    public var locationEncryptedCloudDescription = "Home Assistant Link is privacy-focused. This is why it will "
        + "only accept encrypted backups and why we don’t store your encryption key."
    /// `location.encryption.location_unencrypted_description`
    public var locationUnencryptedDescription = "Please keep your backups private and secure."
    /// `location.encryption.encryption_turn_on`
    public var encryptionTurnOn = "Turn on"
    /// `location.encryption.encryption_turn_off`
    public var encryptionTurnOff = "Turn off"
    /// `location.encryption.encryption_turn_off_confirm_title`
    public var encryptionTurnOffTitle = "Turn encryption off?"
    /// `location.encryption.encryption_turn_off_confirm_text`
    public var encryptionTurnOffText = "After confirming, backups created will be unencrypted for this location. "
        + "Please ensure your backups remain private and secure."
    /// `location.encryption.encryption_turn_off_confirm_action`
    public var encryptionTurnOffAction = "Turn encryption off"
    /// `location.save_error`
    public var locationSaveError: (_ error: String) -> String = { "Error saving configuration: \($0)" }

        public init() {}

    /// A type of backup, in words.
    public func name(of type: BackupType) -> String {
        switch type {
        case .automatic: typeAutomatic
        case .manual, .unknown: typeManual
        case .appUpdate: typeAppUpdate
        }
    }

    /// A folder of a backup, in words (`_localizeFolder`): one this version does not know is
    /// written as the server names it, capitalised.
    public func name(ofFolder folder: String) -> String {
        switch BackupFolder(rawValue: folder) ?? .unknown {
        case .media: media
        case .share: shareFolder
        case .ssl: ssl
        case .localApps: localApps
        case .unknown: folder.prefix(1).uppercased() + folder.dropFirst()
        }
    }
}
