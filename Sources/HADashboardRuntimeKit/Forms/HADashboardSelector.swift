import Foundation

/// A selector: what kind of value a field of a form takes, and the options that shape it. The
/// frontend's `Selector` (`src/data/selector.ts`), read from the `{"<type>": {options}}` mapping
/// the server writes in a form's schema, a script's fields or a blueprint's inputs.
///
/// Every selector the frontend knows has a case. Those a form fills in from a list or a control
/// have their options modelled; those only the frontend's editors draw (actions, conditions,
/// triggers, navigation…) keep their options as written, in `options`. A selector this package does
/// not know is `unknown`, with its type and options as written.
public enum HADashboardSelector: Equatable, Sendable {
    case action(options: HADashboardValue)
    case addon(name: String?, slug: String?)
    case app(name: String?, slug: String?)
    case area(HADashboardPlaceSelector)
    case areasDisplay
    case assistPipeline(includeLastUsed: Bool)
    case attribute(entityIds: [String], hideAttributes: [String])
    case automationBehavior(options: HADashboardValue)
    case backupLocation
    case boolean
    case buttonToggle(HADashboardSelectSelector)
    /// One of several selectors, by the key the value is kept under next to `active_choice`.
    case choose(choices: [String: HADashboardSelector], translationKey: String?)
    case colorRGB
    case colorTemp(HADashboardColorTempSelector)
    case condition(options: HADashboardValue)
    case configEntry(integration: String?)
    case constant(value: HADashboardValue, label: String?, translationKey: String?)
    case conversationAgent(language: String?)
    case country(countries: [String], noSort: Bool)
    case date
    case datetime
    case device(HADashboardDeviceSelector)
    case deviceClass(domain: String?, isMultiple: Bool)
    case duration(HADashboardDurationSelector)
    case entity(HADashboardEntitySelector)
    case entityName(entityId: String?, allowsCustom: Bool)
    case file(accept: String?)
    case floor(HADashboardPlaceSelector)
    case icon(placeholder: String?)
    case label(isMultiple: Bool)
    case language(languages: [String], nativeName: Bool, noSort: Bool)
    case location(radius: Bool, icon: String?)
    case media(options: HADashboardValue)
    case navigation(options: HADashboardValue)
    case number(HADashboardNumberSelector)
    case numericThreshold(options: HADashboardValue)
    case object(options: HADashboardValue)
    case period(options: [String])
    case qrCode(data: String, scale: Double?, errorCorrectionLevel: String?)
    case select(HADashboardSelectSelector)
    case selector
    case serialPort
    case state(HADashboardStateSelector)
    case stateClass(isMultiple: Bool)
    case statistic(deviceClass: String?, isMultiple: Bool)
    case stt(language: String?)
    case target(HADashboardTargetSelector)
    case template
    case text(HADashboardTextSelector)
    case theme(includeDefault: Bool)
    case time(noSecond: Bool)
    case timezone
    case trigger(options: HADashboardValue)
    case tts(language: String?)
    case ttsVoice(engineId: String?, language: String?)
    case uiAction(options: HADashboardValue)
    case uiCardFeatures(options: HADashboardValue)
    case uiClockDateFormat
    case uiClockTimeFormat
    case uiColor(options: HADashboardValue)
    case uiCondition(options: HADashboardValue)
    case uiEntityContent(HADashboardEntityContentSelector)
    case uiStateContent(entityId: String?, allowsName: Bool, allowsContext: Bool)
    case uiTimeFormat(dateOnly: Bool)
    case unitOfMeasurement(options: HADashboardValue)
    case unknown(type: String, options: HADashboardValue)

    /// Reads a selector from the mapping it is written as. `nil` when it is not one: not a
    /// mapping, or one with no key.
    public init?(_ value: HADashboardValue) {
        guard let object = value.objectValue, let key = object.keys.min() else {
            return nil
        }
        // `null` options read as no options, as `{"boolean": null}` is written.
        let options = object[key] ?? .object([:])
        self.init(type: key, options: options.isNull ? .object([:]) : options)
    }

