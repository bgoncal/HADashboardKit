import Foundation

/// The words of the device page's actions and dialogs. English by default, as the frontend writes them
/// (`src/translations/en.json`).
public struct RegistriesDeviceStrings: Sendable {
    // MARK: The page's menu (`ui.panel.config.devices.*`)

    /// `edit_settings`.
    public var editSettings = "Edit settings"
    /// `ui.common.menu`.
    public var menu = "Menu"
    /// `ui.common.enable`.
    public var enable = "Enable"
    /// `unnamed_device`, with what the device is (`type.*`).
    public var unnamedDevice: @Sendable (_ type: String) -> String = { "Unnamed \($0)" }
    /// `type.device` and `type.service`.
    public var typeName: @Sendable (_ isService: Bool) -> String = { $0 ? "service" : "device" }
    /// `download_diagnostics`.
    public var downloadDiagnostics = "Download diagnostics"
    /// `download_diagnostics_integration`.
    public var downloadDiagnosticsIntegration: @Sendable (_ integration: String) -> String = {
        "Download \($0) diagnostics"
    }

    /// `delete_device`.
    public var deleteDevice = "Remove device"
    /// `delete_device_integration`.
    public var deleteDeviceIntegration: @Sendable (_ integration: String) -> String = {
        "Remove device from \($0)"
    }

    /// `confirm_delete_title`.
    public var confirmDeleteTitle = "Remove device?"
    /// `confirm_delete`.
    public var confirmDelete = "Are you sure you want to remove this device?"
    /// `confirm_delete_integration`.
    public var confirmDeleteIntegration: @Sendable (_ integration: String) -> String = {
        "Are you sure you want to remove this device from \($0)?"
    }

    /// `error_delete`.
    public var errorDelete = "Error removing device"
    /// `linked_devices.heading`.
    public var linkedDevicesHeading = "Linked devices"
    /// `linked_devices.description`.
    public var linkedDevicesDescription =
        "These devices share hardware with this device and are managed by other integrations."

    // MARK: The edit dialog (`ui.dialogs.device-registry-detail.*`)

    public var name = "Name"
    public var update = "Update"
    public var unknownError = "Unknown error"
    /// `enabled_label`, with what the device is.
    public var enabledLabel: @Sendable (_ type: String) -> String = { "Enable \($0)" }
    /// `enabled_cause`, with what the device is and what disabled it.
    public var enabledCause: @Sendable (_ type: String, _ cause: String) -> String = {
        "The \($0) is disabled by \($1)"
    }

    /// `enabled_description`.
    public var enabledDescription =
        "Disabled devices and services will not be shown and entities belonging to them will be disabled, too."
    /// `config_entry.disabled_by.*`: what disabled the device, as the dialog names it.
    public var disabledBy: @Sendable (_ disabler: RegistryDisabler) -> String = { disabler in
        switch disabler {
        case .user: "User"
        case .integration: "Integration"
        case .configEntry: "Config entry"
        case .device: "Device"
        case .hass, .unknown: disabler.rawValue
        }
    }

    /// `ui.panel.config.devices.confirm_disable_config_entry_title`.
    public var confirmDisableEntryTitle = "Disable config entry?"
    /// `ui.panel.config.devices.confirm_disable_config_entry_message`.
    public var confirmDisableEntryMessage: @Sendable (_ name: String) -> String = {
        "There are no more devices for the config entry \($0), do you want to disable the config entry instead?"
    }

    /// `ui.common.yes`.
    public var yes = "Yes"
    /// `ui.common.no`.
    public var no = "No"
    /// `ui.panel.config.devices.update_device_error`.
    public var updateDeviceError = "Updating the device failed"

    // MARK: The devices page

    /// `add_device`.
    public var addDevice = "Add device"

    // MARK: Related (`ui.panel.config.devices.automation.*`)

    /// `related_heading`.
    public var relatedHeading = "Related"
    /// `add_prompt` of `automations_scripts_or_scenes`, with what the device is.
    public var relatedNone: @Sendable (_ type: String) -> String = {
        "No automations, scripts or scenes have been added using this \($0) yet."
    }

    // MARK: Add to (`ui.dialogs.more_info_control.add_to.*`, `ui.panel.config.devices.*`)

    /// `add_to.item`.
    public var addTo = "Add to…"
    /// `add_to.title`.
    public var addToTitle: @Sendable (_ target: String) -> String = { "Add \($0) to…" }
    /// `devices.automation.automations_heading`.
    public var automationsHeading = "Automations"
    /// `devices.script.scripts_heading`.
    public var scriptsHeading = "Scripts"
    /// `devices.scene.scenes_heading`.
    public var scenesHeading = "Scenes"
    /// `add_to.action_options.*`.
    public var addToOption: @Sendable (_ option: RegistriesDeviceAddTo) -> String = { option in
        switch option {
        case .automationTrigger: "Create as a new trigger"
        case .automationCondition: "Create as a new condition"
        case .automationAction, .scriptAction: "Create as a new action"
        case .scene: "Create as a new scene"
        }
    }

    /// `devices.automation.{triggers,conditions,actions}.no_*`: what a device that offers none says.
    public var noAutomations: @Sendable (_ kind: RegistriesDeviceAutomationKind) -> String = { kind in
        switch kind {
        case .trigger: "No triggers"
        case .condition: "No conditions"
        case .action: "No actions"
        }
    }

    /// `ui.panel.config.automation.editor.unknown_entity`.
    public var unknownEntity = "unknown entity"

    public init() {}
}
