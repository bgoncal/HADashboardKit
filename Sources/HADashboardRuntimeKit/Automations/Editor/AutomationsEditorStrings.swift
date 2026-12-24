import Foundation

/// The automation and script editors' own words: their bar, menu, sections and what they ask.
/// English by default, as the frontend writes them (`ui.panel.config.automation.editor.*`,
/// `ui.panel.config.automation.picker.*`, `ui.panel.config.script.editor.*`, `ui.common.*`).
public struct AutomationsEditorStrings: Sendable {
    public var save = "Save"
    public var cancel = "Cancel"
    public var delete = "Delete"
    public var duplicate = "Duplicate"
    public var rename = "Rename"
    public var add = "Add"
    public var enable = "Enable"
    public var disable = "Disable"
    public var ok = "OK"
    /// `ui.common.edit`: the row of an automation's, script's or scene's page that opens its editor.
    public var edit = "Edit"
    /// `picker.add_automation`, `script.picker.add_script`, `scene.picker.add_scene`.
    public var createAutomation = "Create automation"
    public var createScript = "Create script"
    public var createScene = "Create scene"
    public var moveUp = "Move up"
    public var moveDown = "Move down"
    public var leave = "Leave"
    public var stay = "Stay"
    /// What is said when the server answered with an error and no message.
    public var failed = "Something went wrong. Try again."

    /// `editor.default_name`.
    public var newAutomation = "New automation"
    /// `script.editor.default_name`.
    public var newScript = "New script"
    /// `editor.missing_name`.
    public var missingName = "Cannot save automation without a name"
    /// `editor.read_only`.
    public var automationReadOnly = "This automation cannot be edited from the UI, because it is not stored in the "
        + "automations.yaml file, or doesn't have an ID."
    /// `script.editor.read_only`.
    public var scriptReadOnly = "This script cannot be edited from the UI, because it is not stored in the "
        + "'scripts.yaml' file."
    /// `editor.unavailable`.
    public var automationUnavailable = "Automation is unavailable"
    /// `script.editor.unavailable`.
    public var scriptUnavailable = "Script is unavailable"
    /// `editor.disabled`.
    public var automationDisabled = "Automation is disabled"
    /// `editor.load_error_not_editable`.
    public var automationNotEditable = "Only automations in automations.yaml are editable."
    /// `script.editor.load_error_not_editable`.
    public var scriptNotEditable = "Only scripts inside scripts.yaml are editable."
    /// `editor.deprecated_migrated.title`.
    public var deprecatedTitle = "Deprecated options updated"
    /// `editor.deprecated_migrated.description`.
    public var deprecatedDescription = "This automation used deprecated options that have been automatically updated "
        + "to their new equivalents. Save the automation to apply the changes."
    /// `editor.confirm_take_control`.
    public var automationConfirmTakeControl = "You are viewing a preview of the automation config, do you want to "
        + "take control?"
    /// `script.editor.confirm_take_control`.
    public var scriptConfirmTakeControl = "You are viewing a preview of the script config, do you want to take control?"
    public var yes = "Yes"
    public var no = "No"

    // MARK: Menu

    /// `editor.show_info`.
    public var showInfo = "More info"
    /// `editor.run`.
    public var runActions = "Run actions"
    /// `script.picker.run_script`.
    public var runScript = "Run script"
    /// `editor.show_trace`.
    public var showTrace = "Traces"
    /// `editor.change_mode`.
    public var changeMode = "Change mode"
    /// `editor.migrate`.
    public var migrate = "Migrate"
    /// `editor.take_control`.
    public var takeControl = "Take control"
    /// `editor.edit_yaml`.
    public var editYAML = "Edit in YAML"
    /// `editor.edit_ui`.
    public var editUI = "Edit in visual editor"
    /// Goes on in the frontend's own editor; the app's own word.
    public var useWebEditor = "Use web editor"
    /// `picker.delete_confirm_title`.
    public var deleteAutomationTitle = "Delete automation?"
    /// `script.editor.delete_confirm_title`.
    public var deleteScriptTitle = "Delete script?"
    /// `picker.delete_confirm_text`.
    public var deleteText: @Sendable (_ name: String) -> String = { "\($0) will be permanently deleted." }
    /// `picker.migrate_automation`.
    public var migrateAutomationTitle = "Migrate automation?"
    /// `picker.migrate_automation_description`.
    public var migrateAutomationText = "You can migrate this automation, so it can be edited from the UI. After it is "
        + "migrated and you have saved it, you will have to manually delete your old automation from your "
        + "configuration. Do you want to migrate this automation?"
    /// `script.picker.migrate_script`.
    public var migrateScriptTitle = "Migrate script?"
    /// `script.picker.migrate_script_description`.
    public var migrateScriptText = "You can migrate this script, so it can be edited from the UI. After it is migrated "
        + "and you have saved it, you will have to manually delete your old script from your configuration. Do you "
        + "want to migrate this script?"

    // MARK: Leaving

    /// `editor.leave.unsaved_confirm_title`.
    public var unsavedTitle = "Save changes?"
    /// `editor.leave.unsaved_confirm_text`.
    public var unsavedAutomationText = "You have made some changes in this automation. You can save these changes, or "
        + "discard them and leave. You can't undo this action."
    public var unsavedScriptText = "You have made some changes in this script. You can save these changes, or discard "
        + "them and leave. You can't undo this action."
    /// `ui.common.discard`-like choice of the save dialog.
    public var discard = "Discard changes"

