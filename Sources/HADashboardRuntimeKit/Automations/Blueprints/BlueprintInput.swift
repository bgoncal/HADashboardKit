import Foundation

/// One input of a blueprint (`BlueprintInput`): what is asked for when an automation or a script
/// is made from it.
public struct BlueprintInput: Identifiable, Equatable, Sendable {
    /// The key the input's value is kept under in `use_blueprint.input`.
    public let key: String
    public let name: String?
    public let description: String?
    /// The selector that draws it; an input without one is a line of text.
    public let selector: HADashboardSelector?
    /// What the input is when nothing is given. `nil` both for an input with no default and for
    /// one whose default is `null`: see ``hasDefault``.
    public let defaultValue: HADashboardValue?
    /// Whether the blueprint gives the input a default, `null` being one. An input without a
    /// default has to be filled in.
    public let hasDefault: Bool
    /// `visible`: when the input shows, as written; see ``HADashboardFormVisibility``.
    public let visible: HADashboardValue?

    public var id: String {
        key
    }

    public init(
        key: String,
        name: String? = nil,
        description: String? = nil,
        selector: HADashboardSelector? = nil,
        defaultValue: HADashboardValue? = nil,
        hasDefault: Bool = false,
        visible: HADashboardValue? = nil
    ) {
        self.key = key
        self.name = name
        self.description = description
        self.selector = selector
        self.defaultValue = defaultValue
        self.hasDefault = hasDefault
        self.visible = visible
    }

    /// Reads an input as the server writes it: a mapping, or `null` for one that only has a key.
    public init(key: String, value: HADashboardValue) {
        let object = value.objectValue ?? [:]
        let written = object["default"]
        self.init(
            key: key,
            name: value["name"]?.stringValue,
            description: value["description"]?.stringValue,
            selector: value["selector"].flatMap(HADashboardSelector.init),
            defaultValue: written.flatMap { $0.isNull ? nil : $0 },
            hasDefault: written != nil,
            visible: object["visible"]
        )
    }

    /// What the input is called: its name, or its key when it has none.
    public var title: String {
        name.flatMap { $0.isEmpty ? nil : $0 } ?? key
    }

    /// The field that asks for the input in a form: drawn by its selector, a line of text without
    /// one, required when it has no default (`blueprint-generic-editor.ts`).
    func formField(sectionVisible: HADashboardValue? = nil) -> HADashboardFormField {
        HADashboardFormField(
            name: key,
            kind: .selector(selector ?? .text(HADashboardTextSelector())),
            isRequired: !hasDefault,
            defaultValue: defaultValue,
            visible: Self.combine(sectionVisible, visible)
        )
    }

    /// Both conditions, when there are two: the frontend's `combineVisible`. A list of conditions
    /// must all hold.
    static func combine(_ first: HADashboardValue?, _ second: HADashboardValue?) -> HADashboardValue? {
        guard let first else {
            return second
        }
        guard let second else {
            return first
        }
        // A plain `false` hides whatever the other says; a plain `true` leaves it to the other.
        if let flag = first.boolValue {
            return flag ? second : false
        }
        if let flag = second.boolValue {
            return flag ? first : false
        }
        return .array((first.arrayValue ?? [first]) + (second.arrayValue ?? [second]))
    }
}
