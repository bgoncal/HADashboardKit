import HADashboardKit
import HAKit

/// Whether a feature has something to show for what a card is about: each feature's own
/// `supports…CardFeature` in the frontend.
public extension DashboardCardFeatureType {
    /// - Parameters:
    ///   - entity: The entity of the card.
    ///   - hasArea: Whether the card is about an area there is.
    func isSupported(entity: HAEntity?, hasArea: Bool = false) -> Bool {
        if self == .areaControls {
            return hasArea
        }
        guard let entity, let domain = Domain(rawValue: entity.domain) else {
            return false
        }
        if let rule {
            return rule.holds(for: entity, domain: domain)
        }
        let attributes = DashboardEntityAttributes(entity)
        switch self {
        case .barGauge, .trendGraph:
            return BarGauge.supports(entity)
        case .dateSet:
            return DateSetFeature.supports(entity)
        case .timeSet:
            return domain == .time || domain == .dateTime
                || (domain == .inputDatetime && attributes.bool("has_time") == true)
        case .lawnMowerCommands:
            return domain == .lawnMower && !Self.lawnMowerCommands(entity).isEmpty
        case .vacuumCommands:
            return domain == .vacuum && !Self.vacuumCommands(entity).isEmpty
        case .lightBrightness:
            return domain == .light
                && LightColorMode.modes(from: entity.attributes.dictionary["supported_color_modes"]).supportBrightness
        case .lightColor:
            return LightColorRules.supportsColor(entity)
        case .lightColorTemp:
            return LightColorRules.supportsColorTemperature(entity)
        case .lightColorFavorites:
            return LightColorRules.supportsFavoriteColors(entity)
        case .lightEffect:
            return domain == .light && LightFeature.effect.isSupported(by: attributes.supportedFeatures)
                && !attributes.strings("effect_list").isEmpty
        case .mediaPlayerSoundMode:
            return domain == .mediaPlayer
                && MediaPlayerFeature.selectSoundMode.isSupported(by: attributes.supportedFeatures)
                && !attributes.strings("sound_mode_list").isEmpty
        case .precipitationForecast, .temperatureForecast:
            return ForecastFeature.supports(entity)
        case .targetHumidity:
            return domain == .humidifier
                || (domain == .climate && attributes.supports(ClimateEntityFeature.targetHumidity.rawValue))
        case .targetTemperature:
            return (domain == .climate
                && attributes.supports(
                    ClimateEntityFeature.targetTemperature.rawValue
                        | ClimateEntityFeature.targetTemperatureRange.rawValue
                ))
                || (domain == .waterHeater
                    && WaterHeaterFeature.targetTemperature.isSupported(by: attributes.supportedFeatures))
        default:
            return false
        }
    }

    /// What most features need: an entity of some domains, with any one of some abilities.
    private struct Rule {
        let domains: Set<Domain>
        var features = 0

        func holds(for entity: HAEntity, domain: Domain) -> Bool {
            domains.contains(domain)
                && (features == 0 || DashboardEntityAttributes(entity).supports(features))
        }
    }

    // One line for each feature, as the frontend has one function for each.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    private var rule: Rule? {
        switch self {
        case .alarmModes: return Rule(domains: [.alarmControlPanel])
        case .button: return Rule(domains: [.button, .inputButton, .scene, .script])
        case .climateFanModes:
            return Rule(domains: [.climate], features: ClimateEntityFeature.fanMode.rawValue)
        case .climateHvacModes: return Rule(domains: [.climate])
        case .climatePresetModes:
            return Rule(domains: [.climate], features: ClimateEntityFeature.presetMode.rawValue)
        case .climateSwingModes:
            return Rule(domains: [.climate], features: ClimateEntityFeature.swingMode.rawValue)
        case .climateSwingHorizontalModes:
            return Rule(domains: [.climate], features: ClimateEntityFeature.swingHorizontalMode.rawValue)
        case .counterActions: return Rule(domains: [.counter])
        case .coverOpenClose:
            return Rule(domains: [.cover], features: CoverFeature.open.rawValue | CoverFeature.close.rawValue)
        case .coverPosition, .coverPositionFavorite:
            return Rule(domains: [.cover], features: CoverFeature.setPosition.rawValue)
        case .coverTilt:
            return Rule(domains: [.cover], features: CoverFeature.openTilt.rawValue | CoverFeature.closeTilt.rawValue)
        case .coverTiltPosition, .coverTiltFavorite:
            return Rule(domains: [.cover], features: CoverFeature.setTiltPosition.rawValue)
        case .fanDirection: return Rule(domains: [.fan], features: FanFeature.direction.rawValue)
        case .fanOscillate: return Rule(domains: [.fan], features: FanFeature.oscillate.rawValue)
        case .fanPresetModes: return Rule(domains: [.fan], features: FanFeature.presetMode.rawValue)
        case .fanSpeed: return Rule(domains: [.fan], features: FanFeature.setSpeed.rawValue)
        case .humidifierModes: return Rule(domains: [.humidifier], features: HumidifierFeature.modes.rawValue)
        case .humidifierToggle: return Rule(domains: [.humidifier])
        case .lockCommands: return Rule(domains: [.lock])
        case .lockOpenDoor: return Rule(domains: [.lock], features: LockFeature.open.rawValue)
        case .mediaPlayerPlayback: return Rule(domains: [.mediaPlayer])
        case .mediaPlayerSource:
            return Rule(domains: [.mediaPlayer], features: MediaPlayerFeature.selectSource.rawValue)
        case .mediaPlayerVolumeButtons, .mediaPlayerVolumeSlider:
            return Rule(domains: [.mediaPlayer], features: MediaPlayerFeature.volumeSet.rawValue)
        case .numericInput: return Rule(domains: [.inputNumber, .number])
        case .selectOptions: return Rule(domains: [.inputSelect, .select])
        case .timerActions, .timerPresets, .timerProgress: return Rule(domains: [.timer])
        case .toggle: return Rule(domains: [.switch, .inputBoolean, .light, .fan, .siren, .automation])
        case .updateActions: return Rule(domains: [.update], features: UpdateEntityFeature.install.rawValue)
        case .vacuumFanSpeed: return Rule(domains: [.vacuum], features: VacuumFeature.fanSpeed.rawValue)
        case .valveOpenClose:
            return Rule(domains: [.valve], features: ValveFeature.open.rawValue | ValveFeature.close.rawValue)
        case .valvePosition, .valvePositionFavorite:
            return Rule(domains: [.valve], features: ValveFeature.setPosition.rawValue)
        case .waterHeaterOperationModes: return Rule(domains: [.waterHeater])
        default: return nil
        }
    }

    /// The commands the mower knows, in the order they are offered.
    internal static func lawnMowerCommands(_ entity: HAEntity?) -> [String] {
        let features = DashboardEntityAttributes(entity).supportedFeatures
        return LawnMowerCommand.allCases
            .filter { $0.features.contains { $0.isSupported(by: features) } }
            .map(\.rawValue)
    }

    internal static func vacuumCommands(_ entity: HAEntity?) -> [String] {
        let features = DashboardEntityAttributes(entity).supportedFeatures
        return VacuumCommand.allCases
            .filter { $0.features.contains { $0.isSupported(by: features) } }
            .map(\.rawValue)
    }
}
