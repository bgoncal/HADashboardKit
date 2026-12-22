import Foundation

/// The words of the helper forms (toggle, button, date and time, number, dropdown, text, counter,
/// timer, schedule). English by default, as the frontend writes them (`src/translations/en.json`):
/// `ui.dialogs.helper_settings.*` and `ui.panel.config.helpers.*`.
public struct RegistriesHelperStrings: Sendable {
    // MARK: The dialog and the settings tab

    /// `ui.panel.config.helpers.types.*`, by the helper's domain.
    public var typeName: @Sendable (_ domain: HelperDomain) -> String = { domain in
        switch domain {
        case .inputBoolean: "Toggle"
        case .inputButton: "Button"
        case .inputText: "Text"
        case .inputNumber: "Number"
        case .inputDatetime: "Date and/or time"
        case .inputSelect: "Dropdown"
        case .counter: "Counter"
        case .timer: "Timer"
        case .schedule: "Schedule"
        }
    }

    /// `ui.panel.config.helpers.dialog.create_platform`.
    public var createPlatform: @Sendable (_ platform: String) -> String = { "Create \($0)" }
    /// `ui.panel.config.helpers.dialog.create`.
    public var create = "Create"
    /// `ui.dialogs.entity_registry.editor.update`.
    public var update = "Update"
    /// `ui.dialogs.entity_registry.editor.delete`.
    public var delete = "Delete"
    /// `ui.panel.config.helpers.picker.delete_confirm_title`.
    public var deleteConfirmTitle = "Delete helper?"
    /// `ui.panel.config.helpers.picker.delete_confirm_text`.
    public var deleteConfirmText: @Sendable (_ name: String) -> String = { "Are you sure you want to delete \($0)?" }
    /// `ui.panel.config.helpers.picker.delete_failed`.
    public var deleteFailed = "Failed to delete helper"
    /// `ui.dialogs.helper_settings.platform_not_loaded`.
    public var platformNotLoaded: @Sendable (_ platform: String) -> String = {
        "The \($0) integration is not loaded. Please add it to your configuration either by adding "
            + "'default_config:' or '\($0):'."
    }

    /// `ui.dialogs.helper_settings.yaml_not_editable`.
    public var yamlNotEditable =
        "The settings of this entity cannot be edited from the UI. Only entities set up from the UI are "
            + "configurable from the UI."
    /// `ui.dialogs.helper_settings.required_error_msg`.
    public var requiredError = "This field is required"
    /// `ui.panel.config.integrations.config_flow.error_saving_entity`.
    public var errorSavingEntity: @Sendable (_ error: String) -> String = { "Error updating entity: \($0)" }
    /// What the dialog says went wrong when the helper's entity is not in the registry.
    public var entityNotFound = "Entity not found"
    /// `ui.panel.config.integrations.confirm_new`.
    public var confirmNew: @Sendable (_ integration: String) -> String = { "Do you want to set up \($0)?" }

    // MARK: Every form (`generic.*`)

    public var name = "Name"
    public var icon = "Icon"
    public var moreOptions = "More options"
    /// `ui.components.area-picker.area`.
    public var area = "Area"

    // MARK: Toggle (`input_boolean.*`)

    public var booleanInitial = "Each time Home Assistant starts"
    public var booleanInitialHelper = "Changing this does not affect the toggle right now."
    public var booleanRestore = "Restore previous state"
    public var booleanTurnOn = "Turn on"
    public var booleanTurnOff = "Turn off"

    // MARK: Date and time (`input_datetime.*`)

    public var datetimeMode = "What do you want to input"
    public var datetimeDate = "Date"
    public var datetimeTime = "Time"
    public var datetimeBoth = "Date and time"

    // MARK: Text (`input_text.*`)

    public var textMin = "Minimum length"
    public var textMax = "Maximum length"
    public var textMode = "Display mode"
    public var textText = "Text"
    public var textPassword = "Password"
    public var textPattern = "Regex pattern"
    public var textPatternHelper = "Used for client-side validation"

    // MARK: Number (`input_number.*`)

    public var numberMin = "Minimum value"
    public var numberMax = "Maximum value"
    public var numberMode = "Display mode"
    public var numberBox = "Input field"
    public var numberSlider = "Slider"
    public var numberStep = "Step size"
    public var numberUnit = "Unit of measurement"
    /// `ui.components.device-class-picker.device_class`.
    public var numberDeviceClass = "Device class"

    // MARK: Dropdown (`input_select.*`)

    public var selectOptions = "Options"
    public var selectAddOption = "Add option"
    public var selectRemoveOption = "Remove option"
    public var selectAdd = "Add"
    /// `input_select.confirm_delete.delete`.
    public var selectDeleteTitle = "Delete item"
    /// `input_select.confirm_delete.prompt`.
    public var selectDeletePrompt = "Do you want to delete this item?"
    /// `ui.common.move_up`.
    public var moveUp = "Move up"
    /// `ui.common.move_down`.
    public var moveDown = "Move down"

    // MARK: Counter (`counter.*`)

    public var counterMinimum = "Minimum value"
    public var counterMaximum = "Maximum value"
    public var counterInitial = "Initial value"
    public var counterStep = "Step size"
    public var counterRestore = "Restore the last known value when Home Assistant starts"

    // MARK: Timer (`timer.*`)

    public var timerDuration = "Duration"
    public var timerRestore = "Restore state and time when Home Assistant starts"

    // MARK: Schedule (`schedule.*`)

    public var schedule = "Schedule"
    public var scheduleNewBlock = "New time block"
    public var scheduleEditBlock = "Edit time block"
    public var scheduleStart = "Start"
    public var scheduleEnd = "End"
    public var scheduleDays = "Days"
    public var scheduleData = "Additional data"
    public var scheduleDataDescription =
        "Shown as attributes of the schedule entity while this time block is active."
    /// `schedule.block_label`.
    public var scheduleBlockLabel: @Sendable (_ day: String, _ from: String, _ to: String) -> String = {
        "\($0), \($1) to \($2)"
    }

    /// `schedule.block_label_with_data`.
    public var scheduleBlockLabelWithData: @Sendable (_ day: String, _ from: String, _ to: String) -> String = {
        "\($0), \($1) to \($2), with additional data"
    }

    /// `schedule.day_options`.
    public var scheduleDayOptions: @Sendable (_ day: String) -> String = { "Options for \($0)" }
    public var scheduleCopyDay = "Copy to other days"
    public var scheduleClearDay = "Clear day"
    /// `schedule.copy_day_title`.
    public var scheduleCopyDayTitle: @Sendable (_ day: String) -> String = { "Copy \($0)" }
    public var scheduleCopyDayTo = "Copy to"
    public var scheduleCopyDayReplace = "Existing time blocks on the selected days will be replaced."
    public var scheduleErrorInvalidTime = "Enter a valid start and end time."
    public var scheduleErrorEndBeforeStart = "The end time must be after the start time."
    public var scheduleErrorNoDays = "Select at least one day."
    /// `schedule.error_overlap`, the days already written as a list.
    public var scheduleErrorOverlap: @Sendable (_ days: String) -> String = {
        "This time block overlaps with another one on \($0)."
    }

    public var scheduleErrorData =
        "Additional data must be valid YAML with text, numbers, or true and false as values."
    /// `ui.common.apply`.
    public var apply = "Apply"
    /// `ui.common.copy`.
    public var copy = "Copy"

    public init() {}
}
