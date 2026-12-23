import Foundation

/// One field of a form, as the server writes a data entry flow's `data_schema` and the frontend's
/// `ha-form` draws it (`HaFormSchema`): what it is, its name, whether it is required, what it starts
/// with and when it shows.
public struct HADashboardFormField: Equatable, Sendable {
    public let name: String
    public let kind: HADashboardFormFieldKind
    public let isRequired: Bool
    public let isDisabled: Bool
    /// `default`: what is sent when nothing is given.
    public let defaultValue: HADashboardValue?
    /// `description.suggested_value`: what the field starts with.
    public let suggestedValue: HADashboardValue?
    /// `description.suffix`: written after the value.
    public let suffix: String?
    /// `visible`: when the field shows, as written; see ``HADashboardFormVisibility``.
    public let visible: HADashboardValue?
    /// `context`: which other fields' values a selector reads, by the key it reads them under.
    public let context: [String: String]
    /// The field as it was written.
    public let raw: HADashboardValue

    public init(
        name: String,
        kind: HADashboardFormFieldKind,
        isRequired: Bool = false,
        isDisabled: Bool = false,
        defaultValue: HADashboardValue? = nil,
        suggestedValue: HADashboardValue? = nil,
        suffix: String? = nil,
        visible: HADashboardValue? = nil,
        context: [String: String] = [:],
        raw: HADashboardValue = .null
    ) {
        self.name = name
        self.kind = kind
        self.isRequired = isRequired
        self.isDisabled = isDisabled
        self.defaultValue = defaultValue
        self.suggestedValue = suggestedValue
        self.suffix = suffix
        self.visible = visible
        self.context = context
        self.raw = raw
    }

    /// Reads a field as the server writes it. `nil` when it is not a mapping.
    public init?(_ value: HADashboardValue) {
        guard value.objectValue != nil else {
            return nil
        }
        let name = value["name"]?.stringValue ?? ""
        let kind: HADashboardFormFieldKind
        if let selector = value["selector"].flatMap(HADashboardSelector.init) {
            kind = .selector(selector)
        } else {
            let type = value["type"]?.stringValue ?? ""
            let fields = Self.fields(value["schema"])
            let flatten = value.flag("flatten")
            switch HADashboardFormFieldType(rawValue: type) ?? .unknown {
            case .string:
                kind = .string(format: value["format"]?.stringValue, autocomplete: value["autocomplete"]?.stringValue)
            case .integer:
                kind = .integer(minimum: value["valueMin"]?.doubleValue, maximum: value["valueMax"]?.doubleValue)
            case .float: kind = .float
            case .boolean: kind = .boolean
            case .select: kind = .select(options: HADashboardSelectOption.options(value["options"]))
            case .multiSelect: kind = .multiSelect(options: HADashboardSelectOption.options(value["options"]))
            case .positiveTimePeriodDict: kind = .positiveTimePeriodDict
            case .constant: kind = .constant(value: value["value"]?.stringValue)
            case .divider: kind = .divider
            case .grid: kind = .grid(fields: fields, flatten: flatten)
            case .expandable:
                kind = .expandable(
                    fields: fields,
                    title: value["title"]?.stringValue,
                    icon: value["icon"]?.stringValue,
                    isExpanded: value.flag("expanded"),
                    flatten: flatten
                )
            case .optionalActions: kind = .optionalActions(fields: fields, flatten: flatten)
            case .unknown: kind = .unknown(type: type)
            }
        }
        self.init(
            name: name,
            kind: kind,
            isRequired: value.flag("required"),
            isDisabled: value.flag("disabled"),
            defaultValue: value["default"],
            suggestedValue: value["description"]?["suggested_value"],
            suffix: value["description"]?["suffix"]?.stringValue,
            visible: value["visible"],
            context: value["context"]?.objectValue?.compactMapValues(\.stringValue) ?? [:],
            raw: value
        )
    }

    /// The fields of a schema as written, in order, leaving out what is not a field.
    public static func fields(_ value: HADashboardValue?) -> [HADashboardFormField] {
        value?.arrayValue?.compactMap(HADashboardFormField.init) ?? []
    }

    /// The fields a section holds, for one that holds any.
    public var children: [HADashboardFormField] {
        switch kind {
        case let .grid(fields, _), let .expandable(fields, _, _, _, _), let .optionalActions(fields, _):
            fields
        default:
            []
        }
    }

    /// Whether the section's fields keep their values in the form's own data rather than under the
    /// section's name. A grid does unless it is named; a section or a named grid only when flattened.
    public var isFlattened: Bool {
        switch kind {
        case let .grid(_, flatten): flatten || name.isEmpty
        case let .expandable(_, _, _, _, flatten), let .optionalActions(_, flatten): flatten
        default: false
        }
    }

    /// What a form starts with: the frontend's `computeInitialHaFormData`. A suggested value, else
    /// the default, else for a required field the empty value of its kind.
    public static func initialData(for fields: [HADashboardFormField]) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        for field in fields {
            if let suggested = field.suggestedValue {
                data[field.name] = field.initial(suggested)
            } else if let defaultValue = field.defaultValue {
                data[field.name] = field.initial(defaultValue)
            } else if case let .expandable(children, _, _, _, _) = field.kind {
                let childData = initialData(for: children)
                if field.isRequired || !childData.isEmpty {
                    data[field.name] = .object(childData)
                }
            } else if field.isRequired, let empty = field.emptyValue {
                data[field.name] = empty
            }
        }
        return data
    }

    /// The value a choose selector starts with is kept under its first choice.
    private func initial(_ value: HADashboardValue) -> HADashboardValue {
        guard case let .selector(.choose(choices, _)) = kind, let first = choices.keys.min() else {
            return value
        }
        return ["active_choice": .string(first), first: value]
    }

    /// What a required field starts with when nothing else is said.
    private var emptyValue: HADashboardValue? {
        switch kind {
        case .boolean: false
        case .string: ""
        case let .integer(minimum, _): .number(minimum ?? 0)
        case let .constant(value): value.map(HADashboardValue.string)
        case .float: 0
        case let .select(options): options.first.map { .string($0.value) }
        case .positiveTimePeriodDict: ["hours": 0, "minutes": 0, "seconds": 0]
        case let .selector(selector): selector.initialValue
        default: nil
        }
    }

    /// The names of the required fields with no value in the data, sections' among them: what the
    /// server would refuse. An empty text or list is no value.
    public static func missingRequired(
        _ fields: [HADashboardFormField],
        in data: [String: HADashboardValue]
    ) -> [String] {
        fields.flatMap { field -> [String] in
            guard HADashboardFormVisibility.isVisible(field.visible, data: data) else {
                return []
            }
            if !field.children.isEmpty {
                let sectionData = field.isFlattened ? data : data[field.name]?.objectValue ?? [:]
                return missingRequired(field.children, in: sectionData)
            }
            guard field.isRequired else {
                return []
            }
            if case .constant = field.kind {
                return []
            }
            switch data[field.name] {
            case nil, .null, .string(""), .array([]):
                return [field.name]
            default:
                return []
            }
        }
    }
}
