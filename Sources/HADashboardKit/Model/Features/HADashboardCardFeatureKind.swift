import Foundation

/// Which control a card feature is: its `type`.
///
/// The cases are the frontend's own features. A custom feature, or one newer than this version
/// of the package, is `unknown` with its name; its configuration is in
/// ``HADashboardCardFeature/raw``.
public enum HADashboardCardFeatureKind: Equatable, Sendable {
    case lightBrightness
    case coverOpenClose
    case targetTemperature
    case fanSpeed
    case alarmModes
    case lockCommands
    case toggle
    case trendGraph
    case button
    case coverPosition
    case coverTilt
    case coverTiltPosition
    case coverPositionFavorite
    case coverTiltFavorite
    case lightColor
    case lightColorTemp
    case lightColorFavorites
    case lightEffect
    case lockOpenDoor
    case mediaPlayerPlayback
    case mediaPlayerSource
    case mediaPlayerVolumeSlider
    case mediaPlayerVolumeButtons
    case mediaPlayerSoundMode
    case fanDirection
    case fanOscillate
    case fanPresetModes
    case climateFanModes
    case climateSwingModes
    case climateSwingHorizontalModes
    case climateHvacModes
    case climatePresetModes
    case counterActions
    case dateSet
    case selectOptions
    case numericInput
    case targetHumidity
    case timerActions
    case timerPresets
    case waterHeaterOperationModes
    case humidifierModes
    case humidifierToggle
    case vacuumCommands
    case vacuumFanSpeed
    case valveOpenClose
    case valvePosition
    case valvePositionFavorite
    case lawnMowerCommands
    case updateActions
    case temperatureForecast
    case precipitationForecast
    case areaControls
    case barGauge
    case unknown(String)

    init(type: String) {
        switch type {
        case "light-brightness": self = .lightBrightness
        case "cover-open-close": self = .coverOpenClose
        case "target-temperature": self = .targetTemperature
        case "fan-speed": self = .fanSpeed
        case "alarm-modes": self = .alarmModes
        case "lock-commands": self = .lockCommands
        case "toggle": self = .toggle
        case "trend-graph": self = .trendGraph
        case "button": self = .button
        case "cover-position": self = .coverPosition
        case "cover-tilt": self = .coverTilt
        case "cover-tilt-position": self = .coverTiltPosition
        case "cover-position-favorite": self = .coverPositionFavorite
        case "cover-tilt-favorite": self = .coverTiltFavorite
        case "light-color": self = .lightColor
        case "light-color-temp": self = .lightColorTemp
        case "light-color-favorites": self = .lightColorFavorites
        case "light-effect": self = .lightEffect
        case "lock-open-door": self = .lockOpenDoor
        case "media-player-playback": self = .mediaPlayerPlayback
        case "media-player-source": self = .mediaPlayerSource
        case "media-player-volume-slider": self = .mediaPlayerVolumeSlider
        case "media-player-volume-buttons": self = .mediaPlayerVolumeButtons
        case "media-player-sound-mode": self = .mediaPlayerSoundMode
        case "fan-direction": self = .fanDirection
        case "fan-oscillate": self = .fanOscillate
        case "fan-preset-modes": self = .fanPresetModes
        case "climate-fan-modes": self = .climateFanModes
        case "climate-swing-modes": self = .climateSwingModes
        case "climate-swing-horizontal-modes": self = .climateSwingHorizontalModes
        case "climate-hvac-modes": self = .climateHvacModes
        case "climate-preset-modes": self = .climatePresetModes
        case "counter-actions": self = .counterActions
        case "date-set": self = .dateSet
        case "select-options": self = .selectOptions
        case "numeric-input": self = .numericInput
        case "target-humidity": self = .targetHumidity
        case "timer-actions": self = .timerActions
        case "timer-presets": self = .timerPresets
        case "water-heater-operation-modes": self = .waterHeaterOperationModes
        case "humidifier-modes": self = .humidifierModes
        case "humidifier-toggle": self = .humidifierToggle
        case "vacuum-commands": self = .vacuumCommands
        case "vacuum-fan-speed": self = .vacuumFanSpeed
        case "valve-open-close": self = .valveOpenClose
        case "valve-position": self = .valvePosition
        case "valve-position-favorite": self = .valvePositionFavorite
        case "lawn-mower-commands": self = .lawnMowerCommands
        case "update-actions": self = .updateActions
        case "temperature-forecast": self = .temperatureForecast
        case "precipitation-forecast": self = .precipitationForecast
        case "area-controls": self = .areaControls
        case "bar-gauge": self = .barGauge
        default: self = .unknown(type)
        }
    }

    /// The option that limits what the feature offers (which modes, which commands), for the
    /// features that have one. Each calls it by its own name.
    var choicesKey: String? {
        switch self {
        case .alarmModes, .humidifierModes: "modes"
        case .lightEffect: "effects"
        case .mediaPlayerPlayback: "controls"
        case .mediaPlayerSource: "sources"
        case .mediaPlayerSoundMode: "sound_modes"
        case .fanPresetModes, .climatePresetModes: "preset_modes"
        case .climateFanModes: "fan_modes"
        case .climateSwingModes: "swing_modes"
        case .climateSwingHorizontalModes: "swing_horizontal_modes"
        case .climateHvacModes: "hvac_modes"
        case .counterActions, .timerActions: "actions"
        case .selectOptions: "options"
        case .waterHeaterOperationModes: "operation_modes"
        case .vacuumCommands, .lawnMowerCommands: "commands"
        case .vacuumFanSpeed: "fan_speeds"
        default: nil
        }
    }
}
