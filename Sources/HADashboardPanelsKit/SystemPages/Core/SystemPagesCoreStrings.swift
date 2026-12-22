import Foundation
import HADashboardUIKit

/// The words of the core's settings pages of this folder (logs, the home's information, restart,
/// system information, labs, entity id format, AI), in English: the frontend's
/// (`src/translations/en.json`), key by key. A value with arguments is a function of them.
///
/// What the older system pages already say (`DashboardSystemStrings`) is read from there.
public struct SystemPagesCoreStrings {
    // MARK: Logs (`ui.panel.config.logs.*`)

    /// `ui.panel.config.logs.log_provider`
    public var logsProvider = "Log provider"
    /// `ui.panel.config.logs.show_condensed_logs`
    public var logsShowCondensed = "Show condensed logs"
    /// `ui.panel.config.logs.download_logs`
    public var logsDownload = "Download logs"
    /// `ui.panel.config.logs.select_number_of_lines`
    public var logsSelectNumberOfLines = "Select number of lines to download"
    /// `ui.panel.config.logs.lines`
    public var logsLines = "Lines"
    /// `ui.common.download`
    public var download = "Download"
    /// `ui.panel.config.logs.no_errors`
    public var logsNoErrors = "No errors have been reported"
    /// `ui.panel.config.logs.no_issues_search`: "No issues found for search term ''{term}''"
    public var logsNoIssuesSearch: (_ term: String) -> String = { "No issues found for search term '\($0)'" }
    /// `ui.panel.config.logs.no_issues_integration`: "No issues found for {integration}"
    public var logsNoIssuesIntegration: (_ integration: String) -> String = { "No issues found for \($0)" }
    /// `ui.panel.config.logs.no_issues_filters`
    public var logsNoIssuesFilters = "No issues match the selected filters"
    /// `ui.panel.config.logs.failed_get_logs`: "Failed to get {provider} logs, {error}"
    public var logsFailedGetLogs: (_ provider: String, _ error: String) -> String = {
        "Failed to get \($0) logs, \($1)"
    }

    /// `ui.panel.config.logs.log_file_disabled.environment`
    public var logsFileDisabledEnvironment = "Home Assistant is not writing a log file because "
        + "HA_DISABLE_LOG_FILE is set. Raw log view and log download are unavailable."
    /// `ui.panel.config.logs.provider_not_found`
    public var logsProviderNotFound = "Log provider not found"
    /// `ui.panel.config.logs.provider_not_available`: "Logs for ''{provider}'' are not available
    /// on your system."
    public var logsProviderNotAvailable: (_ provider: String) -> String = {
        "Logs for '\($0)' are not available on your system."
    }

    /// `ui.panel.config.integrations.config_entry.live_log.waiting`: what the raw log of the picked
    /// integrations says until a line comes.
    public var logsIntegrationWaiting: (_ integration: String) -> String = {
        "Waiting for log messages from \($0)…"
    }

    /// `ui.panel.config.integrations.config_entry.live_log.unsupported`
    public var logsIntegrationUnsupported = "This version of Home Assistant can't stream the log."

    /// `ui.panel.config.logs.live`
    public var logsLive = "Live"
    /// `ui.components.subpage-data-table.filters`
    public var filters = "Filters"
    /// `ui.components.subpage-data-table.clear_filter`
    public var clearFilters = "Clear filter"

    // MARK: Home information (`ui.panel.config.core.section.core.*`)

    /// `ui.common.edit`: what leads to the home zone's editor, under "Location".
    public var edit = "Edit"
    /// `ui.common.save`
    public var save = "Save"
    /// `ui.panel.config.core.section.core.core_config.update_units_label`
    public var generalUpdateUnitsLabel = "Update the unit of all sensors"
    /// `…core_config.update_units_text_1`
    public var generalUpdateUnitsText1 = "The unit system has been changed, and the unit of some sensors like "
        + "distance and speed can be updated."
    /// `…core_config.update_units_text_2`
    public var generalUpdateUnitsText2 = "The unit of sensors where the unit has been edited from the UI or which "
        + "can't be edited from the UI will not be updated."
    /// `…core_config.update_units_text_3`
    public var generalUpdateUnitsText3 = "Note: The unit of temperature sensors is always updated."
    /// `…core_config.update_units_confirm_title`
    public var generalUpdateUnitsConfirmTitle = "The unit of sensors will be updated"
    /// `…core_config.update_units_confirm_text`
    public var generalUpdateUnitsConfirmText = "The unit system has been changed, and the unit of some sensors "
        + "like distance and speed will be updated."
    /// `…core_config.update_units_confirm_update`
    public var generalUpdateUnitsConfirmUpdate = "Update"
    /// `…core_config.find_currency_value`
    public var generalFindCurrencyValue = "Find my ISO code"

    // MARK: Restart (`ui.dialogs.restart.*`)

