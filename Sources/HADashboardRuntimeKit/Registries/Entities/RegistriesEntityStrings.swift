import Foundation

/// The words of the entity settings. English by default, as the frontend writes them
/// (`src/translations/en.json`): `ui.dialogs.entity_registry.editor.*` unless said otherwise.
public struct RegistriesEntityStrings: Sendable {
    // MARK: The settings (`ui.dialogs.entity_registry.*`)

    /// `ui.dialogs.entity_registry.settings`.
    public var settings = "Settings"
    /// `ui.dialogs.entity_registry.no_unique_id`, with the link's words in place.
    public var noUniqueId: @Sendable (_ entityId: String, _ link: String) -> String = { entityId, link in
        "This entity ('\(entityId)') does not have a unique ID, therefore its settings cannot be managed from "
            + "the UI. See the \(link) for more detail."
    }

    /// `ui.dialogs.entity_registry.faq`.
    public var faq = "documentation"
    public var name = "Name"
    public var mainEntity: @Sendable (_ device: String) -> String = { "Main entity of the device (\($0))" }
    public var mainEntityDescription = "Represents the device's main function and has no separate name."
    public var restoreName = "Restore default name"
    public var icon = "Icon"
    public var defaultCode = "Default code"
    public var defaultCodeError = "Code does not match code format"
    public var calendarColor = "Calendar color"
    public var associatedZone = "Associated zone"
    public var entityId = "Entity ID"
    public var restoreEntityId = "Restore entity ID"
    public var unitOfMeasurement = "Unit of measurement"
    public var precision = "Display precision"
    public var precisionDefault: @Sendable (_ value: String) -> String = { "Default (\($0))" }
    /// `editor.device_class`: what a switch is shown as.
    public var showAs = "Show as"
    public var type = "Type"
    public var typeDefault: @Sendable (_ type: String) -> String = { "Default (\($0))" }
    /// `editor.device_classes.<domain>.<device class>`.
    public var deviceClassName: @Sendable (_ domain: String, _ deviceClass: String) -> String = {
        RegistriesEntityStrings.englishDeviceClassName(domain: $0, deviceClass: $1)
    }

    /// What a domain is called (`component.<domain>.title`), for a type its integration left open.
    public var domainName: @Sendable (_ domain: String) -> String = { domain in
        switch domain {
        case "binary_sensor": "Binary sensor"
        case "cover": "Cover"
        case "switch": "Switch"
        default: domain
        }
    }

    public var unavailable = "This entity is unavailable."
    public var enabledLabel = "Enabled"
    public var enabledCause: @Sendable (_ cause: String) -> String = { "Cannot change status. Disabled by \($0)." }
    public var visibleLabel = "Visible"
    public var hiddenCause: @Sendable (_ cause: String) -> String = { "Hidden by \($0)." }
    public var deviceDisabled = "The device of this entity is disabled."
    public var entityDisabled = "This entity is disabled."
    public var enableEntity = "Enable"
    public var enabledDescription = "Disabled entities will not be added to Home Assistant."
    public var enabledDelayConfirm: @Sendable (_ delay: Int) -> String = {
        "The enabled entities will be added to Home Assistant in \($0) seconds"
    }

    public var enabledRestartConfirm = "Restart Home Assistant to finish enabling the entities"
    public var hiddenExplanation =
        "Hidden entities will not be included in auto-populated dashboards or when their area, device or label "
            + "is referenced. Their history is still tracked and you can still interact with them with actions."
    public var delete = "Delete"
    public var confirmDeleteTitle = "Delete entity"
    public var confirmDelete: @Sendable (_ name: String) -> String = {
        "Deleting \"\($0)\" is an irreversible action. Are you sure you want to continue?"
    }

    public var confirmDeleteRelated: @Sendable (_ items: String) -> String = {
        "This entity is part of \($0). If you delete it, you will need to update those manually."
    }

    /// `editor.confirm_delete_count.<domain>`: "1 automation", "2 automations".
    public var confirmDeleteCount: @Sendable (_ domain: RegistriesEntityRelatedDomain, _ count: Int) -> String = {
        let noun = switch $0 {
        case .automation: "automation"
        case .script: "script"
        case .group: "group"
        case .scene: "scene"
        case .unknown: ""
        }
        return $1 == 1 ? "\($1) \(noun)" : "\($1) \(noun)s"
    }

