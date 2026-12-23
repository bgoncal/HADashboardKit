import HADashboardKit
import HAKit

/// The cards suggested for an entity (`generateCardSuggestions` and the frontend's
/// `card-suggestions`), those of the cards the place asks for first.
@MainActor
public struct DashboardCardSuggestions {
    private let context: DashboardContext

    public init(context: DashboardContext) {
        self.context = context
    }

    public func cards(for entityId: String, preferring types: [String] = []) -> [DashboardCardSuggestion] {
        guard let entity = context.states.entity(entityId) else {
            return []
        }
        let cards = suggestions(entity)
        let isPreferred = { (card: DashboardCardSuggestion) in types.contains(card.config["type"]?.stringValue ?? "") }
        return cards.filter(isPreferred) + cards.filter { !isPreferred($0) }
    }

    private func suggestions(_ entity: HAEntity) -> [DashboardCardSuggestion] {
        let id = entity.entityId
        let single: HADashboardValue = .string(id)
        let list: HADashboardValue = [.string(id)]
        let attributes = DashboardEntityAttributes(entity)
        let isNumeric = Double(entity.state) != nil
        var cards = tiles(entity)

        func add(_ type: DashboardCardType, _ config: [String: HADashboardValue], label: String? = nil) {
            var config = config
            config["type"] = .string(type.rawValue)
            cards.append(DashboardCardSuggestion(config: config, label: label))
        }

        switch Domain(rawValue: entity.domain) {
        case .alarmControlPanel:
            add(.alarmPanel, ["entity": single])
            add(.alert, ["entity": single])
        case .binarySensor, .cover, .lock: add(.alert, ["entity": single])
        case .calendar: add(.calendar, ["entities": list])
        case .humidifier: add(.humidifier, ["entity": single])
        case .person, .deviceTracker, .zone: add(.map, ["entities": list])
        case .mediaPlayer: add(.mediaControl, ["entity": single])
        case .image: add(.picture, ["image_entity": single])
        case .camera: add(.pictureEntity, ["entity": single, "camera_image": single])
        case .plant: add(.plantStatus, ["entity": single])
        case .climate, .waterHeater: add(.thermostat, ["entity": single])
        case .todo: add(.todoList, ["entity": single])
        case .weather:
            let supported = WeatherForecastType.supported(by: attributes.supportedFeatures)
            for type in [WeatherForecastType.daily, .hourly] where supported.contains(type) {
                add(
                    .weatherForecast,
                    ["entity": single, "forecast_type": .string(type.rawValue)],
                    label: words.text("card.weather-forecast.\(type.rawValue)")
                )
            }
        case .sensor:
            if isNumeric, attributes.string("unit_of_measurement") == "%" {
                add(.gauge, ["entity": single])
            }
            cards += statistics(id, stateClass: attributes.string("state_class"))
        default: break
        }
        if isNumeric, ["counter", "input_number", "number", "sensor"].contains(entity.domain) {
            add(.historyGraph, ["entities": list, "hours_to_show": 24])
        }
        return cards
    }

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    // MARK: Tiles

    private func tiles(_ entity: HAEntity) -> [DashboardCardSuggestion] {
        guard !["calendar", "todo", "camera"].contains(entity.domain) else {
            return []
        }
        let config: [String: HADashboardValue] = ["type": "tile", "entity": .string(entity.entityId)]
        let plain = DashboardCardSuggestion(config: config, label: nil)
        return [plain] + features(entity).filter { $0.isSupported(entity: entity) }.map { feature in
            var config = config
            config["features"] = [["type": .string(feature.rawValue)]]
            return DashboardCardSuggestion(
                config: config,
                label: words.text("features.types.\(feature.rawValue).label")
            )
        }
    }

