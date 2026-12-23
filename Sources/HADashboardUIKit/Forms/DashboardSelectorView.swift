import HAKit
import SwiftUI

/// One field of a form drawn for its selector: the frontend's `ha-selector`, which picks the
/// `ha-selector-<type>` element a selector's type is drawn by. Each is the design system's field
/// for it; the entities, devices, areas and floors it offers are the dashboard's context's, the
/// labels and entries those of `\.dashboardSelectorSources`.
///
/// The value is the one the server is sent, as the frontend writes it. Selectors only the
/// frontend's editors draw (actions, conditions, triggers, objects…) are edited as their JSON.
public struct DashboardSelectorView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardSelectorSources) private var sources
    @Binding private var value: HADashboardValue?
    private let selector: HADashboardSelector
    private let label: String
    private let helper: String?
    private let isRequired: Bool
    private let isDisabled: Bool
    private let localize: (String) -> String?

    /// - Parameters:
    ///   - localize: The words of a selector's translation key (`<key>.options.<value>`), the
    ///     server's for the form's integration; `nil` when it has none.
    public init(
        selector: HADashboardSelector,
        value: Binding<HADashboardValue?>,
        label: String,
        helper: String? = nil,
        isRequired: Bool = false,
        isDisabled: Bool = false,
        localize: @escaping (String) -> String? = { _ in nil }
    ) {
        self.selector = selector
        _value = value
        self.label = label
        self.helper = helper
        self.isRequired = isRequired
        self.isDisabled = isDisabled
        self.localize = localize
    }

    public var body: some View {
        switch selector {
        case let .text(text):
            textField(text)
        case let .number(number):
            numberField(number)
        case .boolean:
            HASwitchField(
                label: label,
                helper: helper,
                isOn: Binding(get: { value?.boolValue ?? false }, set: { value = .bool($0) }),
                isDisabled: isDisabled
            )
        case let .select(select), let .buttonToggle(select):
            selectField(select)
        case .time:
            HATimeInput(
                value: Binding(
                    get: { DashboardSelectorValues.time(value) },
                    set: { value = DashboardSelectorValues.timeValue($0) }
                ),
                label: label,
                helper: helper,
                required: isRequired,
                disabled: isDisabled,
                enableSecond: true,
                format: .twentyFour
            )
        case .date:
            HADateInput(
                value: Binding(
                    get: { DashboardSelectorValues.date(value) },
                    set: { value = DashboardSelectorValues.dateValue($0) }
                ),
                label: label,
                helper: helper,
                disabled: isDisabled,
                required: isRequired,
                canClear: !isRequired
            )
            .environment(\.timeZone, DashboardSelectorValues.calendar.timeZone)
        case .datetime:
            HADateTimeInput(
                value: Binding(
                    get: { DashboardSelectorValues.dateTime(value) },
                    set: { value = DashboardSelectorValues.dateTimeValue($0) }
                ),
                label: label,
                helper: helper,
                isRequired: isRequired,
                isDisabled: isDisabled
            )
            .environment(\.calendar, DashboardSelectorValues.calendar)
        case let .duration(duration):
            durationField(duration)
        case .colorRGB:
            HAColorInput(
                label: label,
                value: Binding(
                    get: { value?.arrayValue?.compactMap(\.intValue) },
                    set: { value = $0.map { .array($0.map { .number(Double($0)) }) } }
                ),
                helper: helper,
                isDisabled: isDisabled
            )
        case let .colorTemp(colorTemp):
            HAColorTemperatureInput(
                label: label,
                value: Binding(get: { value?.doubleValue }, set: { value = $0.map(HADashboardValue.number) }),
                helper: helper,
                minimum: colorTemp.minimum,
                maximum: colorTemp.maximum,
                isMired: colorTemp.unit != .kelvin,
                unit: colorTemp.unit == .kelvin ? "K" : "mired",
                isDisabled: isDisabled
            )
        case let .icon(placeholder):
            HAIconPicker(
                label: label,
                value: value?.stringValue,
                helper: helper,
                placeholder: placeholder,
                isRequired: isRequired,
                isDisabled: isDisabled,
                onChange: { value = $0.map(HADashboardValue.string) }
            )
        case let .entity(entity):
            pickerField(items: entityItems(entity), isMultiple: entity.isMultiple)
        case let .device(device):
            pickerField(items: deviceItems(device), isMultiple: device.isMultiple)
        case let .area(place):
            pickerField(items: areaItems, isMultiple: place.isMultiple)
        case let .floor(place):
            pickerField(items: floorItems, isMultiple: place.isMultiple)
        case let .label(isMultiple):
            pickerField(items: labelItems, isMultiple: isMultiple)
        case let .configEntry(integration):
            pickerField(items: configEntryItems(integration), isMultiple: false)
        case let .target(target):
            HATargetPicker(
                label: label,
                value: DashboardSelectorValues.target(value),
                items: [
                    .floor: floorItems,
                    .area: areaItems,
                    .label: labelItems,
                    .device: deviceItems(HADashboardDeviceSelector(filters: target.deviceFilters)),
                    .entity: entityItems(HADashboardEntitySelector(filters: target.entityFilters)),
                ],
                kindTitle: kindTitle,
                helper: helper,
                isDisabled: isDisabled,
                onChange: { value = DashboardSelectorValues.targetValue($0) }
            )
        case let .attribute(entityIds, hideAttributes):
            pickerField(items: attributeItems(entityIds, hidden: hideAttributes), isMultiple: false, custom: true)
        case let .state(entityIds, attribute, isMultiple):
            pickerField(items: stateItems(entityIds, attribute: attribute), isMultiple: isMultiple, custom: true)
        case let .language(languages, nativeName, _):
            pickerField(items: languageItems(languages, nativeName: nativeName), isMultiple: false)
        case let .country(countries, _):
            pickerField(items: countryItems(countries), isMultiple: false)
        case .timezone:
            pickerField(
                items: TimeZone.knownTimeZoneIdentifiers.map { HAPickerItem(id: $0, primary: $0) },
                isMultiple: false
            )
        case let .constant(constant, constantLabel, _):
            HAListItemText(headline: label, supportingText: constantLabel ?? constant.stringValue)
        case let .qrCode(data, _, _):
            HAQRCode(data: data)
                .frame(maxWidth: 200)
        case let .choose(choices, translationKey):
            chooseField(choices, translationKey: translationKey)
        case .template:
            HATextArea(
                label: label,
                text: Binding(get: { value?.stringValue ?? "" }, set: { value = .string($0) }),
                isRequired: isRequired,
                isDisabled: isDisabled
            )
        case .action, .condition, .trigger, .object, .navigation, .uiAction, .uiColor, .media, .location,
             .numericThreshold, .automationBehavior, .unitOfMeasurement, .selector, .areasDisplay:
            jsonField
        case .addon, .app, .assistPipeline, .backupLocation, .conversationAgent, .deviceClass, .entityName,
             .period, .serialPort, .stateClass, .statistic, .stt, .theme, .tts, .ttsVoice, .uiClockDateFormat,
             .uiStateContent, .uiTimeFormat:
            // What these offer is read from the server by the frontend's own pickers; the value is
            // typed as the server takes it.
            pickerField(
                items: value?.stringValue.map { [HAPickerItem(id: $0, primary: $0)] } ?? [],
                isMultiple: false,
                custom: true
            )
        case .file, .unknown:
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HAAlertView(String(format: context.strings.form.fieldUnavailable, label), alertType: .info)
                if let helper {
                    HAInputHelperText(helper)
                }
            }
        }
    }

    // MARK: Text and numbers

    private func textField(_ text: HADashboardTextSelector) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            if text.isMultiple {
                HAMultiPickerField(
                    label: label,
                    values: DashboardSelectorValues.list(value),
                    items: [],
                    allowsCustomValue: true,
                    isDisabled: isDisabled,
                    onChange: { value = .array($0.map(HADashboardValue.string)) }
                )
            } else if text.isMultiline {
                HATextArea(
                    label: label,
                    text: stringBinding,
                    placeholder: text.placeholder,
                    isRequired: isRequired,
                    isDisabled: isDisabled
                )
            } else {
                HAInput(
                    label: label,
                    text: stringBinding,
                    prefix: text.prefix,
                    suffix: text.suffix,
                    placeholder: text.placeholder,
                    isRequired: isRequired,
                    keepsCase: Self.keepsCase(text),
                    type: Self.inputType(text.type),
                    isDisabled: isDisabled
                )
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }

    /// Whether a text is taken as typed, neither capitalised nor corrected: an address, an e-mail
    /// or a password, and what a form says is filled in from what the device knows or not at all
    /// (`autocomplete`, as a username or an id is), which the keyboard has no business rewriting.
    static func keepsCase(_ text: HADashboardTextSelector) -> Bool {
        switch text.type {
        case .password, .email, .url: return true
        default: break
        }
        guard let autocomplete = text.autocomplete?.lowercased() else {
            return false
        }
        return !["on", "name", "given-name", "family-name", "nickname", "organization"].contains(autocomplete)
    }

    /// The design system's input type for a text selector's HTML one; the frontend's date and time
    /// pickers are typed as text.
    static func inputType(_ type: HADashboardTextSelectorType?) -> HAInputType {
        switch type {
        case .password: .password
        case .email: .email
        case .url: .url
        case .tel: .tel
        case .search: .search
        case .number: .number
        case .text, .date, .month, .week, .time, .datetimeLocal, .color, .unknown, nil: .text
        }
    }

    private var stringBinding: Binding<String> {
        Binding(
            get: { value?.stringValue ?? "" },
            set: { value = $0.isEmpty && !isRequired ? nil : .string($0) }
        )
    }

    private func numberField(_ number: HADashboardNumberSelector) -> some View {
        let unit = number.unit.map { unit in
            number.translationKey.flatMap { localize("\($0).unit_of_measurement.\(unit)") } ?? unit
        }
        return HANumberInput(
            label: label,
            value: Binding(get: { value?.doubleValue }, set: { value = $0.map(HADashboardValue.number) }),
            helper: helper,
            mode: number.isBox ? .box : .slider,
            minimum: number.minimum,
            maximum: number.maximum,
            step: number.step,
            unit: unit,
            isRequired: isRequired,
            isDisabled: isDisabled
        )
    }

    private func durationField(_ duration: HADashboardDurationSelector) -> some View {
        let parsed = DashboardSelectorValues.duration(value)
        return HADurationInput(
            value: Binding(
                get: { DashboardSelectorValues.duration(value).components },
                set: {
                    value = DashboardSelectorValues.durationValue(
                        $0,
                        isNegative: DashboardSelectorValues.duration(value).isNegative,
                        selector: duration
                    )
                }
            ),
            isNegative: Binding(
                get: { parsed.isNegative },
                set: {
                    value = DashboardSelectorValues.durationValue(
                        DashboardSelectorValues.duration(value).components,
                        isNegative: $0,
                        selector: duration
                    )
                }
            ),
            label: label,
            helper: helper,
            required: isRequired,
            disabled: isDisabled,
            enableDay: duration.enableDay,
            enableSecond: duration.enableSecond,
            enableMillisecond: duration.enableMillisecond,
            allowNegative: duration.allowNegative
        )
    }

    // MARK: Choices

    /// The options with the words of the selector's translation key, sorted when it asks.
    private func options(_ select: HADashboardSelectSelector) -> [HADashboardSelectOption] {
        let options = select.options.map { option in
            guard let key = select.translationKey, let label = localize("\(key).options.\(option.value)") else {
                return option
            }
            return HADashboardSelectOption(
                value: option.value,
                label: label,
                description: option.description,
                isDisabled: option.isDisabled
            )
        }
        return select.sort
            ? options.sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
            : options
    }

    @ViewBuilder
    private func selectField(_ select: HADashboardSelectSelector) -> some View {
        let options = options(select)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            switch select.resolvedMode {
            case .list where select.isMultiple:
                HACheckboxList(
                    label: label,
                    options: options.map { HAChoiceOption(id: $0.value, label: $0.label, isDisabled: $0.isDisabled) },
                    selection: Binding(
                        get: { DashboardSelectorValues.list(value) },
                        set: { value = .array($0.map(HADashboardValue.string)) }
                    ),
                    isDisabled: isDisabled
                )
            case .list:
                HARadioGroup(
                    label: label,
                    options: options.map { HAChoiceOption(id: $0.value, label: $0.label, isDisabled: $0.isDisabled) },
                    selection: Binding(get: { value?.stringValue }, set: { value = $0.map(HADashboardValue.string) }),
                    isDisabled: isDisabled
                )
            case .box:
                Text(label)
                    .haFont(.system(size: 14))
                HASelectBox(
                    options: options.map {
                        HASelectBoxOption(
                            id: $0.value,
                            label: $0.label,
                            description: $0.description,
                            isDisabled: $0.isDisabled
                        )
                    },
                    selection: Binding(get: { value?.stringValue }, set: { value = $0.map(HADashboardValue.string) }),
                    maxColumns: select.boxMaxColumns ?? 1,
                    isDisabled: isDisabled
                )
            case .dropdown, .unknown:
                if select.isMultiple || select.allowsCustomValue {
                    pickerField(
                        items: options.map { HAPickerItem(id: $0.value, primary: $0.label, secondary: $0.description) },
                        isMultiple: select.isMultiple,
                        custom: select.allowsCustomValue,
                        showsHelper: false
                    )
                } else {
                    HASelect(
                        label: isRequired ? "\(label)*" : label,
                        options: options.map { HASelectOption(id: $0.value, title: $0.label) },
                        selection: Binding(get: { value?.stringValue ?? "" }, set: { value = .string($0) })
                    )
                    .disabled(isDisabled)
                }
            }
            if let helper {
                HAInputHelperText(helper)
            }
        }
    }

    private func chooseField(_ choices: [String: HADashboardSelector], translationKey: String?) -> some View {
        let keys = choices.keys.sorted()
        let active = value?["active_choice"]?.stringValue ?? keys.first ?? ""
        return VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HASelect(
                label: label,
                options: keys.map { key in
                    HASelectOption(id: key, title: translationKey.flatMap { localize("\($0).choices.\(key)") } ?? key)
                },
                selection: Binding(
                    get: { active },
                    set: { key in
                        var object = value?.objectValue ?? [:]
                        object["active_choice"] = .string(key)
                        value = .object(object)
                    }
                )
            )
            if let choice = choices[active] {
                DashboardSelectorView(
                    selector: choice,
                    value: Binding(
                        get: { value?[active] },
                        set: { newValue in
                            var object = value?.objectValue ?? [:]
                            object["active_choice"] = .string(active)
                            object[active] = newValue
                            value = .object(object)
                        }
                    ),
                    label: label,
                    helper: helper,
                    isRequired: isRequired,
                    isDisabled: isDisabled,
                    localize: localize
                )
            }
        }
    }

    // MARK: Pickers

    private func pickerField(
        items: [HAPickerItem],
        isMultiple: Bool,
        custom: Bool = false,
        showsHelper: Bool = true
    ) -> some View {
        Group {
            if isMultiple {
                HAMultiPickerField(
                    label: label,
                    values: DashboardSelectorValues.list(value),
                    items: items,
                    helper: showsHelper ? helper : nil,
                    allowsCustomValue: custom,
                    isDisabled: isDisabled,
                    onChange: { value = .array($0.map(HADashboardValue.string)) }
                )
            } else {
                HAPickerField(
                    label: label,
                    value: value?.stringValue,
                    items: items,
                    helper: showsHelper ? helper : nil,
                    unknownItemText: context.strings.form.unknownItem,
                    allowsCustomValue: custom,
                    isRequired: isRequired,
                    isDisabled: isDisabled,
                    onChange: { value = $0.map(HADashboardValue.string) }
                )
            }
        }
    }

    private func kindTitle(_ kind: HATargetKind) -> String {
        let strings = context.strings.form
        return switch kind {
        case .floor: strings.targetFloor
        case .area: strings.targetArea
        case .label: strings.targetLabel
        case .device: strings.targetDevice
        case .entity: strings.targetEntity
        }
    }

    /// The entities the selector offers, as the frontend's entity picker lists them: by name, with
    /// their device's or area's name under.
    private func entityItems(_ selector: HADashboardEntitySelector) -> [HAPickerItem] {
        let hass = context.hass
        return context.states.snapshot.all
            .filter { entity in
                let attributes = entity.attributes.dictionary
                return selector.offers(
                    entityId: entity.entityId,
                    deviceClass: attributes["device_class"] as? String,
                    integration: hass.entities[entity.entityId]?.platform,
                    supportedFeatures: (attributes["supported_features"] as? NSNumber)?.intValue ?? 0,
                    unit: attributes["unit_of_measurement"] as? String
                )
            }
            .map { entity in
                let entry = hass.entities[entity.entityId]
                let device = entry?.deviceId.flatMap { hass.devices[$0] }
                let areaId = entry?.areaId ?? device?.areaId
                let area = areaId.flatMap { id in hass.areas.first { $0.areaId == id }?.name }
                return HAPickerItem(
                    id: entity.entityId,
                    primary: context.presenter.name(entityId: entity.entityId, entity: entity),
                    secondary: [device?.displayName, area].compactMap { $0 }.joined(separator: " · "),
                    icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
                    searchTerms: [entity.entityId]
                )
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    /// The devices the selector offers: those with an entity its entity filters let through, when
    /// it has any. What the device registry holds of a device's make is not in the context, so the
    /// device filters are not applied.
    private func deviceItems(_ selector: HADashboardDeviceSelector) -> [HAPickerItem] {
        let hass = context.hass
        let entityDevices: Set<String>? = selector.entityFilters.isEmpty ? nil : Set(
            entityItems(HADashboardEntitySelector(filters: selector.entityFilters))
                .compactMap { hass.entities[$0.id]?.deviceId }
        )
        return hass.devices.values
            .filter { device in !device.isService && entityDevices.map { $0.contains(device.id) } ?? true }
            .compactMap { device in
                device.displayName.map { name in
                    HAPickerItem(
                        id: device.id,
                        primary: name,
                        secondary: device.areaId.flatMap { id in hass.areas.first { $0.areaId == id }?.name },
                        icon: .devicesIcon
                    )
                }
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    private var areaItems: [HAPickerItem] {
        let floors = context.hass.floors
        return context.hass.areas.map { area in
            HAPickerItem(
                id: area.areaId,
                primary: area.name,
                secondary: area.floorId.flatMap { id in floors.first { $0.floorId == id }?.name },
                icon: area.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon) }
                    ?? .textureBoxIcon
            )
        }
    }

    private var floorItems: [HAPickerItem] {
        context.hass.floors.map { floor in
            HAPickerItem(
                id: floor.floorId,
                primary: floor.name,
                icon: MaterialDesignIcons(serversideValueNamed: floor.displayIcon, fallback: .homeFloorAIcon)
            )
        }
    }

    private var labelItems: [HAPickerItem] {
        sources.labels.map { label in
            HAPickerItem(
                id: label.labelId,
                primary: label.name,
                secondary: label.description,
                icon: label.icon
                    .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .labelIcon) } ?? .labelIcon
            )
        }
    }

    private func configEntryItems(_ integration: String?) -> [HAPickerItem] {
        sources.configEntries
            .filter { entry in integration.map { entry.domain == $0 } ?? true }
            .map { entry in
                HAPickerItem(
                    id: entry.entryId,
                    primary: entry.title,
                    secondary: context.presenter.integrationName(entry.domain)
                )
            }
    }

    /// The attributes of the selector's entity, by their names.
    private func attributeItems(_ entityIds: [String], hidden: [String]) -> [HAPickerItem] {
        guard let entity = entityIds.first.flatMap(context.states.entity) else {
            return []
        }
        return entity.attributes.dictionary.keys.sorted()
            .filter { !hidden.contains($0) }
            .map { HAPickerItem(id: $0, primary: context.presenter.attributeName($0, of: entity), secondary: $0) }
    }

    /// The states the selector's entity can be in that the frontend knows of: its current one, and
    /// the options of an entity that lists them.
    private func stateItems(_ entityIds: [String], attribute: String?) -> [HAPickerItem] {
        guard let entity = entityIds.first.flatMap(context.states.entity) else {
            return []
        }
        if attribute != nil {
            return []
        }
        let options = (entity.attributes.dictionary["options"] as? [String]) ?? [entity.state]
        return options.map { HAPickerItem(id: $0, primary: context.presenter.stateName($0, of: entity)) }
    }

    private func languageItems(_ languages: [String], nativeName: Bool) -> [HAPickerItem] {
        let codes = languages.isEmpty ? Locale.LanguageCode.isoLanguageCodes.map(\.identifier) : languages
        return codes.map { code in
            let locale = nativeName ? Locale(identifier: code) : Locale.current
            return HAPickerItem(id: code, primary: locale.localizedString(forIdentifier: code) ?? code, secondary: code)
        }
        .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    private func countryItems(_ countries: [String]) -> [HAPickerItem] {
        let codes = countries.isEmpty ? Locale.Region.isoRegions.map(\.identifier).filter { $0.count == 2 } : countries
        return codes.map { code in
            HAPickerItem(
                id: code,
                primary: Locale.current.localizedString(forRegionCode: code) ?? code,
                secondary: code
            )
        }
        .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    // MARK: JSON

    private var jsonField: some View {
        DashboardJSONField(label: label, helper: helper, value: $value, isRequired: isRequired, isDisabled: isDisabled)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardSelectorView(
                selector: .text(HADashboardTextSelector(type: .url)),
                value: .constant("http://192.168.1.20"),
                label: "Host",
                helper: "The address of the device.",
                isRequired: true
            )
            DashboardSelectorView(
                selector: .number(HADashboardNumberSelector(minimum: 0, maximum: 100, unit: "%")),
                value: .constant(40),
                label: "Brightness"
            )
            DashboardSelectorView(selector: .boolean, value: .constant(true), label: "Enabled")
            DashboardSelectorView(
                selector: .select(HADashboardSelectSelector(options: [
                    HADashboardSelectOption(value: "auto", label: "Automatic"),
                    HADashboardSelectOption(value: "manual", label: "Manual"),
                ])),
                value: .constant("auto"),
                label: "Mode"
            )
            DashboardSelectorView(
                selector: .entity(HADashboardEntitySelector()),
                value: .constant("light.kitchen"),
                label: "Entity"
            )
        }
        .padding()
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