    // MARK: Name, description, mode

    /// `editor.alias`.
    public var alias = "Name"
    /// `editor.icon`.
    public var icon = "Icon"
    /// `editor.description.label`.
    public var descriptionLabel = "Description"
    /// `editor.description.placeholder`.
    public var descriptionPlaceholder = "Optional description"
    /// `editor.modes.label`.
    public var modeLabel = "Mode"
    public var modes: [String: String] = [
        "single": "Single", "restart": "Restart", "queued": "Queued", "parallel": "Parallel",
    ]
    public var modeDescriptions: [String: String] = [
        "single": "Do not start a new run. Issue a warning.",
        "restart": "Start a new run after first stopping the previous run.",
        "queued": "Start a new run after all previous runs complete.",
        "parallel": "Start a new, independent run in parallel with previous runs.",
    ]
    /// `editor.max.queued`.
    public var maxQueued = "Queue length"
    /// `editor.max.parallel`.
    public var maxParallel = "Max number of parallel runs"

    // MARK: Sections

    /// `editor.triggers.header`.
    public var triggersHeader = "When"
    /// `editor.conditions.header`.
    public var conditionsHeader = "And if"
    /// `editor.actions.header`.
    public var actionsHeader = "Then do"
    /// `script.editor.sequence`.
    public var sequenceHeader = "Sequence"
    /// `ui.common.optional`, after the header of a list that may stay empty: "And if (optional)".
    public var optional = "optional"
    /// `editor.triggers.description`.
    public var triggersDescription = "A trigger is a specific event happening in or around your home, for example: "
        + "'When the sun sets'. Any trigger added here will start your automation."
    /// `editor.conditions.description`.
    public var conditionsDescription: @Sendable (_ user: String) -> String = {
        "All conditions added here need to be satisfied for the automation to run. A condition can be satisfied "
            + "or not at any given time, for example: 'If \($0) is home'. You can use building blocks to create "
            + "more complex conditions."
    }

    /// `editor.actions.description`.
    public var actionsDescription = "All actions added here will be performed in sequence when the automation runs. "
        + "An action usually controls one of your areas, devices, or entities, for example: 'Turn on the lights'. "
        + "You can use building blocks to create more complex sequences of actions."
    /// `editor.triggers.add`.
    public var addTrigger = "Add trigger"
    /// `editor.conditions.add`.
    public var addCondition = "Add condition"
    /// `editor.actions.add`.
    public var addAction = "Add action"
    /// `editor.blueprint.header`.
    public var blueprintHeader = "Blueprint"
    /// `editor.blueprint.blueprint_to_use`.
    public var blueprintToUse = "Blueprint to use"
    /// `editor.blueprint.no_blueprints`.
    public var noBlueprints = "You don't have any blueprints"
    /// `editor.blueprint.no_inputs`.
    public var noInputs = "This blueprint doesn't have any inputs."
    /// A script's fields (`script.editor.field.fields`).
    public var fieldsHeader = "Fields"
    /// `script.editor.field.add_field`.
    public var addField = "Add field"
    /// `script.editor.field.key`.
    public var fieldKey = "Field key"
    /// `script.editor.field.name`.
    public var fieldName = "Name"
    /// `script.editor.field.description`.
    public var fieldDescription = "Description"
    /// `script.editor.field.required`.
    public var fieldRequired = "Required"
    /// `script.editor.field.selector`.
    public var fieldSelector = "Selector"

    // MARK: Rows

    /// `editor.triggers.id`.
    public var triggerId = "Trigger ID"
    /// `editor.actions.continue_on_error`.
    public var continueOnError = "Continue on error"
    /// `editor.actions.continue_on_error_description`.
    public var continueOnErrorDescription = "If this action fails, the next action will still run."
    /// `editor.actions.disabled`.
    public var disabled = "Disabled"
    /// `editor.actions.run`.
    public var runAction = "Run action"
    /// `editor.actions.run_action_success`.
    public var runActionSuccess = "Action ran successfully"
    /// `editor.actions.run_action_error`.
    public var runActionError = "Error running action"
    /// `editor.conditions.test`.
    public var testCondition = "Test"
    /// `editor.conditions.testing_pass`.
    public var conditionPasses = "Condition passes"
    /// `editor.conditions.testing_error`.
    public var conditionFails = "Condition did not pass"
    /// `editor.conditions.invalid_condition`.
    public var invalidCondition = "Invalid condition configuration"
    /// `editor.actions.invalid_action`.
    public var invalidAction = "Invalid action"
    /// `editor.triggers.unsupported_platform`.
    public var unsupportedTrigger: @Sendable (_ platform: String) -> String = {
        "No visual editor support for platform: \($0)"
    }

    /// `editor.conditions.unsupported_condition`.
    public var unsupportedCondition: @Sendable (_ condition: String) -> String = {
        "No visual editor support for condition: \($0)"
    }

    /// `editor.actions.unsupported_action`.
    public var unsupportedAction = "No visual editor support for this action"
    /// Under YAML that does not read.
    public var invalidYAML = "This is not valid YAML."
    /// `editor.errors.save_failed`.
    public var saveFailed: @Sendable (_ problems: String) -> String = { "Saving failed: \($0)" }
    /// `editor.errors.problems_found`.
    public var problemsFound: @Sendable (_ count: Int) -> String = {
        $0 == 1 ? "1 problem found" : "\($0) problems found"
    }

    public init() {}
}
