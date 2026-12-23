import HADashboardKit
import HAKit

/// The editors of the features under a card: the frontend's `hui-…-card-feature-editor`s.
@MainActor
extension DashboardConfigForms {
    // One arm for each type.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    static func feature(_ type: DashboardCardFeatureType, _ source: DashboardConfigFormSource)
        -> DashboardConfigForm? {
        let words = "features.types.\(type.rawValue)"
        let entity = source.surroundingEntity
        let attributes = DashboardEntityAttributes(entity)
        switch type {
        case .alarmModes:
            let modes = entity.map(alarmModes) ?? []
            return customizable(
                source, words: words, toggle: "customize_modes", field: "modes",
                selector: picks(modes, key: "modes"), defaults: modes.reversed()
            )
        case .areaControls:
            return areaControlsFeature(source, words: words)
        case .barGauge:
            return barGaugeFeature(source, words: words)
        case .button:
            return buttonFeature(source, words: words)
        case .climateFanModes:
            return modesFeature(source, words: words, field: "fan_modes", attribute: "fan_mode")
        case .climateHvacModes:
            return modesFeature(source, words: words, field: "hvac_modes", attribute: nil, style: "icons")
        case .climatePresetModes, .fanPresetModes:
            return modesFeature(source, words: words, field: "preset_modes", attribute: "preset_mode")
        case .climateSwingModes:
            return modesFeature(source, words: words, field: "swing_modes", attribute: "swing_mode")
        case .climateSwingHorizontalModes:
            return modesFeature(
                source, words: words, field: "swing_horizontal_modes", attribute: "swing_horizontal_mode"
            )
        case .humidifierModes:
            return modesFeature(source, words: words, field: "modes", attribute: "mode")
        case .waterHeaterOperationModes:
            return modesFeature(source, words: words, field: "operation_modes", attribute: nil, style: "icons")
        case .counterActions:
            let actions = CounterAction.allCases.map(\.rawValue)
            return customizable(
                source, words: words, field: "actions", selector: picks(actions, key: "actions"), defaults: actions
            )
        case .timerActions:
            return customizable(
                source, words: words, field: "actions",
                selector: picks(TimerAction.allCases.map(\.rawValue), key: "actions"),
                defaults: TimerAction.defaults.map(\.rawValue)
            )
        case .lawnMowerCommands:
            let commands = DashboardCardFeatureType.lawnMowerCommands(entity)
            return customizable(
                source, words: words, field: "commands", selector: picks(commands, key: "commands"),
                defaults: commands
            )
        case .vacuumCommands:
            let commands = DashboardCardFeatureType.vacuumCommands(entity)
            return customizable(
                source, words: words, field: "commands", selector: picks(commands, key: "commands"),
                defaults: VacuumCommand.defaults.map(\.rawValue).filter(commands.contains)
            )
        case .mediaPlayerPlayback:
            let supported = MediaPlayerPlaybackControl.allCases
                .filter { $0.features.contains { $0.isSupported(by: attributes.supportedFeatures) } }
            return customizable(
                source, words: words, field: "controls",
                selector: picks(supported.map(\.rawValue), key: "controls"),
                defaults: MediaPlayerPlaybackControl.defaults(isAssumed: attributes.bool("assumed_state") == true)
                    .filter(supported.contains).map(\.rawValue),
                after: [flag("hide_disabled_controls")]
            )
        case .lightEffect:
            return statesFeature(source, words: words, field: "effects", attribute: "effect", list: "effect_list")
        case .mediaPlayerSoundMode:
            return statesFeature(
                source, words: words, field: "sound_modes", attribute: "sound_mode", list: "sound_mode_list"
            )
        case .mediaPlayerSource:
            return statesFeature(source, words: words, field: "sources", attribute: "source", list: "source_list")
        case .vacuumFanSpeed:
            return statesFeature(
                source, words: words, field: "fan_speeds", attribute: "fan_speed", list: "fan_speed_list"
            )
        case .fanSpeed:
            return fanSpeedFeature(source, words: words, entity: entity)
        case .lightColor:
            return simple(source, words, [
                select("controls", .list, ["hue", "saturation", "hue_saturation"], default: "hue"),
            ])
        case .mediaPlayerVolumeButtons:
            return simple(source, words, [
                number("step", min: 1, max: 100, slider: true, unit: "%", default: 5),
                flag(
                    "show_mute_button",
                    default: true,
                    disabled: entity != nil
                        && !MediaPlayerFeature.volumeMute.isSupported(by: attributes.supportedFeatures)
                ),
            ])
        case .mediaPlayerVolumeSlider:
            return simple(source, words, [flag("show_mute_button")])
        case .numericInput, .targetHumidity:
            return simple(source, words, [style(["slider", "buttons"])])
        case .targetTemperature:
            return simple(source, words, [style(["buttons", "slider"])])
        case .timerPresets:
            return simple(source, words, [style(["buttons", "dropdown"]), info("\(words).description")])
        case .selectOptions:
            return customizable(
                source, words: words, toggle: "customize_options", field: "options",
                selector: ["state": ["multiple": true, "reorder": true, "hide_states": hiddenStates]],
                defaults: attributes.strings("options"),
                before: [style(["dropdown", "buttons"])],
                context: ["filter_entity": "entity_id"]
            )
        case .precipitationForecast, .temperatureForecast:
            return forecastFeature(source, words: words, isPrecipitation: type == .precipitationForecast)
        case .timeSet:
            return DashboardConfigForm(
                source,
                words: words,
                tabs: [DashboardConfigFormTab(.config, [field("time_format", ["ui_clock_time_format": [:]])])],
                finish: { config, _, _ in dropEmpty("time_format", in: &config) }
            )
        case .trendGraph:
            return simple(source, words, [hoursToShow(), flag("detail", default: true)])
        case .updateActions:
            let canBackUp = entity.map { UpdateRules.supports(.backup, $0) } ?? false
            return simple(source, words, [
                select("backup", .dropdown, ["ask", "yes", "no"], default: "no", disabled: !canBackUp),
            ])
        case .coverPositionFavorite, .coverTiltFavorite, .lightColorFavorites, .valvePositionFavorite:
            return simple(source, words, [info("\(words).description")])
        default:
            return nil
        }
    }

