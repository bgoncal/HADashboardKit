import Foundation

/// What a card is, with the configuration of its type.
///
/// The cases are the card types that have a model. Anything else, a custom card included, is
/// `unknown` and keeps its place in the dashboard with its type and raw configuration
/// (``HADashboardCard/type``, ``HADashboardCard/raw``), for whoever reads the model to decide what to
/// do with it.
public enum HADashboardCardContent: Equatable, Sendable {
    case heading(HADashboardHeadingCard)
    case tile(HADashboardTileCard)
    case area(HADashboardAreaCard)
    case homeSummary(HADashboardHomeSummaryCard)
    case shortcut(HADashboardShortcutCard)
    case repairs(HADashboardSystemSummaryCard)
    case updates(HADashboardSystemSummaryCard)
    case discoveredDevices(HADashboardSystemSummaryCard)
    case markdown(HADashboardMarkdownCard)
    case emptyState(HADashboardEmptyStateCard)
    indirect case conditional(HADashboardConditionalCard)
    case pictureEntity(HADashboardPictureEntityCard)
    case mediaControl(HADashboardMediaControlCard)
    case entities(HADashboardEntitiesCard)
    case verticalStack(HADashboardStackCard)
    case horizontalStack(HADashboardStackCard)
    case grid(HADashboardStackCard)
    /// Shown instead of the dashboard while Home Assistant is still starting.
    case button(HADashboardButtonCard)
    case entity(HADashboardEntityCard)
    case glance(HADashboardGlanceCard)
    case gauge(HADashboardGaugeCard)
    case light(HADashboardLightCard)
    case thermostat(HADashboardThermostatCard)
    case sensor(HADashboardSensorCard)
    case weatherForecast(HADashboardWeatherForecastCard)
    case clock(HADashboardClockCard)
    case picture(HADashboardPictureCard)
    case toggleGroup(HADashboardToggleGroupCard)
    case alert(HADashboardAlertCard)
    case logbook(HADashboardLogbookCard)
    case starting
    /// Shown instead of the dashboard while Home Assistant is in recovery mode.
    case recoveryMode
    /// A card type with no model, or one whose configuration is missing what the card cannot do
    /// without (a tile with no entity).
    case unknown

    init(type: String, value: HADashboardValue) {
        let content: HADashboardCardContent? = switch type {
        case "heading": .heading(HADashboardHeadingCard(value: value))
        case "tile": HADashboardTileCard(value: value).map(HADashboardCardContent.tile)
        case "area": HADashboardAreaCard(value: value).map(HADashboardCardContent.area)
        case "home-summary": .homeSummary(HADashboardHomeSummaryCard(value: value))
        case "shortcut": .shortcut(HADashboardShortcutCard(value: value))
        case "repairs": .repairs(HADashboardSystemSummaryCard(value: value))
        case "updates": .updates(HADashboardSystemSummaryCard(value: value))
        case "discovered-devices": .discoveredDevices(HADashboardSystemSummaryCard(value: value))
        case "markdown": .markdown(HADashboardMarkdownCard(value: value))
        case "empty-state": .emptyState(HADashboardEmptyStateCard(value: value))
        case "conditional": HADashboardConditionalCard(value: value).map(HADashboardCardContent.conditional)
        case "picture-entity": HADashboardPictureEntityCard(value: value).map(HADashboardCardContent.pictureEntity)
        case "media-control": HADashboardMediaControlCard(value: value).map(HADashboardCardContent.mediaControl)
        case "entities": .entities(HADashboardEntitiesCard(value: value))
        case "vertical-stack": .verticalStack(HADashboardStackCard(value: value))
        case "horizontal-stack": .horizontalStack(HADashboardStackCard(value: value))
        case "grid": .grid(HADashboardStackCard(value: value))
        case "button": .button(HADashboardButtonCard(value: value))
        case "entity": HADashboardEntityCard(value: value).map(HADashboardCardContent.entity)
        case "glance": .glance(HADashboardGlanceCard(value: value))
        case "gauge": HADashboardGaugeCard(value: value).map(HADashboardCardContent.gauge)
        case "light": HADashboardLightCard(value: value).map(HADashboardCardContent.light)
        case "thermostat": HADashboardThermostatCard(value: value).map(HADashboardCardContent.thermostat)
        case "sensor": HADashboardSensorCard(value: value).map(HADashboardCardContent.sensor)
        case "weather-forecast": HADashboardWeatherForecastCard(value: value)
            .map(HADashboardCardContent.weatherForecast)
        case "clock": .clock(HADashboardClockCard(value: value))
        case "picture": .picture(HADashboardPictureCard(value: value))
        case "toggle-group": .toggleGroup(HADashboardToggleGroupCard(value: value))
        case "alert": HADashboardAlertCard(value: value).map(HADashboardCardContent.alert)
        case "logbook": .logbook(HADashboardLogbookCard(value: value))
        case "starting": .starting
        case "recovery-mode": .recoveryMode
        default: nil
        }
        self = content ?? .unknown
    }
}
