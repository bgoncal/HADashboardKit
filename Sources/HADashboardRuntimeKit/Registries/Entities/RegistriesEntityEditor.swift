import Foundation
import HAEntityDisplayKit

/// The entity settings (`entity-registry-settings-editor` in `entity-registry-settings`): the
/// form's fields for an entity, what it starts with, what it sends, and the rules around it.
///
/// The form's values are kept by ``RegistriesEntityField``. What the frontend shows or locks as
/// the user types is written in each field's `visible`: the name of a main entity, the visible
/// switch of a disabled entity, the area of an entity that is where its device is.
public enum RegistriesEntityEditor {
    /// The choice that leaves a setting to the entity's integration (`DEFAULT_DEVICE_CLASS`, and
    /// the precision select's `default`).
    public static let defaultOption = "default"
    /// The decimals a sensor can be shown with (`PRECISIONS`).
    public static let precisions = Array(0 ... 6)
    /// The zone a scanner's devices are home in unless the user picks another.
    public static let homeZone = "zone.home"
    /// The device class a switch has unless it is an outlet.
    static let switchClass = "switch"
    static let outletClass = "outlet"
    private static let byUser = "user"

    // MARK: - What is shown

    private static func entityDomain(_ input: RegistriesEntityEditorInput) -> Domain? {
        Domain(entityId: input.entry.entityId)
    }

    /// Whether what the entity is shown as can be picked: a cover or a binary sensor. A template
    /// binary sensor set up from the interface has its type in its own options instead
    /// (`_showDeviceClassSelect`).
    public static func showsDeviceClass(_ input: RegistriesEntityEditorInput) -> Bool {
        guard let domain = entityDomain(input), EntityTypeOptions.classes[domain] != nil else {
            return false
        }
        return !(domain == .binarySensor && input.entry.platform == "template" && input.entry.configEntryId != nil)
    }

    /// Whether a unit can be picked: a sensor or a number that says what it measures, in a unit
    /// the server can convert.
    public static func showsUnit(_ input: RegistriesEntityEditorInput) -> Bool {
        guard let domain = entityDomain(input), domain == .sensor || domain == .number,
              input.effectiveDeviceClass != nil, let unit = input.stateUnit, !unit.isEmpty else {
            return false
        }
        return input.convertibleUnits.contains(unit)
    }

    /// Whether the decimals can be picked: a sensor whose device class is a number's, or that
    /// has a unit or a state class.
    public static func showsPrecision(_ input: RegistriesEntityEditorInput) -> Bool {
        guard entityDomain(input) == .sensor else {
            return false
        }
        let isNumeric = input.effectiveDeviceClass.map { SensorNumericDeviceClass(rawValue: $0) != nil } ?? false
        return isNumeric || isSet(input.attributes["unit_of_measurement"]) || isSet(input.attributes["state_class"])
    }

    /// Whether a zone can be picked: a device tracker fed by a scanner.
    public static func showsAssociatedZone(_ input: RegistriesEntityEditorInput) -> Bool {
        guard entityDomain(input) == .deviceTracker,
              let source = input.attributes["source_type"]?.stringValue else {
            return false
        }
        return RegistriesScannerSourceType.scanners.contains(RegistriesScannerSourceType(rawValue: source) ?? .unknown)
    }

    /// Whether the entity has a default code: a lock or an alarm panel.
    public static func showsDefaultCode(_ input: RegistriesEntityEditorInput) -> Bool {
        entityDomain(input) == .lock || entityDomain(input) == .alarmControlPanel
    }

    /// A value that is there and truthy, as the frontend's `||` reads an attribute.
    private static func isSet(_ value: HADashboardValue?) -> Bool {
        switch value {
        case nil, .null?, .string("")?, .bool(false)?: false
        default: true
        }
    }

