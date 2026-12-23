import HADashboardKit

/// The features the frontend's own editor offers, in the order it lists them: `UI_FEATURE_TYPES`.
public enum DashboardCardFeatureType: String, CaseIterable, Sendable {
    case alarmModes = "alarm-modes"
    case areaControls = "area-controls"
    case barGauge = "bar-gauge"
    case button
    case climateFanModes = "climate-fan-modes"
    case climateHvacModes = "climate-hvac-modes"
    case climatePresetModes = "climate-preset-modes"
    case climateSwingModes = "climate-swing-modes"
    case climateSwingHorizontalModes = "climate-swing-horizontal-modes"
    case counterActions = "counter-actions"
    case coverOpenClose = "cover-open-close"
    case coverPositionFavorite = "cover-position-favorite"
    case coverPosition = "cover-position"
    case coverTiltFavorite = "cover-tilt-favorite"
    case coverTiltPosition = "cover-tilt-position"
    case coverTilt = "cover-tilt"
    case dateSet = "date-set"
    case fanDirection = "fan-direction"
    case fanOscillate = "fan-oscillate"
    case fanPresetModes = "fan-preset-modes"
    case fanSpeed = "fan-speed"
    case humidifierModes = "humidifier-modes"
    case humidifierToggle = "humidifier-toggle"
    case lawnMowerCommands = "lawn-mower-commands"
    case lightBrightness = "light-brightness"
    case lightColor = "light-color"
    case lightColorTemp = "light-color-temp"
    case lightColorFavorites = "light-color-favorites"
    case lightEffect = "light-effect"
    case lockCommands = "lock-commands"
    case lockOpenDoor = "lock-open-door"
    case mediaPlayerPlayback = "media-player-playback"
    case mediaPlayerSoundMode = "media-player-sound-mode"
    case mediaPlayerSource = "media-player-source"
    case mediaPlayerVolumeButtons = "media-player-volume-buttons"
    case mediaPlayerVolumeSlider = "media-player-volume-slider"
    case numericInput = "numeric-input"
    case precipitationForecast = "precipitation-forecast"
    case selectOptions = "select-options"
    case trendGraph = "trend-graph"
    case targetHumidity = "target-humidity"
    case targetTemperature = "target-temperature"
    case temperatureForecast = "temperature-forecast"
    case timeSet = "time-set"
    case timerActions = "timer-actions"
    case timerPresets = "timer-presets"
    case timerProgress = "timer-progress"
    case toggle
    case updateActions = "update-actions"
    case vacuumCommands = "vacuum-commands"
    case vacuumFanSpeed = "vacuum-fan-speed"
    case valveOpenClose = "valve-open-close"
    case valvePositionFavorite = "valve-position-favorite"
    case valvePosition = "valve-position"
    case waterHeaterOperationModes = "water-heater-operation-modes"
    /// One this app does not know: a custom feature, or one newer than the app.
    case unknown

    /// - Parameter type: a type as a configuration writes it.
    public init(type: String?) {
        self = type.flatMap(DashboardCardFeatureType.init(rawValue:)) ?? .unknown
    }

    /// The ones there are, in the order they are offered.
    public static let offered = allCases.filter { $0 != .unknown }

    /// Whether the feature has anything to set: `EDITABLES_FEATURE_TYPES`.
    public var isEditable: Bool {
        switch self {
        case .coverOpenClose, .coverPosition, .coverTiltPosition, .coverTilt, .dateSet, .fanDirection, .fanOscillate,
             .humidifierToggle, .lightBrightness, .lightColorTemp, .lockCommands, .lockOpenDoor, .timerProgress,
             .toggle, .valveOpenClose, .valvePosition, .unknown:
            false
        default:
            true
        }
    }

    /// What is written when the feature is added: `getStubConfig` of the feature.
    public var stub: [String: HADashboardValue] {
        var stub: [String: HADashboardValue] = ["type": .string(rawValue)]
        switch self {
        case .climateFanModes, .climatePresetModes, .climateSwingModes, .climateSwingHorizontalModes, .fanPresetModes,
             .humidifierModes:
            stub["style"] = "dropdown"
        case .mediaPlayerVolumeButtons: stub["step"] = 5
        case .numericInput, .targetTemperature: stub["style"] = "buttons"
        case .targetHumidity: stub["style"] = "slider"
        case .updateActions: stub["backup"] = "no"
        default: break
        }
        return stub
    }
}
