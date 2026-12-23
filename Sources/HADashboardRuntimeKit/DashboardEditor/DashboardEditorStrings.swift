import Foundation
import HADashboardKit

/// The words of the dashboard editor. English by default, as the frontend writes them in
/// `src/translations/en.json` (`ui.panel.lovelace.editor.*` unless said otherwise). Held by reference,
/// as the pages' other words are. Those marked as ours have no counterpart there.
public final class DashboardEditorStrings: @unchecked Sendable {
    // MARK: Common (`ui.common.*`)

    public var undo = "Undo"
    public var redo = "Redo"
    public var refresh = "Refresh"
    public var retry = "Retry"
    public var cancel = "Cancel"
    public var save = "Save"
    public var delete = "Delete"
    public var edit = "Edit"
    public var copy = "Copy"
    public var cut = "Cut"
    public var duplicate = "Duplicate"
    public var ok = "OK"
    public var leave = "Leave"
    public var stay = "Stay"
    public var successfullyDeleted = "Successfully deleted"
    public var deletingFailed = "Deleting failed"
    /// Ours: the dashboard cannot be read.
    public var failedToLoad = "Failed to load"

    // MARK: Bar (`editor.menu.*`, `ui.panel.lovelace.menu.*`)

    /// `ui.panel.lovelace.menu.configure_ui`.
    public var editDashboard = "Edit dashboard"
    /// `ui.panel.lovelace.menu.exit_edit_mode`.
    public var done = "Done"
    public var manageDashboards = "Manage dashboards"
    public var manageResources = "Manage resources"
    /// `edit_lovelace.edit_title`.
    public var editTitle = "Edit title"
    /// `edit_lovelace.header`.
    public var titleHeader = "Title of your dashboard"
    /// `edit_lovelace.explanation`.
    public var titleExplanation = "This title is shown above all your views in the dashboard."
    /// `edit_lovelace.title`.
    public var title = "Title"
    /// `yaml_unsupported`.
    public var yamlUnsupported = "The edit UI is not available when in YAML mode."
    /// `undo_redo_failed_to_apply_changes`.
    public var failedToApply: @Sendable (_ error: String) -> String = { "Unable to apply changes: \($0)" }

    // MARK: Saving

    /// `ui.panel.lovelace.editor.edit_view.saving_failed`.
    public var savingFailed = "Saving failed"
    /// Ours: what a failed save means for what was edited.
    public var savingFailedExplanation = "Your changes are kept here, but Home Assistant does not have them yet."
    /// `ui.panel.lovelace.externally_updated_toast.message`.
    public var changedElsewhere = "Dashboard updated in another session. Refreshing will discard your unsaved changes."
    /// Ours: the other answer to `changedElsewhere`, which the frontend does not give.
    public var keepMine = "Save mine instead"
    /// `edit_card.unsaved_changes`.
    public var unsavedChanges = "You have unsaved changes"
    /// `edit_card.confirm_cancel`.
    public var confirmCancel = "Are you sure you want to cancel?"
    /// Ours: what leaving with edits the server does not have means.
    public var leaveExplanation = "Home Assistant does not have your last changes. Leaving will discard them."

    // MARK: Cards (`edit_card.*`)