    /// What the warning above the form says of an entity with no state, `nil` for one that has
    /// a state.
    public static func status(_ input: RegistriesEntityEditorInput) -> RegistriesEntityStatus? {
        guard input.state == nil else {
            return nil
        }
        if input.isDeviceDisabled {
            return .deviceDisabled
        }
        if let disabledBy = input.entry.disabledBy {
            return .disabled(canEnable: disabledBy == .user || disabledBy == .integration)
        }
        return .unavailable
    }

    /// Whether the enabled switch is the user's to change: not while the entity's device is
    /// disabled, nor when something other than the user or its integration disabled it.
    public static func canChangeEnabled(_ input: RegistriesEntityEditorInput) -> Bool {
        if input.isDeviceDisabled {
            return false
        }
        guard let disabledBy = input.entry.disabledBy else {
            return true
        }
        return disabledBy == .user || disabledBy == .integration
    }

    /// Who disabled the entity, when the form says it cannot be changed (`enabled_cause`).
    public static func disabledCause(_ input: RegistriesEntityEditorInput) -> RegistryDisabler? {
        guard let disabledBy = input.entry.disabledBy, disabledBy != .user, disabledBy != .integration else {
            return nil
        }
        return disabledBy
    }

    /// Who hid the entity, when it was not the user (`hidden_cause`).
    public static func hiddenCause(_ input: RegistriesEntityEditorInput) -> RegistriesEntityHider? {
        guard let hiddenBy = input.entry.hiddenBy, hiddenBy != .user else {
            return nil
        }
        return hiddenBy
    }

    // MARK: - The form

    /// The fields of the form for an entity, in the frontend's order.
    ///
    /// - Parameters:
    ///   - strings: The words of the choices: device classes, colours, "Default (…)".
    ///   - number: Writes the entity's reading with a number of decimals, `nil` for as it is, in
    ///     the user's format: what each precision is called.
    public static func fields(
        _ input: RegistriesEntityEditorInput,
        strings: RegistriesStrings = RegistriesStrings(),
        number: (_ reading: Double, _ decimals: Int?) -> String = RegistriesEntityEditor.number
    ) -> [HADashboardFormField] {
        let entry = input.entry
        let words = strings.entities
        let domain = entityDomain(input)
        var fields: [HADashboardFormField] = []
        func add(
            _ field: RegistriesEntityField,
            _ selector: HADashboardSelector,
            isRequired: Bool = false,
            isDisabled: Bool = false,
            visible: HADashboardValue? = nil
        ) {
            fields.append(HADashboardFormField(
                name: field.rawValue,
                kind: .selector(selector),
                isRequired: isRequired,
                isDisabled: isDisabled,
                visible: visible
            ))
        }
        if input.hasDevice {
            add(.mainEntity, .boolean)
        }
        add(.name, .text(HADashboardTextSelector()), visible: isNot(.mainEntity, true))
        add(.icon, .icon(placeholder: entry.originalIcon ?? input.attributes["icon"]?.stringValue))
        if domain == .switch {
            add(.switchAs, .select(HADashboardSelectSelector(
                options: [
                    HADashboardSelectOption(value: switchClass, label: words.domainName(Domain.switch.rawValue)),
                    HADashboardSelectOption(
                        value: outletClass,
                        label: words.deviceClassName(Domain.switch.rawValue, outletClass)
                    ),
                ],
                mode: .dropdown
            )))
        }
        if showsDeviceClass(input) {
            add(.deviceClass, .select(HADashboardSelectSelector(
                options: deviceClassOptions(input, strings: words),
                mode: .dropdown
            )))
        }
        if showsUnit(input), domain == .number {
            add(.unitOfMeasurement, unitSelector(input))
        }
        if showsDefaultCode(input) {
            add(.defaultCode, .text(HADashboardTextSelector(type: .password)))
        }
        if domain == .calendar {
            add(.calendarColor, .select(HADashboardSelectSelector(
                options: RegistriesThemeColor.palette.map {
                    HADashboardSelectOption(value: $0.rawValue, label: strings.colorName($0))
                },
                allowsCustomValue: true,
                mode: .dropdown
            )))
        }
        if showsAssociatedZone(input) {
            add(.associatedZone, .entity(HADashboardEntitySelector(
                filters: [HADashboardEntitySelectorFilter(domains: [Domain.zone.rawValue])]
            )))
        }
        if showsUnit(input), domain == .sensor {
            add(.unitOfMeasurement, unitSelector(input))
        }
        if showsPrecision(input) {
            add(.precision, .select(HADashboardSelectSelector(
                options: precisionOptions(input, strings: words, number: number),
                mode: .dropdown
            )))
        }
        add(.entityId, .text(HADashboardTextSelector(prefix: "\(entry.domain).", autocomplete: "off")), isRequired: true)
        if entry.deviceId == nil {
            add(.areaId, .area(HADashboardPlaceSelector()))
        }
        add(.labels, .label(isMultiple: true))
        add(.enabled, .boolean, isDisabled: !canChangeEnabled(input))
        add(.visible, .boolean, visible: equals(.enabled, true))
        add(.visibleLocked, .boolean, isDisabled: true, visible: isNot(.enabled, true))
        if entry.deviceId != nil {
            let forced = mustUseDeviceAreaCondition(input)
            add(.useDeviceArea, .boolean, visible: not(forced))
            add(.useDeviceAreaForced, .boolean, isDisabled: true, visible: forced)
            add(
                .areaId,
                .area(HADashboardPlaceSelector()),
                visible: all([not(forced), equals(.useDeviceArea, false)])
            )
        }
        return fields
    }