    // The one switch from a selector's type to its model: as long as the frontend's list of them.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    init(type key: String, options: HADashboardValue) {
        let type = HADashboardSelectorType(rawValue: key) ?? .unknown
        switch type {
        case .action: self = .action(options: options)
        case .addon: self = .addon(name: options["name"]?.stringValue, slug: options["slug"]?.stringValue)
        case .app: self = .app(name: options["name"]?.stringValue, slug: options["slug"]?.stringValue)
        case .area: self = .area(HADashboardPlaceSelector(options))
        case .areasDisplay: self = .areasDisplay
        case .assistPipeline: self = .assistPipeline(includeLastUsed: options.flag("include_last_used"))
        case .attribute:
            self = .attribute(
                entityIds: options.oneOrMany("entity_id").compactMap(\.stringValue),
                hideAttributes: options["hide_attributes"]?.stringArrayValue ?? []
            )
        case .automationBehavior: self = .automationBehavior(options: options)
        case .backupLocation: self = .backupLocation
        case .boolean: self = .boolean
        case .buttonToggle: self = .buttonToggle(HADashboardSelectSelector(options))
        case .choose:
            var choices: [String: HADashboardSelector] = [:]
            for (name, choice) in options["choices"]?.objectValue ?? [:] {
                if let selector = choice["selector"].flatMap(HADashboardSelector.init) {
                    choices[name] = selector
                }
            }
            self = .choose(choices: choices, translationKey: options["translation_key"]?.stringValue)
        case .colorRGB: self = .colorRGB
        case .colorTemp: self = .colorTemp(HADashboardColorTempSelector(options))
        case .condition: self = .condition(options: options)
        case .configEntry: self = .configEntry(integration: options["integration"]?.stringValue)
        case .constant:
            self = .constant(
                value: options["value"] ?? .null,
                label: options["label"]?.stringValue,
                translationKey: options["translation_key"]?.stringValue
            )
        case .conversationAgent: self = .conversationAgent(language: options["language"]?.stringValue)
        case .country:
            self = .country(countries: options["countries"]?.stringArrayValue ?? [], noSort: options.flag("no_sort"))
        case .date: self = .date
        case .datetime: self = .datetime
        case .device: self = .device(HADashboardDeviceSelector(options))
        case .deviceClass:
            self = .deviceClass(domain: options["domain"]?.stringValue, isMultiple: options.flag("multiple"))
        case .duration: self = .duration(HADashboardDurationSelector(options))
        case .entity: self = .entity(HADashboardEntitySelector(options))
        case .entityName:
            self = .entityName(
                entityId: options["entity_id"]?.stringValue,
                allowsCustom: options["allow_custom"]?.boolValue ?? true
            )
        case .file: self = .file(accept: options["accept"]?.stringValue)
        case .floor: self = .floor(HADashboardPlaceSelector(options))
        case .icon: self = .icon(placeholder: options["placeholder"]?.stringValue)
        case .label: self = .label(isMultiple: options.flag("multiple"))
        case .language:
            self = .language(
                languages: options["languages"]?.stringArrayValue ?? [],
                nativeName: options.flag("native_name"),
                noSort: options.flag("no_sort")
            )
        case .location: self = .location(radius: options.flag("radius"), icon: options["icon"]?.stringValue)
        case .media: self = .media(options: options)
        case .navigation: self = .navigation(options: options)
        case .number: self = .number(HADashboardNumberSelector(options))
        case .numericThreshold: self = .numericThreshold(options: options)
        case .object: self = .object(options: options)
        case .period: self = .period(options: options["options"]?.stringArrayValue ?? [])
        case .qrCode:
            self = .qrCode(
                data: options["data"]?.stringValue ?? "",
                scale: options["scale"]?.doubleValue,
                errorCorrectionLevel: options["error_correction_level"]?.stringValue
            )
        case .select: self = .select(HADashboardSelectSelector(options))
        case .selector: self = .selector
        case .serialPort: self = .serialPort
        case .state:
            self = .state(HADashboardStateSelector(options))
        case .stateClass: self = .stateClass(isMultiple: options.flag("multiple"))
        case .statistic:
            self = .statistic(deviceClass: options["device_class"]?.stringValue, isMultiple: options.flag("multiple"))
        case .stt: self = .stt(language: options["language"]?.stringValue)
        case .target: self = .target(HADashboardTargetSelector(options))
        case .template: self = .template
        case .text: self = .text(HADashboardTextSelector(options))
        case .theme: self = .theme(includeDefault: options.flag("include_default"))
        case .time: self = .time(noSecond: options.flag("no_second"))
        case .timezone: self = .timezone
        case .trigger: self = .trigger(options: options)
        case .tts: self = .tts(language: options["language"]?.stringValue)
        case .ttsVoice:
            self = .ttsVoice(engineId: options["engineId"]?.stringValue, language: options["language"]?.stringValue)
        case .uiAction: self = .uiAction(options: options)
        case .uiCardFeatures: self = .uiCardFeatures(options: options)
        case .uiClockDateFormat: self = .uiClockDateFormat
        case .uiClockTimeFormat: self = .uiClockTimeFormat
        case .uiColor: self = .uiColor(options: options)
        case .uiCondition: self = .uiCondition(options: options)
        case .uiEntityContent: self = .uiEntityContent(HADashboardEntityContentSelector(options))
        case .uiStateContent:
            self = .uiStateContent(
                entityId: options["entity_id"]?.stringValue,
                allowsName: options.flag("allow_name"),
                allowsContext: options.flag("allow_context")
            )
        case .uiTimeFormat: self = .uiTimeFormat(dateOnly: options.flag("date_only"))
        case .unitOfMeasurement: self = .unitOfMeasurement(options: options)
        case .unknown: self = .unknown(type: key, options: options)
        }
    }

    /// The value a required field of this selector starts with when the form gives it none: the
    /// frontend's `getSelectorInitialValue`. `nil` for a selector the frontend leaves empty.
    public var initialValue: HADashboardValue? {
        switch self {
        case .action, .condition, .trigger:
            return []
        case .addon, .attribute, .file, .serialPort, .template, .icon:
            return ""
        case .boolean:
            return false
        case let .area(place):
            return place.isMultiple ? [] : ""
        case let .device(device):
            return device.isMultiple ? [] : ""
        case let .entity(entity):
            return entity.isMultiple ? [] : ""
        case let .label(isMultiple):
            return isMultiple ? [] : ""
        case let .state(state):
            return state.isMultiple ? [] : ""
        case let .deviceClass(_, isMultiple), let .stateClass(isMultiple):
            return isMultiple ? [] : nil
        case let .text(text):
            return text.isMultiple ? [] : ""
        case .colorRGB:
            return [0, 0, 0]
        case let .constant(value, _, _):
            return value
        case let .country(countries, _):
            return countries.first.map(HADashboardValue.string)
        case let .language(languages, _, _):
            return languages.first.map(HADashboardValue.string)
        case .duration:
            return ["hours": 0, "minutes": 0, "seconds": 0]
        case let .number(number):
            return .number(number.minimum ?? 0)
        case let .select(select):
            guard let first = select.options.first?.value else {
                return nil
            }
            return select.isMultiple ? [.string(first)] : .string(first)
        case .target:
            return .object([:])
        case .time:
            return "00:00:00"
        case let .object(options):
            return options.flag("multiple") ? [] : ""
        case let .choose(choices, _):
            guard let first = choices.keys.min() else {
                return .object([:])
            }
            var value: [String: HADashboardValue] = ["active_choice": .string(first)]
            value[first] = choices[first]?.initialValue
            return .object(value)
        default:
            return nil
        }
    }

    /// What kind of selector this is.
    public var type: HADashboardSelectorType {
        if case let .unknown(type, _) = self {
            return HADashboardSelectorType(rawValue: type) ?? .unknown
        }
        return Self.types[String(describing: self).prefix { $0 != "(" }.description] ?? .unknown
    }

    /// The types by the name of their case.
    private static let types: [String: HADashboardSelectorType] = Dictionary(
        uniqueKeysWithValues: HADashboardSelectorType.allCases.map { ("\($0)", $0) }
    )
}
