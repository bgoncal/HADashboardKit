import Foundation

/// The label editor (`dialog-label-detail`): its fields, what it starts with, and what it sends.
public enum RegistriesLabelEditor {
    /// Name, icon, colour and description, in the dialog's order.
    public static let fields: [HADashboardFormField] = fields(RegistriesStrings())

    /// The fields, the colours called by the host's words.
    public static func fields(_ strings: RegistriesStrings) -> [HADashboardFormField] {
        [
            HADashboardFormField(name: "name", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(name: "icon", kind: .selector(.icon(placeholder: nil))),
            HADashboardFormField(
                name: "color",
                kind: .selector(.select(HADashboardSelectSelector(
                    options: RegistriesThemeColor.palette.map {
                        HADashboardSelectOption(value: $0.rawValue, label: strings.colorName($0))
                    },
                    allowsCustomValue: true,
                    mode: .dropdown
                )))
            ),
            HADashboardFormField(
                name: "description",
                kind: .selector(.text(HADashboardTextSelector(isMultiline: true)))
            ),
        ]
    }

    public static func labels(_ strings: RegistriesStrings) -> [String: String] {
        [
            "name": strings.labelName,
            "icon": strings.labelIcon,
            "color": strings.labelColor,
            "description": strings.labelDescription,
        ]
    }

    /// What the form starts with: a label's own values, or nothing for a new one.
    public static func data(of label: ConfigLabel?) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        data["name"] = label.map { .string($0.name) }
        data["icon"] = label?.icon.map(HADashboardValue.string)
        data["color"] = label?.color.map(HADashboardValue.string)
        data["description"] = label?.description.map(HADashboardValue.string)
        return data
    }

    /// The label's values as the dialog sends them: the name trimmed, and `null` for an icon, a
    /// colour or a description left empty.
    public static func values(_ data: [String: HADashboardValue]) -> [String: HADashboardValue] {
        [
            "name": .string(RegistriesFormValues.text(data["name"])),
            "icon": RegistriesFormValues.textOrNull(data["icon"]),
            "color": RegistriesFormValues.textOrNull(data["color"]),
            "description": RegistriesFormValues.textOrNull(data["description"]),
        ]
    }

    /// Creates the label, or updates the one with an id.
    public static func request(_ data: [String: HADashboardValue], labelId: String?) -> RegistriesServerRequest {
        if let labelId {
            return .updateLabel(labelId: labelId, changes: values(data))
        }
        return .createLabel(values: values(data))
    }
}
