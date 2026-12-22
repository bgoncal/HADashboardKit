import Foundation

/// The nine helper forms the frontend draws itself (`src/panels/config/helpers/forms/ha-*-form.ts`),
/// by the helper's domain: their fields in the forms' order, what they are called, what they start
/// with (`RegistriesHelperForm+Data`) and what they send (`RegistriesHelperForm+Values`).
///
/// A form's data holds one value a field, by the field's name. Most are the helper's own keys; the
/// toggle's `initial` and the date and time's `mode` are the radios the forms draw for them, a
/// dropdown's `options` and a schedule's seven days are edited by views of their own, and `area`
/// is the area picker `dialog-helper-detail` puts under a new helper's form.
public enum RegistriesHelperForm {
    /// The name of the field the dialog adds to a new helper: the area its entity goes in.
    public static let areaField = "area"
    /// The name of the section some forms fold their less used fields in.
    public static let moreOptionsField = "more_options"

    /// The fields of a domain's form, in the form's order. A new helper's end with the area picker,
    /// but a dropdown's, whose options come before it.
    public static func fields(
        for domain: HelperDomain,
        strings: RegistriesHelperStrings = RegistriesHelperStrings(),
        isNew: Bool = true
    ) -> [HADashboardFormField] {
        var fields = [
            HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
        ]
        fields += ownFields(for: domain, strings: strings)
        if isNew, domain != .inputSelect {
            fields.append(area)
        }
        return fields
    }

    /// The area picker of a new helper.
    public static let area = HADashboardFormField(
        name: areaField,
        kind: .selector(.area(HADashboardPlaceSelector()))
    )

    // One switch from a domain to its form.
    // swiftlint:disable:next function_body_length
    private static func ownFields(
        for domain: HelperDomain,
        strings: RegistriesHelperStrings
    ) -> [HADashboardFormField] {
        switch domain {
        case .inputBoolean:
            [
                moreOptions(strings, [
                    radio("initial", [
                        (RegistriesHelperInitialState.restore.rawValue, strings.booleanRestore),
                        (RegistriesHelperInitialState.on.rawValue, strings.booleanTurnOn),
                        (RegistriesHelperInitialState.off.rawValue, strings.booleanTurnOff),
                    ]),
                ]),
            ]
        case .inputButton, .inputSelect, .schedule:
            []
        case .inputDatetime:
            [
                radio("mode", [
                    (RegistriesHelperDateTimeMode.date.rawValue, strings.datetimeDate),
                    (RegistriesHelperDateTimeMode.time.rawValue, strings.datetimeTime),
                    (RegistriesHelperDateTimeMode.datetime.rawValue, strings.datetimeBoth),
                ]),
            ]
        case .inputNumber:
            [
                number("min"),
                number("max"),
                radio("mode", [
                    (RegistriesHelperNumberMode.slider.rawValue, strings.numberSlider),
                    (RegistriesHelperNumberMode.box.rawValue, strings.numberBox),
                ]),
                number("step"),
                HADashboardFormField(
                    name: "device_class",
                    kind: .selector(.deviceClass(domain: "number", isMultiple: false))
                ),
                HADashboardFormField(
                    name: "unit_of_measurement",
                    kind: .selector(.text(HADashboardTextSelector(autocomplete: "off")))
                ),
            ]
        case .inputText:
            [
                moreOptions(strings, [
                    number("min", minimum: 0, maximum: 255, step: 1),
                    number("max", minimum: 0, maximum: 255, step: 1),
                    radio("mode", [
                        (RegistriesHelperTextMode.text.rawValue, strings.textText),
                        (RegistriesHelperTextMode.password.rawValue, strings.textPassword),
                    ]),
                    HADashboardFormField(
                        name: "pattern",
                        kind: .selector(.text(HADashboardTextSelector(autocomplete: "off")))
                    ),
                ]),
            ]
        case .counter:
            [
                number("minimum", step: 1),
                number("maximum", step: 1),
                number("initial", step: 1),
                moreOptions(strings, [
                    number("step", step: 1),
                    HADashboardFormField(name: "restore", kind: .selector(.boolean)),
                ]),
            ]
        case .timer:
            [
                HADashboardFormField(name: "duration", kind: .selector(.duration(HADashboardDurationSelector()))),
                HADashboardFormField(name: "restore", kind: .boolean),
            ]
        }
    }

    /// A number typed in a box: any number unless a step is given.
    private static func number(
        _ name: String,
        minimum: Double? = nil,
        maximum: Double? = nil,
        step: Double? = nil
    ) -> HADashboardFormField {
        HADashboardFormField(
            name: name,
            kind: .selector(.number(HADashboardNumberSelector(
                minimum: minimum,
                maximum: maximum,
                step: step,
                mode: .box
            )))
        )
    }

    /// A radio group, as the forms' `ha-radio-group`.
    private static func radio(_ name: String, _ options: [(value: String, label: String)]) -> HADashboardFormField {
        HADashboardFormField(
            name: name,
            kind: .selector(.select(HADashboardSelectSelector(
                options: options.map { HADashboardSelectOption(value: $0.value, label: $0.label) },
                mode: .list
            )))
        )
    }

    /// The forms' "More options" panel: its fields keep their values in the form's own data.
    private static func moreOptions(
        _ strings: RegistriesHelperStrings,
        _ fields: [HADashboardFormField]
    ) -> HADashboardFormField {
        HADashboardFormField(
            name: moreOptionsField,
            kind: .expandable(fields: fields, title: strings.moreOptions, icon: nil, isExpanded: false, flatten: true)
        )
    }

    /// What each field of a domain's form is called, by its name.
    public static func labels(
        for domain: HelperDomain,
        strings: RegistriesHelperStrings = RegistriesHelperStrings()
    ) -> [String: String] {
        var labels = ["name": strings.name, "icon": strings.icon, areaField: strings.area]
        let own: [String: String] = switch domain {
        case .inputBoolean:
            ["initial": strings.booleanInitial]
        case .inputButton, .inputSelect, .schedule:
            [:]
        case .inputDatetime:
            ["mode": strings.datetimeMode]
        case .inputNumber:
            [
                "min": strings.numberMin,
                "max": strings.numberMax,
                "mode": strings.numberMode,
                "step": strings.numberStep,
                "device_class": strings.numberDeviceClass,
                "unit_of_measurement": strings.numberUnit,
            ]
        case .inputText:
            ["min": strings.textMin, "max": strings.textMax, "mode": strings.textMode, "pattern": strings.textPattern]
        case .counter:
            [
                "minimum": strings.counterMinimum,
                "maximum": strings.counterMaximum,
                "initial": strings.counterInitial,
                "step": strings.counterStep,
                "restore": strings.counterRestore,
            ]
        case .timer:
            ["duration": strings.timerDuration, "restore": strings.timerRestore]
        }
        labels.merge(own) { _, own in own }
        return labels
    }

    /// What a field of a domain's form is for, by its name: the toggle's note and the text's hint.
    public static func helpers(
        for domain: HelperDomain,
        strings: RegistriesHelperStrings = RegistriesHelperStrings()
    ) -> [String: String] {
        switch domain {
        case .inputBoolean: ["initial": strings.booleanInitialHelper]
        case .inputText: ["pattern": strings.textPatternHelper]
        default: [:]
        }
    }
}