    private static func unitSelector(_ input: RegistriesEntityEditorInput) -> HADashboardSelector {
        .select(HADashboardSelectSelector(
            options: input.convertibleUnits.map { HADashboardSelectOption(value: $0, label: $0) },
            mode: .dropdown
        ))
    }

    /// The types a cover or a binary sensor can be shown as (`computeDeviceClassOptions`): what
    /// its integration says first, then the classes of the same kind, then the others, each
    /// group by name.
    public static func deviceClassOptions(
        _ input: RegistriesEntityEditorInput,
        strings: RegistriesEntityStrings = RegistriesEntityStrings()
    ) -> [HADashboardSelectOption] {
        guard let domain = entityDomain(input) else {
            return []
        }
        let original = input.entry.originalDeviceClass.flatMap { $0.isEmpty ? nil : $0 }
        let options = EntityTypeOptions.options(for: domain, originalDeviceClass: original)
        let named: ([String]) -> [HADashboardSelectOption] = { classes in
            classes.map { HADashboardSelectOption(value: $0, label: strings.deviceClassName(domain.rawValue, $0)) }
                .sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
        }
        let defaultType = original.map { strings.deviceClassName(domain.rawValue, $0) }
            ?? strings.domainName(domain.rawValue)
        return [HADashboardSelectOption(value: defaultOption, label: strings.typeDefault(defaultType))]
            + named(options.related) + named(options.others)
    }

    /// What each precision is called: the entity's own reading written with it, "15.6", "15.64"
    /// (`_precisionLabel`), after what its integration suggests.
    public static func precisionOptions(
        _ input: RegistriesEntityEditorInput,
        strings: RegistriesEntityStrings = RegistriesEntityStrings(),
        number: (_ reading: Double, _ decimals: Int?) -> String = RegistriesEntityEditor.number
    ) -> [HADashboardSelectOption] {
        let reading = input.state.flatMap(Double.init) ?? 0
        let suggested = input.entry.options(of: Domain.sensor.rawValue)["suggested_display_precision"]?.intValue
        return [HADashboardSelectOption(
            value: defaultOption,
            label: strings.precisionDefault(number(reading, suggested))
        )] + precisions.map { HADashboardSelectOption(value: String($0), label: number(reading, $0)) }
    }