    public var addCard = "Add card"
    public var editCard = "Edit card"
    public var paste = "Paste"
    public var moveToView = "Move to view"
    public var changePosition = "Change card position"
    public var moveBack = "Decrease card position"
    public var moveForward = "Increase card position"
    /// `ui.common.move_up`, of a section.
    public var moveUp = "Move up"
    /// `ui.common.move_down`, of a section.
    public var moveDown = "Move down"
    /// `ui.components.resize-handle.move_left`, of a badge.
    public var moveLeft = "Move left"
    /// `ui.components.resize-handle.move_right`, of a badge.
    public var moveRight = "Move right"
    public var moreOptions = "More options"
    public var cardCopied = "Card copied to clipboard"
    public var cardCut = "Card cut to clipboard"
    public var cardPasteError = "Error while pasting card"
    public var cardReplaced = "Card replaced"
    /// `change_position.text`.
    public var changePositionText = "What position do you want to move your card to?"
    /// Ours: the frontend's button in a sidebar view has only an icon.
    public var moveToSidebar = "Move to sidebar"
    /// Ours, as `moveToSidebar`.
    public var moveToMainColumn = "Move to main column"
    /// `card.generic.paste`.
    public var pasteFromClipboard = "Paste from clipboard"
    /// Ours: a card or a badge was written without saying which.
    public var typeRequired = "A type is required."
    /// Ours: the YAML that was written cannot be read.
    public var invalidYAML = "This is not valid YAML."
    /// Ours: what the text field of a configuration is called.
    public var configuration = "YAML"
    /// Ours: how the thing will look, over its configuration.
    public var preview = "Preview"

    // MARK: Moving a card (`move_card.*`, `select_view.*`)

    public var moveCardHeader = "Choose a view to move the card to"
    public var moveCardStrategyTitle = "Impossible to move the card"
    public var moveCardStrategyText = "Moving a card to an auto-generated view is not supported."
    public var moveCardSuccess = "Card moved successfully"
    public var moveCardError = "Error while moving card"
    public var dashboard = "Dashboard"
    /// `panel.states`: the overview, where it is offered beside the other dashboards.
    public var overview = "Overview"
    public var viewsHeading: @Sendable (_ dashboard: String) -> String = { "Views of \($0)" }
    public var noConfig = "No config found."
    public var noViews = "No views in this dashboard."
    public var strategyView = "strategy"

    // MARK: Badges (`edit_badge.*`)

    /// `section.add_badge`.
    public var addBadge = "Add badge"
    public var editBadge = "Edit badge"
    public var badgeCopied = "Badge copied to clipboard"
    public var badgeCut = "Badge cut to clipboard"
    public var badgePasteError = "Error while pasting badge"

    // MARK: Sections (`section.*`, `create_section.*`, `edit_section.*`, `delete_section.*`)

    public var createSection = "Create section"
    public var manualSection = "Manual section"
    public var pasteSection = "Paste section"
    public var sectionSettings = "Section configuration"
    public var automaticSection = "Automatic section"
    public var defaultSectionTitle = "New section"
    public var sectionCopied = "Section copied to clipboard"
    public var sectionCut = "Section cut to clipboard"
    public var sectionPasteError = "Error while pasting section"
    public var deleteSection = "Delete section"
    public var deleteSectionText = "This section and all its content will be deleted."
    /// `section.edit_automatic`.
    public var editAutomaticSection = "Edit automatic section"
    public var convertToManual = "Convert to manual section"
    public var convertToManualText = "The section will no longer update on its own. In return, you get full control "
        + "over it: you can edit each card, reorder them, remove the ones you don't need, and add your own."
    public var convertToManualConfirm = "Convert"
    public var convertToManualError = "Error while converting section"
    /// `move_section.header`.
    public var moveSectionHeader = "Choose a view to move the section to"
    public var moveSectionErrorTitle = "Impossible to move the section"
    public var moveSectionErrorText = "Moving a section to a non-sections view is not supported."
    public var moveSectionSuccess = "Section moved successfully"
    public var moveSectionError = "Error while moving section"
    public var importedCards = "Imported cards"
    public var importedCardsDescription = "These cards are imported from another view. They will only be displayed in "
        + "edit mode. Move them into sections to display them in your view."

    // MARK: Header and footer (`edit_view_header.*`, `edit_view_footer.*`)

    public var addTitle = "Add title"
    public var addFooter = "Add footer"
    /// `edit_view_header.default_title`, with what `{user}` stands for in a template.
    public var defaultTitle = "# Hello {{ user }}\nAdd your text here, template variables are supported ✨"

    // MARK: Views (`edit_view.*`, `ui.panel.lovelace.views.*`)