    // MARK: The pieces

    private static let hiddenStates: HADashboardValue = ["unavailable", "unknown"]

    static func simple(_ source: DashboardConfigFormSource, _ words: String, _ schema: Schema)
        -> DashboardConfigForm {
        DashboardConfigForm(source, words: words, tabs: [DashboardConfigFormTab(.config, schema)])
    }

    private static func style(_ options: [String]) -> HADashboardValue {
        select("style", .box, options, default: options.first.map(HADashboardValue.string))
    }

    private static func picks(_ options: [String], key: String) -> HADashboardValue {
        ["select": [
            "multiple": true, "reorder": true, "translation_key": .string(key), "mode": "dropdown",
            "options": .array(options.map(HADashboardValue.string)),
        ]]
    }

    private static func alarmModes(_ entity: HAEntity) -> [String] {
        AlarmMode.supported(
            by: DashboardEntityAttributes(entity).supportedFeatures,
            in: AlarmMode.detailsOrder
        ).map(\.rawValue)
    }

    /// The modes of a climate, a fan, a humidifier or a water heater, as icons or in a menu.
    ///
    /// - Parameter attribute: The attribute the modes are values of, `nil` when they are states.
    private static func modesFeature(
        _ source: DashboardConfigFormSource,
        words: String,
        field name: String,
        attribute: String?,
        style defaultStyle: String = "dropdown"
    ) -> DashboardConfigForm {
        let kind = source.string("type").map { HADashboardCardFeature(type: $0).kind }
        let modes = kind.flatMap(ModeSelectFeature.init(kind:))
        return customizable(
            source,
            words: words,
            toggle: "customize_modes",
            field: name,
            selector: states(of: attribute),
            defaults: source.surroundingEntity.flatMap { modes?.modes(of: $0, chosen: nil) } ?? [],
            before: [select("style", .box, ["dropdown", "icons"], default: .string(defaultStyle))],
            context: ["filter_entity": "entity_id"]
        )
    }

    private static func statesFeature(
        _ source: DashboardConfigFormSource,
        words: String,
        field name: String,
        attribute: String,
        list: String
    ) -> DashboardConfigForm {
        customizable(
            source,
            words: words,
            field: name,
            selector: states(of: attribute),
            defaults: DashboardEntityAttributes(source.surroundingEntity).strings(list),
            context: ["filter_entity": "entity_id"]
        )
    }

    private static func states(of attribute: String?) -> HADashboardValue {
        var state: [String: HADashboardValue] = ["multiple": true, "reorder": true, "hide_states": hiddenStates]
        state["attribute"] = attribute.map(HADashboardValue.string)
        return ["state": .object(state)]
    }

    private static func areaControlsFeature(_ source: DashboardConfigFormSource, words: String)
        -> DashboardConfigForm {
        let areaId = source.surroundings["area_id"]?.stringValue
        let controls = areaId.map { areaControls(inArea: $0, source: source) } ?? []
        guard !controls.isEmpty else {
            return simple(source, words, [info("\(words).no_compatible_controls")])
        }
        return customizable(
            source, words: words, toggle: "customize_controls", field: "controls",
            selector: own(.areaControls),
            defaults: Array(controls.map(\.rawValue).prefix(AreaControls.maxDefaultControls)),
            context: ["area_id": "area_id"]
        )
    }