    /// The features a tile of the domain is suggested with, one at a time.
    // One line for each domain, as the frontend has one entry for each.
    // swiftlint:disable:next cyclomatic_complexity
    private func features(_ entity: HAEntity) -> [DashboardCardFeatureType] {
        switch Domain(rawValue: entity.domain) {
        case .light:
            return [.lightBrightness, .toggle, .lightColor, .lightColorTemp, .lightColorFavorites, .lightEffect]
        case .cover:
            return [
                .coverOpenClose, .coverPosition, .coverPositionFavorite, .coverTilt, .coverTiltPosition,
                .coverTiltFavorite,
            ]
        case .climate:
            return [
                .climateHvacModes, .climatePresetModes, .climateFanModes, .climateSwingModes,
                .climateSwingHorizontalModes, .targetTemperature, .targetHumidity,
            ]
        case .mediaPlayer:
            return [
                .mediaPlayerPlayback, .mediaPlayerVolumeSlider, .mediaPlayerVolumeButtons, .mediaPlayerSource,
                .mediaPlayerSoundMode,
            ]
        case .fan: return [.fanSpeed, .fanPresetModes, .fanDirection, .fanOscillate]
        case .switch, .inputBoolean: return [.toggle]
        case .lock: return [.lockCommands, .lockOpenDoor]
        case .humidifier: return [.humidifierToggle, .humidifierModes, .targetHumidity]
        case .vacuum: return [.vacuumCommands, .vacuumFanSpeed]
        case .lawnMower: return [.lawnMowerCommands]
        case .valve: return [.valveOpenClose, .valvePosition, .valvePositionFavorite]
        case .alarmControlPanel: return [.alarmModes]
        case .counter: return [.counterActions]
        case .timer: return [.timerActions, .timerProgress]
        case .inputSelect, .select: return [.selectOptions]
        case .inputNumber, .number: return [.numericInput]
        case .inputDatetime, .dateTime: return [.dateSet, .timeSet]
        case .date: return [.dateSet]
        case .time: return [.timeSet]
        case .update: return [.updateActions]
        case .waterHeater: return [.waterHeaterOperationModes, .targetTemperature]
        case .button, .inputButton, .scene, .script: return [.button]
        case .weather: return [.temperatureForecast, .precipitationForecast]
        case .sensor:
            let attributes = DashboardEntityAttributes(entity)
            let deviceClass = attributes.string("device_class") ?? ""
            return (Self.classesWithTrend.contains(deviceClass) ? [.trendGraph] : [])
                + (attributes.string("unit_of_measurement") == "%" ? [.barGauge] : [])
        default: return []
        }
    }

    private static let classesWithTrend: Set<String> = [
        "battery", "carbon_dioxide", "carbon_monoxide", "humidity", "illuminance", "pm1", "pm10", "pm25", "power",
        "pressure", "temperature", "volatile_organic_compounds", "wind_speed",
    ]

    // MARK: Statistics

    private func statistics(_ entityId: String, stateClass: String?) -> [DashboardCardSuggestion] {
        let ranges: [(key: String, days: Int, period: String)]
        let values: [String]
        let isSum: Bool
        switch stateClass {
        case "measurement", "measurement_angle":
            ranges = [("last_24h", 1, "hour"), ("last_7d", 7, "day"), ("last_30d", 30, "day")]
            values = stateClass == "measurement" ? ["mean", "min", "max"] : ["mean"]
            isSum = false
        case "total", "total_increasing":
            ranges = [("last_7d", 7, "day"), ("last_30d", 30, "day"), ("last_year", 365, "month")]
            values = ["change"]
            isSum = true
        default:
            return []
        }
        return ranges.map { range in
            DashboardCardSuggestion(
                config: [
                    "type": "statistics-graph",
                    "entities": [.string(entityId)],
                    "days_to_show": .number(Double(range.days)),
                    "period": .string(range.period),
                    "chart_type": isSum ? "bar" : "line",
                    // A single day of a measurement shows its mean alone.
                    "stat_types": HADashboardValue(range.days == 1 ? ["mean"] : values),
                ],
                label: words.text("cardpicker.suggestions.periods.\(range.key)")
            )
        }
    }
}