    public var viewConfiguration = "View configuration"
    public var namedViewConfiguration: @Sendable (_ name: String) -> String = { "\($0) view configuration" }
    public var addView = "Add view"
    public var editView = "Edit view"
    public var deleteView = "Delete view"
    public var moveViewLeft = "Move view left"
    public var moveViewRight = "Move view right"
    public var layout = "Layout"
    public var layoutNames: [String: String] = [
        "sections": "Sections (default)", "masonry": "Masonry", "sidebar": "Sidebar", "panel": "Panel (single card)",
    ]
    public var showIconAndTitle = "Show icon and title"
    public var showIconAndTitleHelper = "Show both icon and text title."
    public var subview = "Subview"
    public var subviewHelper = "Subviews don't appear in tabs and have a back button."
    /// `card.generic.url`.
    public var url = "URL"
    public var urlHelper = "This value will become part of the URL path to open this view."
    /// `card.generic.icon`.
    public var icon = "Icon"
    /// `card.generic.theme`.
    public var theme = "Theme"
    public var sectionsSettings = "Sections view specific settings"
    public var maxColumns = "Max sections side by side"
    public var densePlacement = "Dense section placement"
    public var densePlacementHelper = "Will try to fill gaps with sections that fit the gap. This may make section "
        + "placement less predictable."
    public var topMargin = "Add additional space above"
    public var topMarginHelper = "Helps reveal more of the background"
    public var layoutCannotChange = "You cannot change your section view to an other type. Start from scratch with a "
        + "new view if you want to use another view type."
    public var sameURL = "You cannot save a view with the same URL as a different existing view."
    public var invalidURL = "URL contains invalid/reserved characters. Please enter a simple string only for the path "
        + "of this view."
    public var numberURL = "URL may not be a number."
    public var unnamedView = "Unnamed view"
    /// `edit_view.move_to_dashboard`.
    public var moveToDashboard = "Move to dashboard"
    /// `select_dashboard.header`.
    public var chooseDashboard = "Choose a dashboard"
    /// `select_dashboard.success`.
    public var moveViewSuccess = "View moved successfully"
    /// `select_dashboard.move_failed`.
    public var moveViewError = "Failed to move the view to the new dashboard, please try again."
    /// `select_dashboard.cannot_move_to_strategy`.
    public var moveViewToStrategy = "The view cannot be moved because the selected dashboard is auto-generated."
    /// `select_dashboard.get_config_failed`.
    public var dashboardConfigFailed = "Failed to load selected dashboard config."
    /// `delete_named_view_only`, `_cards` and `_sections`, by what goes with the view.
    public var deleteNamedView: @Sendable (_ name: String, _ content: DashboardItemKind?) -> String = { name, content in
        switch content {
        case .card: "'\(name)' view and all its cards will be deleted."
        case .section: "'\(name)' view and all its sections will be deleted."
        default: "'\(name)' view will be deleted."
        }
    }

    /// `delete_unnamed_view_only`, `_cards` and `_sections`.
    public var deleteUnnamedView: @Sendable (_ content: DashboardItemKind?) -> String = { content in
        switch content {
        case .card: "This view and all its cards will be deleted."
        case .section: "This view and all its sections will be deleted."
        default: "This view will be deleted."
        }
    }

    /// `ui.panel.lovelace.editor.view.panel_mode.warning_multiple_cards`.
    public var panelShowsOneCard = "This view contains more than one card, but a panel view can only show 1 card."
    /// Ours: a view a strategy writes, whose content the frontend shows without a word.
    public var strategyViewNote = "This view is generated automatically. Its cards cannot be edited."

    // MARK: Taking control

    /// Ours: the dashboard's strategy has no port here, so what it draws cannot be stored.
    public var takeControlOnlyEmpty = "What this dashboard shows cannot be copied from the app. "
        + "Take control in a browser to start from it."

    public init() {}

    public func layoutName(_ type: HADashboardViewType) -> String {
        layoutNames[type.rawValue] ?? type.rawValue
    }
}
