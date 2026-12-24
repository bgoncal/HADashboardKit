import Foundation

/// The words of the blueprints' pages. English by default, as the frontend writes them
/// (`ui.panel.config.blueprint.*`, and `ui.panel.config.automation.editor.blueprint.*` for the
/// form that asks a blueprint's inputs).
public struct AutomationsBlueprintStrings: Sendable {
    /// `blueprint.caption`.
    public var title = "Blueprints"
    /// `blueprint.overview.introduction`.
    public var introduction = "The blueprint configuration allows you to import and manage your blueprints."
    /// `blueprint.overview.learn_more`.
    public var learnMore = "Learn more about using blueprints"
    /// `blueprint.overview.types.automation`.
    public var typeAutomation = "Automation"
    /// `blueprint.overview.types.script`.
    public var typeScript = "Script"
    /// `blueprint.overview.types_plural.automation`.
    public var typeAutomationPlural = "automations"
    /// `blueprint.overview.types_plural.script`.
    public var typeScriptPlural = "scripts"
    /// `blueprint.overview.error`.
    public var couldNotBeLoaded: @Sendable (_ path: String) -> String = { "\($0) could not be loaded" }
    /// `blueprint.overview.used_count`.
    public var usedCount: @Sendable (_ count: Int) -> String = { count in
        switch count {
        case 0: "Not in use"
        case 1: "Used once"
        default: "Used \(count) times"
        }
    }

    /// `blueprint.overview.blueprint_in_use_title`.
    public var inUseTitle = "This blueprint is in use and cannot be deleted"
    /// `blueprint.overview.blueprint_in_use_text`, the list of what uses it under it.
    public var inUseText: @Sendable (_ typePlural: String) -> String = {
        "Please remove all below \($0) that use this blueprint before deleting it."
    }

    /// `blueprint.overview.blueprint_in_use_view_automation`.
    public var inUseViewAutomations = "View automations"
    /// `blueprint.overview.blueprint_in_use_view_script`.
    public var inUseViewScripts = "View scripts"
    /// `blueprint.overview.confirm_delete_title`.
    public var confirmDeleteTitle = "Delete blueprint?"
    /// `blueprint.overview.confirm_delete_text`.
    public var confirmDeleteText: @Sendable (_ name: String) -> String = { "\($0) will be permanently deleted." }
    /// `blueprint.overview.delete_check_failed_title`.
    public var deleteCheckFailedTitle = "Unable to check blueprints"
    /// `blueprint.overview.delete_check_failed`.
    public var deleteCheckFailed = "The usage of some selected blueprints could not be verified. "
        + "Check system logs for more information."
    /// `blueprint.overview.delete_failed_title`.
    public var deleteFailedTitle = "Delete failed"
    /// `blueprint.overview.add_blueprint`.
    public var importBlueprint = "Import blueprint"
    /// `automation.editor.blueprint.no_blueprints`.
    public var noBlueprints = "You don't have any blueprints"
    /// `blueprint.overview.create_automation`.
    public var createAutomation = "Create automation"
    /// `blueprint.overview.create_script`.
    public var createScript = "Create script"
    /// `blueprint.overview.view_automation`.
    public var viewAutomations = "Show automations using this blueprint"
    /// `blueprint.overview.view_script`.
    public var viewScripts = "Show scripts using this blueprint"
    /// `blueprint.overview.delete_blueprint`.
    public var deleteBlueprint = "Delete blueprint"
    /// `blueprint.overview.share_blueprint`.
    public var shareBlueprint = "Share blueprint"
    /// `blueprint.overview.share_blueprint_no_url`.
    public var shareBlueprintNoURL = "Unable to share blueprint: no source URL"
    /// `blueprint.overview.re_import_blueprint`.
    public var reImportBlueprint = "Re-import blueprint"
    /// `blueprint.overview.re_import_blueprint_no_url`.
    public var reImportBlueprintNoURL = "Unable to re-import blueprint: no source URL"
    /// `blueprint.overview.re_import_confirm_title`.
    public var reImportConfirmTitle = "Re-import blueprint"
    /// `blueprint.overview.re_import_confirm_action`.
    public var reImportConfirmAction = "Re-import"
    /// `blueprint.overview.re_import_error_source_not_found`.
    public var reImportSourceNotFound = "Unable to re-import the blueprint: source not found."
    /// `blueprint.overview.re_import_error_save`.
    public var reImportSaveError: @Sendable (_ error: String) -> String = {
        "Unable to re-import the blueprint: \($0)."
    }

    /// `blueprint.overview.re_import_success`.
    public var reImportSuccess: @Sendable (_ name: String) -> String = {
        "\($0) has been successfully re-imported."
    }

    /// `blueprint.overview.discover_more`.
    public var discoverMore = "Discover more blueprints"
    /// The data table's search field.
    public var search = "Search"
    /// What the list says when nothing matches the search.
    public var noResults = "No results"
    /// What the list says when the blueprints could not be read.
    public var loadFailed = "The blueprints could not be loaded."

    // MARK: Creating (`automation.dialog_new.*`, `script.dialog_new.*`)

