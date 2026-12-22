import Foundation

/// The words of the editors around the home dashboard. English by default, as the frontend writes
/// them in `src/translations/en.json` (`ui.panel.home.*` unless said otherwise). Held by
/// reference, as the pages' other words are.
public final class HomeEditingStrings: @unchecked Sendable {
    public var cancel = "Cancel"
    public var save = "Save"
    public var edit = "Edit"
    public var delete = "Delete"
    public var failedToLoad = "Failed to load"

    // MARK: Edit home (`editor.*`)

    public var editorTitle = "Edit Overview page"
    public var editorDescription = "Configure your Overview page display preferences."
    /// `editor.areas_hint`, with the link's words in place of `{areas_page}`.
    public var areasHint: @Sendable (_ areasPage: String) -> String = {
        "You can rearrange your floors and areas in the order that best represents your house on the \($0)."
    }

    public var areasPage = "areas page"
    public var personalize = "Personalize"
    public var personalizeDescription = "Customize the top of your Overview page."
    public var welcomeMessage = "Welcome message"
    public var welcomeMessageHelper = "Show the personalized greeting at the top of your overview page."
    /// `ui.panel.lovelace.editor.strategy.home.add_favorite_entity`.
    public var addFavoriteEntity = "Add favorite"
    public var suggestedEntities = "Suggested entities"
    public var suggestedEntitiesDescription = "Show entities you use often alongside your favorites."
    public var suggestedEntitiesDisabledDescription =
        "Your favorites already fill the section. Remove a favorite to make room for suggestions."
    public var summaries = "Summaries"
    public var summariesDescription = "Customize the summaries of your Overview page."
    public var addCustomShortcut = "Add shortcut"
    public var saveFailed = "Failed to save Overview page configuration"
    /// What each built-in summary is called (`panel.light`, `panel.climate`…, and
    /// `ui.panel.lovelace.strategy.home.summary_list.*`), by its key.
    public var summaryNames: [String: String] = [
        "light": "Lights",
        "climate": "Climate",
        "security": "Security",
        "media_players": "Media players",
        "maintenance": "Maintenance",
        "weather": "Weather",
        "energy": "Today's energy",
    ]
    /// The frontend's words for the built-in panels, by the title the server gives them
    /// (`panel.*`): what a shortcut to one is called.
    public var panelTitles: [String: String] = [:]

    // MARK: Edit the security summary (`ui.panel.security.editor.*`)

    public var securityEditorTitle = "Edit security and safety page"
    /// `ui.panel.lovelace.editor.strategy.home.favorite_entities`.
    public var favoriteEntities = "Favorite entities"
    public var securityFavoriteEntitiesDescription = "Pin entities to the top of the page."
    public var securityActiveAlertEntities = "Active alert entities"
    public var securityActiveAlertEntitiesDescription = "Display any entities that require attention."
    public var securityAddAlertEntity = "Add entity"
    public var securityActiveAlertEntitiesHome =
        "While an entity here is active, it shows on this page and on the Home dashboard."
    public var securitySeverityLabel = "Severity"
    public var securitySeverityAlert = "Alert"
    public var securitySeverityWarning = "Warning"
    public var securitySeverityAlertDescription =
        "Shows in red, and gets its own card in the Home dashboard summaries."
    public var securitySeverityWarningDescription =
        "Shows in amber, and counts toward the warnings in the Home security summary."
    public var securityLoadFailed = "Failed to load security and safety page configuration"
    public var securitySaveFailed = "Failed to save security and safety page configuration"

    // MARK: Edit shortcut (`editor.edit_shortcut`, `editor.shortcut.*`)

    public var editShortcut = "Edit shortcut"
    public var shortcutPath = "Navigation path"
    public var shortcutLabel = "Label"
    public var shortcutIcon = "Icon"
    public var shortcutColor = "Color"
    /// What each colour of the palette is called (`ui.components.color-picker.colors.*`), by its
    /// name on the wire; the names in English for the ones not given.
    public var colorNames: [String: String] = [:]

    // MARK: The new overview (`banner.*`, `new_overview_dialog.*`)

    public var bannerMessage = "Welcome to the new overview dashboard."
    public var bannerLearnMore = "Learn more"
    public var newOverviewTitle = "Welcome to your new overview"
    public var newOverviewDescription = "The overview dashboard has been redesigned to give you a better "
        + "experience managing your smart home."
    public var newOverviewWhatsNew = "What's new"
    public var newOverviewAutomaticOrganization = "Automatic organization"
    public var newOverviewAutomaticOrganizationDescription =
        "Your devices are now automatically organized by area and floor."
    public var newOverviewFavorites = "Favorites"
    public var newOverviewFavoritesDescription = "Pin your most used entities to the top for quick access."
    public var newOverviewExistingDashboards = "Your existing dashboards"
    /// `new_overview_dialog.existing_dashboards_description`, with the link's words in place of
    /// `{dashboard_settings}`.
    public var newOverviewExistingDashboardsDescription: @Sendable (_ dashboardSettings: String) -> String = {
        "Your manual dashboards are still available in the sidebar. Miss the old format? You can create a new "
            + "dashboard using the \"Overview (legacy)\" template in \($0) and set it as default."
    }

    public var newOverviewDashboardSettings = "dashboard settings"
    public var newOverviewUnderstood = "OK, understood"

    public init() {}

    /// What a built-in summary is called.
    public func summaryName(_ key: HomeShortcutSummaryKey) -> String {
        summaryNames[key.rawValue] ?? key.rawValue
    }

    /// What a colour of the palette is called.
    public func colorName(_ color: RegistriesThemeColor) -> String {
        colorNames[color.rawValue] ?? color.englishName
    }
}