    /// The kinds of entities an area has something to control of.
    private static func areaControls(inArea areaId: String, source: DashboardConfigFormSource)
        -> [AreaControlDomain] {
        let entityIds = AreaControls.entityIds(
            inArea: areaId,
            hass: source.context.hass,
            excluding: source.surroundings["exclude_entities"]?.stringArrayValue
        )
        return AreaControlDomain.allCases.filter {
            !AreaControls.entityIds(
                entityIds, for: $0, hass: source.context.hass, state: source.context.states.entity
            ).isEmpty
        }
    }

    private static func barGaugeFeature(_ source: DashboardConfigFormSource, words: String)
        -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: words,
            show: ["color_mode": .string(GaugeColorMode(source).rawValue)],
            tabs: [DashboardConfigFormTab(.config, [
                number("min", step: nil, default: 0),
                number("max", step: nil, default: 100),
                gaugeColorMode,
            ] + gaugeColors(label: false))],
            finish: { config, data, changed in
                finishGaugeColors(&config, data: data, changed: changed, severity: [:])
            }
        )
    }

    private static func buttonFeature(_ source: DashboardConfigFormSource, words: String) -> DashboardConfigForm {
        let press = source.words.text("ui.card.button.press")
        var schema: Schema = [text("action_name", placeholder: press)]
        if source.surroundingEntity?.domain == Domain.script.rawValue {
            schema.append(field("data", ["object": [:]], label: "ui.components.service-control.script_variables"))
        }
        return simple(source, words, schema)
    }

    private static func fanSpeedFeature(
        _ source: DashboardConfigFormSource,
        words: String,
        entity: HAEntity?
    ) -> DashboardConfigForm {
        let step = DashboardEntityAttributes(entity).number("percentage_step")
        let count = FanSpeeds.count(step: step)
        // A slider brings nothing to a fan that is only on or off, and one with too many speeds to
        // tell apart has nothing else.
        let hasChoice = entity == nil || (3 ... FanSpeeds.maximumCountForDiscreteSpeeds).contains(count)
        let own = entity == nil || FanSpeeds.showsButtons(step: step) ? "buttons" : "slider"
        let isUnavailable = entity != nil && FanSpeeds.speeds(step: step) == nil
        return DashboardConfigForm(
            source,
            words: words,
            defaults: ["style": .string(own)],
            show: hasChoice ? [:] : ["style": .string(own)],
            tabs: [DashboardConfigFormTab(.config, (isUnavailable ? [info("\(words).style_unavailable")] : []) + [
                select("style", .box, ["buttons", "slider"], disabled: !hasChoice),
            ])]
        )
    }

    private static func forecastFeature(
        _ source: DashboardConfigFormSource,
        words: String,
        isPrecipitation: Bool
    ) -> DashboardConfigForm {
        let supported = WeatherForecastType
            .supported(by: DashboardEntityAttributes(source.surroundingEntity).supportedFeatures)
        let configured = source.string("forecast_type").flatMap(HADashboardForecastResolution.init(rawValue:))
        let resolved = source.surroundingEntity
            .flatMap { ForecastFeature.resolution(of: $0, configured: configured) } ?? .daily
        let types = WeatherForecastType.allCases
        let hourly = HADashboardValue.string(WeatherForecastType.hourly.rawValue)
        var schema: Schema = [
            select(
                "forecast_type",
                .dropdown,
                types.map(\.rawValue),
                required: true,
                disabledOptions: Set(types.filter { !supported.contains($0) }.map(\.rawValue)),
                disabled: supported.count <= 1
            ),
            number(
                "hours_to_show",
                min: 1,
                default: Double(ForecastFeature.defaultHoursToShow),
                visible: when("forecast_type", is: hourly)
            ),
            number(
                "days_to_show",
                min: 1,
                default: Double(ForecastFeature.defaultDaysToShow),
                visible: when("forecast_type", isNot: hourly)
            ),
        ]
        if isPrecipitation {
            schema.append(select(
                "precipitation_type", .dropdown, ["amount", "probability"], required: true, default: "amount"
            ))
        }
        schema += [color(default: "state", state: true), flag("show_labels", default: true)]
        return DashboardConfigForm(
            source,
            words: words,
            show: ["forecast_type": .string(resolved.rawValue)],
            tabs: [DashboardConfigFormTab(.config, schema)]
        )
    }

    /// Forgets a list that says nothing.
    nonisolated static func dropEmpty(_ key: String, in config: inout [String: HADashboardValue]) {
        switch config[key] {
        case .array([]), .string(""), .object([:]): config[key] = nil
        default: break
        }
    }
}