    public var update = "Update"
    public var useDeviceArea = "Use device area"
    public var useDeviceAreaConfirmTitle = "Use the area of the device?"
    public var useDeviceAreaConfirmText: @Sendable (_ area: String) -> String = {
        "This entity is in \($0). As a main entity, it will use the area of its device instead."
    }

    /// `editor.use_device_area_required`, with the link's words in place.
    public var useDeviceAreaRequired: @Sendable (_ link: String) -> String = {
        "A main entity always uses the area of its device. You can \($0) in the device settings."
    }

    /// `editor.change_device_settings`, with the link's words in place.
    public var changeDeviceSettings: @Sendable (_ link: String) -> String = { "You can \($0) in the device settings" }
    public var changeDeviceAreaLink = "change the device area"
    public var changeDeviceNameLink = "change the device name"
    public var openDeviceSettings = "Open device settings"
    public var configureState: @Sendable (_ integration: String) -> String = { "\($0) options" }
    public var configureStateSecondary: @Sendable (_ integration: String) -> String = { "Specific settings for \($0)" }
    /// `ui.panel.config.dashboard.voice_assistants.main`.
    public var voiceAssistants = "Voice assistants"
    public var noAliases = "Configure aliases and expose settings for voice assistants"
    /// `config_entry.disabled_by.*`.
    public var disabledByName: @Sendable (_ cause: RegistryDisabler) -> String = { cause in
        switch cause {
        case .user: "User"
        case .integration: "Integration"
        case .configEntry: "Config entry"
        case .device: "Device"
        case .hass, .unknown: cause.rawValue
        }
    }

    /// `config_entry.hidden_by.*`.
    public var hiddenByName: @Sendable (_ cause: RegistriesEntityHider) -> String = { cause in
        switch cause {
        case .user: "User"
        case .integration: "Integration"
        case .device: "Device"
        case .unknown: cause.rawValue
        }
    }

    /// `ui.panel.config.entities.picker.unnamed_entity`.
    public var unnamedEntity = "Unnamed entity"

    // MARK: Voice assistants (`ui.dialogs.voice-settings.*`, `ui.dialogs.aliases.*`)

    public var exposeHeader = "Expose"
    public var aliasesHeader = "Aliases"
    public var aliasesDescription = "Aliases are the names voice assistants use for this entity."
    public var aliasesDescriptionAssist = "Assist uses all aliases equally."
    public var aliasesDescriptionAlexa = "Amazon Alexa uses only the first alias."
    public var aliasesDescriptionGoogle =
        "Google Home uses the first alias as the main name and the rest as alternatives."
    /// `voice-settings.aliases_no_unique_id`, with the link's words in place.
    public var aliasesNoUniqueId: @Sendable (_ link: String) -> String = {
        "Aliases are not supported for entities without a unique ID. See the \($0) for more detail."
    }

    public var entityNameAliasDescription = "Default name. When enabled, it is used as the first alias."
    /// `ui.dialogs.aliases.label`.
    public var aliasLabel = "Alias"
    /// `ui.dialogs.aliases.remove`.
    public var aliasRemove = "Remove alias"
    /// `ui.dialogs.aliases.no_aliases`.
    public var aliasesNone = "No aliases have been added yet"
    /// What the frontend calls each assistant (`voiceAssistants` of `src/data/expose.ts`): a
    /// product's name, not translated.
    public var assistantName: @Sendable (_ assistant: VoiceAssistant) -> String = { assistant in
        switch assistant {
        case .assist: "Assist"
        case .alexa: "Amazon Alexa"
        case .googleAssistant: "Google Home"
        case .unknown: assistant.rawValue
        }
    }

    public init() {}

    /// `editor.device_classes.*` in English: every class the type select offers has its words
    /// there, and they are the class's own name spelled out.
    public static func englishDeviceClassName(domain: String, deviceClass: String) -> String {
        if domain == "cover", deviceClass == "garage" {
            return "Garage door"
        }
        let words = deviceClass.replacingOccurrences(of: "_", with: " ")
        return words.prefix(1).uppercased() + words.dropFirst()
    }
}
