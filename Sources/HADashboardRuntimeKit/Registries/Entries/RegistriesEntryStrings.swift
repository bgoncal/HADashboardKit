import Foundation

/// The words of the integrations' entries' actions and the application credentials. English by
/// default, as the frontend writes them (`src/translations/en.json`).
public struct RegistriesEntryStrings: Sendable {
    // MARK: An entry's menu (`ui.panel.config.integrations.config_entry.*`)

    /// `ui.common.menu`.
    public var menu = "Menu"
    /// What each action of the menu is called: `reload`, `rename`, `copy`, `download_diagnostics`,
    /// `reconfigure`, `system_options`, `ui.common.enable`, `ui.common.disable`, `delete`.
    public var action: @Sendable (_ action: RegistriesConfigEntryAction) -> String = { action in
        switch action {
        case .reload: "Reload"
        case .rename: "Rename"
        case .copy: "Copy entry ID"
        case .diagnostics: "Download diagnostics"
        case .reconfigure: "Reconfigure"
        case .systemOptions: "System options"
        case .enable: "Enable"
        case .disable: "Disable"
        case .delete: "Delete"
        }
    }

    /// `ui.panel.config.integrations.rename_dialog`.
    public var renameDialog = "Edit the name of this config entry"
    /// `ui.panel.config.integrations.rename_input_label`.
    public var renameInputLabel = "Entry name"
    /// `ui.common.rename`: the title of the prompt that renames a sub-entry.
    public var rename = "Rename"
    /// `ui.common.copied_clipboard`.
    public var copied = "Copied to clipboard"
    /// `reload_confirm`.
    public var reloadConfirm = "The integration was reloaded"
    /// `reload_restart_confirm`.
    public var reloadRestartConfirm = "Restart Home Assistant to finish reloading this integration"
    /// `disable_confirm_title`.
    public var disableConfirmTitle: @Sendable (_ title: String) -> String = { "Disable \($0)?" }
    /// `disable_confirm_text`.
    public var disableConfirmText = "Its devices and entities will be disabled."
    /// `disable_error`.
    public var disableError = "Enabling or disabling of the integration failed"
    /// `disable_restart_confirm`.
    public var disableRestartConfirm = "Restart Home Assistant to finish disabling this integration"
    /// `enable_restart_confirm`.
    public var enableRestartConfirm = "Restart Home Assistant to finish enabling this integration"
    /// `delete_confirm_title`.
    public var deleteConfirmTitle: @Sendable (_ title: String) -> String = { "Delete \($0)?" }
    /// `delete_confirm_text`.
    public var deleteConfirmText = "Its devices and entities will be permanently deleted."
    /// `restart_confirm`.
    public var restartConfirm = "Restart Home Assistant to finish removing this integration"
    /// `application_credentials.delete_title`.
    public var credentialsDeleteTitle = "Application credentials"
    /// `application_credentials.delete_prompt`.
    public var credentialsDeletePrompt =
        "Would you like to also delete application credentials for this integration?"
    /// `application_credentials.delete_detail`.
    public var credentialsDeleteDetail =
        "If you delete them, you will need to enter credentials when setting up the integration again. If you "
            + "keep them, they will be used automatically when setting up the integration again or may be "
            + "accessed from the Application credentials menu."
    /// `application_credentials.delete_error_title`.
    public var credentialsDeleteError = "Deleting application credentials failed"
    /// `application_credentials.dismiss`.
    public var credentialsKeep = "Keep"
    /// What the menu of an integration's page that lists its entries is called
    /// (`config_entry.entries`, its plural).
    public var entries = "Entries"

    // MARK: System options (`ui.dialogs.config_entry_system_options.*`)

    /// `title`.
    public var systemOptionsTitle: @Sendable (_ integration: String) -> String = { "System options for \($0)" }
    public var enableNewEntitiesLabel = "Enable newly added entities"
    public var enableNewEntitiesDescription: @Sendable (_ integration: String) -> String = {
        "If newly discovered entities for \($0) should be automatically enabled."
    }

    public var enablePollingLabel = "Enable polling for changes"
    public var enablePollingDescription: @Sendable (_ integration: String) -> String = {
        "If Home Assistant should automatically poll \($0) entities for state changes."
    }

    /// `restart_home_assistant`.
    public var restartHomeAssistant = "You need to restart Home Assistant for your changes to take effect."
    /// `update`.
    public var systemOptionsUpdate = "Update"

    // MARK: Application credentials (`ui.panel.config.application_credentials.*`)

    /// `caption`.
    public var credentialsCaption = "Application credentials"
    /// `picker.add_application_credential`.
    public var credentialsAdd = "Add application credential"
    /// `picker.load_failed`.
    public var credentialsLoadFailed = "An unknown error occurred while loading application credentials."
    /// `ui.components.data-table.no-data`: what the table says when it is empty.
    public var credentialsNone = "No data"
    /// `picker.remove.confirm_title`.
    public var credentialRemoveTitle = "Delete application credential?"
    /// `picker.remove_selected.confirm_text`.
    public var credentialRemoveText = "Application credentials in use by an integration may not be deleted."
    /// `picker.remove_selected.error_title`.
    public var credentialRemoveError = "Deleting application credentials failed"
    /// `editor.caption`.
    public var credentialEditorCaption = "Add application credentials"
    /// `editor.description`.
    public var credentialEditorDescription =
        "OAuth is used to grant Home Assistant secure delegated access to information on other websites "
            + "without revealing your personal credentials."
    /// `editor.view_documentation`.
    public var credentialViewDocumentation = "View application credentials documentation"
    /// `editor.add`.
    public var credentialAdd = "Add"
    /// `editor.domain`, `picker.headers.application`.
    public var credentialIntegration = "Integration"
    /// `editor.name`, `picker.headers.name`.
    public var credentialName = "Name"
    /// `editor.client_id`, `picker.headers.client_id`.
    public var credentialClientId = "OAuth client ID"
    /// `editor.client_id_helper`.
    public var credentialClientIdHelper = "Public identifier of the OAuth application"
    /// `editor.client_secret`.
    public var credentialClientSecret = "OAuth client secret"
    /// `editor.client_secret_helper`.
    public var credentialClientSecretHelper = "Secret of the OAuth application"

    public init() {}
}