    /// `ui.dialogs.restart.heading`
    public var restartHeading = "Restart Home Assistant"
    /// `ui.dialogs.restart.more_options`
    public var restartMoreOptions = "More options"
    /// `ui.dialogs.restart.backup_in_progress`
    public var restartBackupInProgress = "A backup is currently being created. The action will automatically "
        + "proceed once the backup process is complete."
    /// `ui.dialogs.restart.upload_in_progress`
    public var restartUploadInProgress = "A backup upload is currently in progress. The action will automatically "
        + "proceed once the upload process is complete."
    /// `ui.dialogs.restart.restore_in_progress`
    public var restartRestoreInProgress = "A backup restore is currently in progress. The action will "
        + "automatically proceed once the restore process is complete."
    /// `ui.dialogs.restart.wait_for_backup`
    public var restartWaitForBackup = "Wait for the backup creation to finish"
    /// `ui.dialogs.restart.wait_for_upload`
    public var restartWaitForUpload = "Wait for backup upload to finish"
    /// `ui.dialogs.restart.wait_for_restore`
    public var restartWaitForRestore = "Wait for backup restore to finish"
    /// `ui.dialogs.restart.interrupt_automations`
    public var restartInterruptAutomations = "The following automations and scripts are currently running and will "
        + "be interrupted:"
    /// `ui.dialogs.restart.no_interrupt_automations`
    public var restartNoInterruptAutomations = "No automations or scripts are currently running."
    /// `ui.dialogs.restart.reload.title`
    public var restartReloadTitle = "Quick reload"
    /// `ui.dialogs.restart.reload.description`
    public var restartReloadDescription = "Loads new YAML configurations without a restart."
    /// `ui.dialogs.restart.reload.reloading`
    public var restartReloading = "Reloading configuration"
    /// `ui.dialogs.restart.reload.failed`
    public var restartReloadFailed = "Failed to reload configuration"
    /// `ui.dialogs.restart.<action>.title`
    public var restartTitle: (RestartAction) -> String = { action in
        switch action {
        case .restart: "Restart Home Assistant"
        case .reboot: "Reboot system"
        case .shutdown: "Shut down system"
        case .restartSafeMode: "Restart Home Assistant in safe mode"
        }
    }

    /// `ui.dialogs.restart.<action>.description`
    public var restartDescription: (RestartAction) -> String = { action in
        switch action {
        case .restart: "Interrupts all running automations and scripts."
        case .reboot: "Restarts the system running Home Assistant and all apps."
        case .shutdown: "Shuts down the system running Home Assistant and all apps."
        case .restartSafeMode:
            "Restarts Home Assistant without loading any custom integrations and community frontend modules."
        }
    }

    /// `ui.dialogs.restart.<action>.confirm_title`
    public var restartConfirmTitle: (RestartAction) -> String = { action in
        switch action {
        case .restart: "Restart Home Assistant?"
        case .reboot: "Reboot system?"
        case .shutdown: "Shut down system?"
        case .restartSafeMode: "Restart Home Assistant in safe mode?"
        }
    }

    /// `ui.dialogs.restart.<action>.confirm_description`
    public var restartConfirmDescription: (RestartAction) -> String = { action in
        switch action {
        case .restart: "All integrations will be reloaded."
        case .reboot: "This will reboot the complete system which includes Home Assistant and all apps."
        case .shutdown: "This will shut down the complete system which includes Home Assistant and all apps."
        case .restartSafeMode:
            "This will restart Home Assistant without loading any custom integrations and community frontend "
                + "modules."
        }
    }

    /// `ui.dialogs.restart.<action>.confirm_action`, or `confirm_action_backup` when a backup is
    /// waited for first.
    public var restartConfirmAction: (RestartAction, _ waitsForBackup: Bool) -> String = { action, waits in
        switch action {
        case .restart, .restartSafeMode: waits ? "Wait and restart" : "Restart"
        case .reboot: waits ? "Wait and reboot" : "Reboot"
        case .shutdown: waits ? "Wait and shut down" : "Shut down"
        }
    }

    /// `ui.dialogs.restart.<action>.failed`
    public var restartFailed: (RestartAction) -> String = { action in
        switch action {
        case .restart, .restartSafeMode: "Failed to restart Home Assistant"
        case .reboot: "Failed to reboot system"
        case .shutdown: "Failed to shut down system"
        }
    }

    /// `ui.dialogs.restart.<action>.action_toast`: what is said while the host goes away.
    public var restartHostActionProgress: (RestartAction) -> String = { action in
        action == .shutdown ? "Shutting down system" : "Rebooting system"
    }

    // MARK: System information and startup times (`ui.panel.config.repairs.*`, `ui.dialogs.*`)

    /// `ui.panel.config.repairs.system_information`
    public var systemInformation = "System information"
    /// `ui.panel.config.repairs.integration_startup_time`
    public var integrationStartupTime = "Integration startup times"
    /// `ui.dialogs.unhealthy.title`
    public var unhealthyTitle = "Your installation is unhealthy"
    /// `ui.dialogs.unsupported.title`
    public var unsupportedTitle = "You are running an unsupported installation"
    /// `ui.panel.config.common.learn_more`
    public var learnMore = "Learn more"
    /// `ui.panel.config.system_health.core_stats`
    public var coreStats = "Core metrics"
    /// `ui.panel.config.system_health.supervisor_stats`
    public var supervisorStats = "Supervisor metrics"
    /// `ui.panel.config.system_health.cpu_usage`
    public var cpuUsage = "Processor usage"
    /// `ui.panel.config.system_health.ram_usage`
    public var ramUsage = "Memory usage"
    /// `ui.panel.config.info.system_health.manage`
    public var healthManage = "Manage"
    /// `ui.panel.config.info.system_health.more_info`
    public var healthMoreInfo = "more info"
    /// `ui.panel.config.repairs.copy`
    public var healthCopy = "Copy"
    /// `ui.common.copied_clipboard`
    public var copiedToClipboard = "Copied to clipboard"

    public init() {}
}