    /// A reading with a number of decimals, `nil` for as few as it needs, in the device's format.
    public static func number(_ reading: Double, decimals: Int?) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = decimals ?? 0
        formatter.maximumFractionDigits = decimals ?? 3
        return formatter.string(from: NSNumber(value: reading)) ?? "\(reading)"
    }

    /// What each field is called.
    public static func labels(_ input: RegistriesEntityEditorInput, strings: RegistriesStrings) -> [String: String] {
        let words = strings.entities
        let deviceArea = input.deviceAreaName.map { "\(words.useDeviceArea) (\($0))" } ?? words.useDeviceArea
        let labels: [RegistriesEntityField: String] = [
            .mainEntity: words.mainEntity(input.deviceName ?? ""),
            .name: words.name,
            .icon: words.icon,
            .switchAs: words.showAs,
            .deviceClass: words.type,
            .unitOfMeasurement: words.unitOfMeasurement,
            .defaultCode: words.defaultCode,
            .calendarColor: words.calendarColor,
            .associatedZone: words.associatedZone,
            .precision: words.precision,
            .entityId: words.entityId,
            .areaId: strings.area,
            .labels: strings.labels,
            .enabled: words.enabledLabel,
            .visible: words.visibleLabel,
            .visibleLocked: words.visibleLabel,
            .useDeviceArea: deviceArea,
            .useDeviceAreaForced: deviceArea,
        ]
        return Dictionary(uniqueKeysWithValues: labels.map { ($0.key.rawValue, $0.value) })
    }

    /// What each field is for, under it: the frontend's supporting texts, with who disabled or
    /// hid the entity before them when it was not the user.
    public static func helpers(_ input: RegistriesEntityEditorInput, strings: RegistriesStrings) -> [String: String] {
        let words = strings.entities
        let disabledWords = disabledCause(input).map { words.enabledCause(words.disabledByName($0)) }
        let hiddenWords = hiddenCause(input).map { words.hiddenCause(words.hiddenByName($0)) }
        let enabled = [disabledWords, words.enabledDescription].compactMap { $0 }.joined(separator: "\n")
        let visible = [hiddenWords, words.hiddenExplanation].compactMap { $0 }.joined(separator: "\n")
        let helpers: [RegistriesEntityField: String] = [
            .mainEntity: words.mainEntityDescription,
            .enabled: enabled,
            .visible: visible,
            .visibleLocked: visible,
            .useDeviceArea: words.changeDeviceSettings(words.changeDeviceAreaLink),
            .useDeviceAreaForced: words.useDeviceAreaRequired(words.changeDeviceAreaLink),
        ]
        return Dictionary(uniqueKeysWithValues: helpers.map { ($0.key.rawValue, $0.value) })
    }

    // MARK: - Conditions

    private static func equals(_ field: RegistriesEntityField, _ value: HADashboardValue) -> HADashboardValue {
        ["field": .string(field.rawValue), "value": value]
    }

    private static func isNot(_ field: RegistriesEntityField, _ value: HADashboardValue) -> HADashboardValue {
        [
            "field": .string(field.rawValue),
            "operator": .string(HADashboardFormConditionOperator.notEq.rawValue),
            "value": value,
        ]
    }

    private static func not(_ condition: HADashboardValue) -> HADashboardValue {
        ["condition": "not", "conditions": [condition]]
    }

    private static func all(_ conditions: [HADashboardValue]) -> HADashboardValue {
        ["condition": "and", "conditions": .array(conditions)]
    }

    /// When the entity is where its device is with no say in it (``usesDeviceArea(_:data:)``),
    /// as a condition on the form's values.
    private static func mustUseDeviceAreaCondition(_ input: RegistriesEntityEditorInput) -> HADashboardValue {
        var alternatives: [HADashboardValue] = []
        if input.hasDevice {
            if !isMainEntityWithOwnArea(input) {
                alternatives.append(equals(.mainEntity, true))
            }
            if (input.entry.originalName ?? "").isEmpty {
                alternatives.append(all([
                    isNot(.mainEntity, true),
                    [
                        "field": .string(RegistriesEntityField.name.rawValue),
                        "operator": .string(HADashboardFormConditionOperator.notExists.rawValue),
                    ],
                ]))
            }
        }
        return ["condition": "or", "conditions": .array(alternatives)]
    }

    // MARK: - The form's values

    /// Whether the entity stands for its device as its entry is: an entity of a device with no
    /// name of its own.
    public static func isMainEntity(_ input: RegistriesEntityEditorInput) -> Bool {
        input.hasDevice && input.entry.entryName == nil
    }

    /// A main entity that had an area of its own when its settings were opened: it keeps it
    /// while it stays the main entity (`_mainEntityWithOwnArea`).
    private static func isMainEntityWithOwnArea(_ input: RegistriesEntityEditorInput) -> Bool {
        isMainEntity(input) && !(input.entry.areaId ?? "").isEmpty
    }

    /// What the form starts with.
    public static func data(of input: RegistriesEntityEditorInput) -> [String: HADashboardValue] {
        let entry = input.entry
        let domain = entityDomain(input)
        var data: [RegistriesEntityField: HADashboardValue] = [:]
        if input.hasDevice {
            data[.mainEntity] = .bool(isMainEntity(input))
        }
        let name = (entry.name ?? "").isEmpty ? entry.originalName ?? "" : entry.name ?? ""
        if !name.isEmpty {
            data[.name] = .string(name)
        }
        if let icon = entry.icon, !icon.isEmpty {
            data[.icon] = .string(icon)
        }
        if domain == .switch {
            data[.switchAs] = .string(input.effectiveDeviceClass == outletClass ? outletClass : switchClass)
        }
        if showsDeviceClass(input) {
            data[.deviceClass] = .string(entry.deviceClass.flatMap { $0.isEmpty ? nil : $0 } ?? defaultOption)
        }
        if showsUnit(input), let unit = input.stateUnit {
            data[.unitOfMeasurement] = .string(unit)
        }
        if showsDefaultCode(input), let code = defaultCode(of: entry), !code.isEmpty {
            data[.defaultCode] = .string(code)
        }
        if domain == .calendar, let color = calendarColor(of: entry) {
            data[.calendarColor] = .string(color)
        }
        if showsAssociatedZone(input) {
            data[.associatedZone] = .string(associatedZone(of: entry))
        }
        if showsPrecision(input) {
            data[.precision] = .string(precision(of: entry).map(String.init) ?? defaultOption)
        }
        data[.entityId] = .string(entry.objectId)
        if let areaId = entry.areaId, !areaId.isEmpty {
            data[.areaId] = .string(areaId)
        }
        data[.labels] = .array(entry.labels.map(HADashboardValue.string))
        data[.enabled] = .bool(entry.disabledBy == nil)
        data[.visible] = .bool(entry.hiddenBy == nil)
        if entry.deviceId != nil {
            data[.useDeviceArea] = .bool((entry.areaId ?? "").isEmpty)
            data[.useDeviceAreaForced] = .bool(true)
        }
        return Dictionary(uniqueKeysWithValues: data.map { ($0.key.rawValue, $0.value) })
    }

    private static func defaultCode(of entry: RegistriesEntityEntry) -> String? {
        entry.options(of: entry.domain)["default_code"].flatMap { $0.isNull ? nil : $0.stringValue }
    }

    private static func calendarColor(of entry: RegistriesEntityEntry) -> String? {
        entry.options(of: Domain.calendar.rawValue)["color"].flatMap { $0.isNull ? nil : $0.stringValue }
            .flatMap { $0.isEmpty ? nil : $0 }
    }

    private static func associatedZone(of entry: RegistriesEntityEntry) -> String {
        entry.options(of: Domain.deviceTracker.rawValue)["associated_zone"]
            .flatMap { $0.isNull ? nil : $0.stringValue } ?? homeZone
    }

    private static func precision(of entry: RegistriesEntityEntry) -> Int? {
        entry.options(of: Domain.sensor.rawValue)["display_precision"].flatMap { $0.isNull ? nil : $0.intValue }
    }

    private static func value(
        _ field: RegistriesEntityField,
        in data: [String: HADashboardValue]
    ) -> HADashboardValue? {
        data[field.rawValue]
    }

    /// The text of a field trimmed, `nil` when nothing is left.
    private static func text(_ field: RegistriesEntityField, in data: [String: HADashboardValue]) -> String? {
        let text = RegistriesFormValues.text(value(field, in: data))
        return text.isEmpty ? nil : text
    }

    // MARK: - Name and area

    /// Whether the form has the entity stand for its device.
    private static func isMainEntity(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> Bool {
        input.hasDevice && value(.mainEntity, in: data)?.boolValue == true
    }

    /// The name to save (`_computeName`): `nil` leaves it to the entity's integration, and an
    /// empty one says that the entity has none where its integration would give it one.
    public static func name(_ input: RegistriesEntityEditorInput, data: [String: HADashboardValue]) -> String? {
        let originalName = input.entry.originalName ?? ""
        if isMainEntity(input, data: data) {
            if input.entry.entryName == nil {
                return input.entry.name
            }
            return originalName.isEmpty ? nil : ""
        }
        guard let name = text(.name, in: data), name != originalName else {
            return nil
        }
        return name
    }

    /// Whether the entity has a name of its own, as opposed to its device's (`_hasOwnName`).
    public static func hasOwnName(_ input: RegistriesEntityEditorInput, data: [String: HADashboardValue]) -> Bool {
        if isMainEntity(input, data: data) {
            return false
        }
        return !(name(input, data: data) ?? input.entry.originalName ?? "").isEmpty
    }

    /// Whether the entity is where its device is and cannot be anywhere else: an entity with no
    /// name of its own always is (`_useDeviceArea`).
    public static func usesDeviceArea(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> Bool {
        guard input.hasDevice, !hasOwnName(input, data: data) else {
            return false
        }
        return !(isMainEntityWithOwnArea(input) && isMainEntity(input, data: data))
    }

    /// The area the form has picked for the entity itself, `nil` with the device-area switch on.
    private static func pickedAreaId(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> String? {
        if input.entry.deviceId != nil, value(.useDeviceArea, in: data)?.boolValue == true {
            return nil
        }
        return text(.areaId, in: data)
    }

    /// The area to save (`_computeAreaId`).
    public static func areaId(_ input: RegistriesEntityEditorInput, data: [String: HADashboardValue]) -> String? {
        usesDeviceArea(input, data: data) ? nil : pickedAreaId(input, data: data)
    }

    /// The area the entity would lose by saving, which the frontend asks about first
    /// (`use_device_area_confirm_*`): an entity made a main entity while it has an area of its
    /// own. `nil` when saving loses none.
    public static func areaLostBySaving(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> String? {
        usesDeviceArea(input, data: data) ? pickedAreaId(input, data: data) : nil
    }

    /// Whether a lock's default code does not fit the format its state asks for
    /// (`_isInvalidDefaultCode`). The frontend says so under the field, and saves all the same.
    public static func isDefaultCodeInvalid(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> Bool {
        guard entityDomain(input) == .lock,
              let format = input.attributes["code_format"]?.stringValue, !format.isEmpty,
              let code = value(.defaultCode, in: data)?.stringValue, !code.isEmpty,
              let expression = try? NSRegularExpression(pattern: format) else {
            return false
        }
        return expression.firstMatch(in: code, range: NSRange(code.startIndex..., in: code)) == nil
    }

    // MARK: - What is sent

    /// What the form sends to `config/entity_registry/update` (`updateEntry`): the name, icon,
    /// area, labels and entity id every time, and what else changed.
    public static func changes(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> [String: HADashboardValue] {
        let entry = input.entry
        let initial = self.data(of: input)
        func changed(_ field: RegistriesEntityField) -> Bool {
            value(field, in: data) != value(field, in: initial)
        }
        var changes: [String: HADashboardValue] = [
            "name": name(input, data: data).map(HADashboardValue.string) ?? .null,
            "icon": RegistriesFormValues.textOrNull(value(.icon, in: data)),
            "area_id": areaId(input, data: data).map(HADashboardValue.string) ?? .null,
            "labels": RegistriesFormValues.list(value(.labels, in: data)),
            "new_entity_id": .string("\(entry.domain).\(RegistriesFormValues.text(value(.entityId, in: data)))"),
        ]
        let deviceClass = savedDeviceClass(input, data: data, initial: initial)
        if deviceClass != entry.deviceClass {
            changes["device_class"] = deviceClass.map(HADashboardValue.string) ?? .null
        }
        if changed(.enabled) {
            changes["disabled_by"] = value(.enabled, in: data)?.boolValue == true ? .null : .string(byUser)
        }
        if changed(.visible) {
            changes["hidden_by"] = value(.visible, in: data)?.boolValue == true ? .null : .string(byUser)
        }
        if let saved = savedOptions(input, data: data, initial: initial) {
            changes["options_domain"] = .string(saved.domain)
            changes["options"] = .object(saved.options)
        }
        return changes
    }

    /// The device class to save: the type picked for a cover or a binary sensor, a switch's
    /// "outlet" (`_switchAsDomainChanged`), else the entry's own.
    private static func savedDeviceClass(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue],
        initial: [String: HADashboardValue]
    ) -> String? {
        if let picked = value(.deviceClass, in: data)?.stringValue, showsDeviceClass(input) {
            return picked == defaultOption || picked.isEmpty ? nil : picked
        }
        if let picked = value(.switchAs, in: data)?.stringValue,
           picked != value(.switchAs, in: initial)?.stringValue {
            return picked == input.entry.originalDeviceClass ? nil : picked
        }
        return input.entry.deviceClass
    }

    /// The options of the entity's domain to save, whole, when one of them changed.
    private static func savedOptions(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue],
        initial: [String: HADashboardValue]
    ) -> (domain: String, options: [String: HADashboardValue])? {
        let entry = input.entry
        guard let domain = entityDomain(input) else {
            return nil
        }
        var options = entry.options(of: domain.rawValue)
        var hasChanges = false
        switch domain {
        case .number, .sensor:
            if let unit = value(.unitOfMeasurement, in: data)?.stringValue, unit != input.stateUnit {
                options["unit_of_measurement"] = .string(unit)
                hasChanges = true
            }
            if domain == .sensor, let picked = value(.precision, in: data)?.stringValue,
               picked != value(.precision, in: initial)?.stringValue {
                options["display_precision"] = Int(picked).map { .number(Double($0)) } ?? .null
                hasChanges = true
            }
        case .lock, .alarmControlPanel:
            let code = value(.defaultCode, in: data)?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
            if code != defaultCode(of: entry) {
                options["default_code"] = code.map(HADashboardValue.string) ?? .null
                hasChanges = true
            }
        case .calendar:
            let color = text(.calendarColor, in: data)
            if color != calendarColor(of: entry) {
                options["color"] = color.map(HADashboardValue.string) ?? .null
                hasChanges = true
            }
        case .deviceTracker:
            // A zone is sent on its own, not among the options the entry had.
            let picked = text(.associatedZone, in: data) ?? homeZone
            if value(.associatedZone, in: initial) != nil, picked != associatedZone(of: entry) {
                options = ["associated_zone": .string(picked)]
                hasChanges = true
            }
        default:
            break
        }
        return hasChanges ? (domain.rawValue, options) : nil
    }

    /// The request that saves the form.
    public static func request(
        _ input: RegistriesEntityEditorInput,
        data: [String: HADashboardValue]
    ) -> RegistriesServerRequest {
        .updateEntity(entityId: input.entry.entityId, changes: changes(input, data: data))
    }

    /// The request of the warning's Enable button (`_enableEntry`).
    public static func enableRequest(_ input: RegistriesEntityEditorInput) -> RegistriesServerRequest {
        .updateEntity(entityId: input.entry.entityId, changes: ["disabled_by": .null])
    }

    /// The object id the server would give the entity today, from what
    /// `config/entity_registry/get_automatic_entity_ids` answers (`_restoreEntityId`): `nil` when
    /// it has none for the entity.
    public static func automaticObjectId(_ input: RegistriesEntityEditorInput, answer: HADashboardValue) -> String? {
        guard let entityId = answer[input.entry.entityId].flatMap({ $0.isNull ? nil : $0.stringValue }) else {
            return nil
        }
        let objectId = RegistriesEntityEntry(entityId: entityId).objectId
        return objectId.isEmpty ? nil : objectId
    }

    // MARK: - Deleting

    /// Whether the entity can be deleted: one its integration no longer provides (its state is
    /// only `restored`), or a helper, which is deleted with its entry.
    public static func canDelete(_ input: RegistriesEntityEditorInput) -> Bool {
        input.helperEntry != nil || input.attributes["restored"]?.boolValue == true
    }

    /// The request that deletes the entity (`_confirmDeleteEntry`): a helper's entry, else the
    /// entity's own entry in the registry.
    public static func deleteRequest(_ input: RegistriesEntityEditorInput) -> RegistriesServerRequest {
        if let helperEntry = input.helperEntry {
            return .deleteConfigEntry(entryId: helperEntry.entryId)
        }
        return .removeEntity(entityId: input.entry.entityId)
    }

    /// What the delete question says (`getDeleteConfirmationText`): that it cannot be undone,
    /// and what the entity is part of, from the server's `search/related`.
    ///
    /// - Parameters:
    ///   - name: The entity's own name, else its device's.
    ///   - related: What `search/related` answers for the entity, `nil` when it could not be read.
    public static func deleteText(
        name: String,
        related: HADashboardValue?,
        strings: RegistriesEntityStrings,
        locale: Locale = .current
    ) -> String {
        let main = strings.confirmDelete(name)
        let items = RegistriesEntityRelatedDomain.listed.compactMap { domain -> String? in
            let count = related?[domain.rawValue]?.arrayValue?.count ?? 0
            return count == 0 ? nil : strings.confirmDeleteCount(domain, count)
        }
        guard !items.isEmpty else {
            return main
        }
        let formatter = ListFormatter()
        formatter.locale = locale
        let list = formatter.string(from: items) ?? items.joined(separator: ", ")
        return "\(main)\n\n\(strings.confirmDeleteRelated(list))"
    }

    // MARK: - Labels alone

    /// The one field of the labels page.
    public static let labelsFields: [HADashboardFormField] = [
        HADashboardFormField(name: RegistriesEntityField.labels.rawValue, kind: .selector(.label(isMultiple: true))),
    ]

    public static func labelsData(of entry: RegistriesEntityEntry) -> [String: HADashboardValue] {
        [RegistriesEntityField.labels.rawValue: .array(entry.labels.map(HADashboardValue.string))]
    }

    /// The request that saves only an entity's labels.
    public static func labelsRequest(entityId: String, data: [String: HADashboardValue]) -> RegistriesServerRequest {
        .updateEntity(
            entityId: entityId,
            changes: ["labels": RegistriesFormValues.list(data[RegistriesEntityField.labels.rawValue])]
        )
    }
}