    /// `automation.dialog_new.create_empty`.
    public var createEmptyAutomation = "Create new automation"
    /// `automation.dialog_new.create_empty_description`.
    public var createEmptyAutomationDescription = "Start with an empty automation from scratch"
    /// `script.dialog_new.create_empty`.
    public var createEmptyScript = "Create new script"
    /// `script.dialog_new.create_empty_description`.
    public var createEmptyScriptDescription = "Start with an empty script from scratch"
    /// `automation.dialog_new.create_blueprint`.
    public var createFromBlueprint = "Create from blueprint"
    /// `automation.dialog_new.create_blueprint_description`.
    public var createFromBlueprintDescription = "Discover community blueprints"
    /// `automation.dialog_new.no_blueprints_match_search`.
    public var noMatchingBlueprints = "No matching blueprints"

    // MARK: Import (`blueprint.add.*`)

    /// `blueprint.add.header`.
    public var importHeader = "Import a blueprint"
    /// `blueprint.add.import_header`.
    public var importName: @Sendable (_ name: String) -> String = { "Blueprint '\($0)'" }
    /// `blueprint.add.import_introduction`.
    public var importIntroduction = "Import blueprints of other users from GitHub and the community forums by "
        + "pasting the address below."
    /// `blueprint.add.community_forums`.
    public var communityForums = "View blueprints on the community forums"
    /// `blueprint.add.url`.
    public var address = "Blueprint address"
    /// `blueprint.add.raw_blueprint`.
    public var rawBlueprint = "Blueprint content"
    /// `blueprint.add.raw_blueprint_description`.
    public var rawBlueprintDescription = "Check the code before you import it."
    /// `blueprint.add.view_raw_blueprint`.
    public var viewRawBlueprint = "View"
    /// `blueprint.add.view_raw_blueprint_label`.
    public var viewRawBlueprintLabel = "View blueprint content"
    /// `blueprint.add.import_btn`.
    public var preview = "Preview"
    /// `blueprint.add.save_btn`.
    public var save = "Import blueprint"
    /// `blueprint.add.save_btn_override`.
    public var saveOverride = "Override blueprint"
    /// `blueprint.add.override_title`.
    public var overrideTitle = "This blueprint already exists"
    /// `blueprint.add.override_description`.
    public var overrideDescription = "Importing it will override the existing blueprint. If the updated blueprint "
        + "is not compatible, it can break your automations. Automations will have to be adjusted manually."
    /// `blueprint.add.error_no_url`.
    public var errorNoURL = "Please enter the blueprint address."
    /// `blueprint.add.source_warning_title`.
    public var sourceWarningTitle = "Review this blueprint source"
    /// `blueprint.add.source_warning_description`.
    public var sourceWarningDescription = "This blueprint is not imported from GitHub or an official Home "
        + "Assistant website. Only continue if you trust this source."
    /// `blueprint.add.unsupported_blueprint`.
    public var unsupportedBlueprint = "This blueprint is not supported"
    /// `blueprint.add.file_name`.
    public var fileName = "Blueprint path"
    /// `ui.common.cancel`.
    public var cancel = "Cancel"
    /// `ui.common.close`.
    public var close = "Close"
    /// `ui.common.delete`.
    public var delete = "Delete"
    /// `ui.common.ok`.
    public var ok = "OK"
    /// `ui.common.help`.
    public var help = "Help"
    /// What is said when the server answered with an error and no message.
    public var failed = "Something went wrong. Try again."

    // MARK: A blueprint's inputs (`automation.editor.blueprint.*`)

    /// `automation.editor.blueprint.no_inputs`.
    public var noInputs = "This blueprint doesn't have any inputs."
    /// What the frontend says of a blueprint the server could not read, before its error.
    public var errorInBlueprint: @Sendable (_ error: String) -> String = {
        "There is an error in this Blueprint: \($0)"
    }

    // MARK: A blueprint's own page

    /// `automation.dialog_new.blueprint_source.author`.
    public var sourceAuthor: @Sendable (_ author: String) -> String = { "By \($0)" }
    /// `automation.dialog_new.blueprint_source.local`.
    public var sourceLocal = "By you"
    /// `automation.dialog_new.blueprint_source.community`.
    public var sourceCommunity = "By the community"
    /// `automation.dialog_new.blueprint_source.homeassistant`.
    public var sourceHomeAssistant = "By Home Assistant"
    /// `blueprint.overview.headers.file_name`.
    public var fileNameHeader = "File name"
    /// The inputs a blueprint asks for, on its own page.
    public var inputs = "Inputs"
    /// What a blueprint's own page says for a path the server has no blueprint under.
    public var notFound = "This blueprint could not be found."

    public init() {}

    /// `blueprint.overview.types.*`.
    public func type(_ domain: AutomationsItemDomain) -> String {
        switch domain {
        case .automation: typeAutomation
        case .script: typeScript
        case .unknown: ""
        }
    }

    /// `blueprint.overview.types_plural.*`.
    public func typePlural(_ domain: AutomationsItemDomain) -> String {
        switch domain {
        case .automation: typeAutomationPlural
        case .script: typeScriptPlural
        case .unknown: ""
        }
    }

    /// Where a blueprint comes from, as the frontend's blueprint picker says it: its author when
    /// it names one, else by its source.
    public func source(of blueprint: Blueprint) -> String {
        if let author = blueprint.author, !author.isEmpty {
            return sourceAuthor(author)
        }
        switch blueprint.sourceType {
        case .local: return sourceLocal
        case .community, .unknown: return sourceCommunity
        case .homeassistant: return sourceHomeAssistant
        }
    }
}
