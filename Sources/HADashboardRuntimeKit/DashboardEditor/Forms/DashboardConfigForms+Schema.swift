import HADashboardKit

/// The pieces the schemas are made of.
extension DashboardConfigForms {
    static func field(
        _ name: String,
        _ selector: HADashboardValue,
        required: Bool = false,
        default defaultValue: HADashboardValue? = nil,
        visible: HADashboardValue? = nil,
        disabled: Bool = false,
        context: [String: String] = [:],
        label: String? = nil,
        helper: String? = nil
    ) -> HADashboardValue {
        var field: [String: HADashboardValue] = ["name": .string(name), "selector": selector]
        if required {
            field["required"] = true
        }
        if disabled {
            field["disabled"] = true
        }
        if !context.isEmpty {
            field["context"] = .object(context.mapValues(HADashboardValue.string))
        }
        field["default"] = defaultValue
        field["visible"] = visible
        field["label_key"] = label.map(HADashboardValue.string)
        field["helper_key"] = helper.map(HADashboardValue.string)
        return .object(field)
    }

    /// Fields beside each other, which keep their values in the form's own data.
    static func grid(_ schema: HADashboardValue..., visible: HADashboardValue? = nil) -> HADashboardValue {
        var grid: [String: HADashboardValue] = ["type": "grid", "name": "", "schema": .array(schema)]
        grid["visible"] = visible
        return .object(grid)
    }

    /// Fields beside each other, which keep their values under a name of their own.
    static func group(_ name: String, _ schema: HADashboardValue...) -> HADashboardValue {
        ["type": "grid", "name": .string(name), "schema": .array(schema)]
    }

    /// Fields that fold away under a title.
    static func section(
        _ name: String,
        icon: String,
        expanded: Bool = false,
        visible: HADashboardValue? = nil,
        label: String? = nil,
        _ schema: Schema
    ) -> HADashboardValue {
        var section: [String: HADashboardValue] = [
            "type": "expandable", "name": .string(name), "icon": .string(icon), "flatten": true,
            "schema": .array(schema),
        ]
        if expanded {
            section["expanded"] = true
        }
        section["visible"] = visible
        section["label_key"] = label.map(HADashboardValue.string)
        return .object(section)
    }

    // MARK: Selectors

    static func entity(
        _ name: String = "entity",
        domains: [String] = [],
        required: Bool = true,
        multiple: Bool = false,
        label: String? = nil
    ) -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        if !domains.isEmpty {
            options["filter"] = [["domain": .array(domains.map(HADashboardValue.string))]]
        }
        if multiple {
            options["multiple"] = true
            options["reorder"] = true
        }
        return field(name, ["entity": .object(options)], required: required, label: label)
    }

    static func entityName(_ name: String = "name", label: String? = nil) -> HADashboardValue {
        field(name, ["entity_name": [:]], context: ["entity": "entity"], label: label)
    }

    /// - Parameter entity: The field whose entity the icon falls back to.
    static func icon(_ name: String = "icon", entity: String? = "entity", placeholder: String? = nil)
        -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        options["placeholder"] = placeholder.map(HADashboardValue.string)
        return field(name, ["icon": .object(options)], context: entity.map { ["icon_entity": $0] } ?? [:])
    }

    static func color(
        _ name: String = "color",
        default defaultColor: String? = nil,
        state: Bool = false,
        none: Bool = false,
        visible: HADashboardValue? = nil,
        label: String? = nil,
        helper: String? = nil
    ) -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        options["default_color"] = defaultColor.map(HADashboardValue.string)
        if state {
            options["include_state"] = true
        }
        if none {
            options["include_none"] = true
        }
        return field(name, ["ui_color": .object(options)], visible: visible, label: label, helper: helper)
    }

    static func text(
        _ name: String,
        multiline: Bool = false,
        prefix: String? = nil,
        suffix: String? = nil,
        placeholder: String? = nil,
        required: Bool = false,
        visible: HADashboardValue? = nil,
        label: String? = nil
    ) -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        if multiline {
            options["multiline"] = true
        }
        options["prefix"] = prefix.map(HADashboardValue.string)
        options["suffix"] = suffix.map(HADashboardValue.string)
        options["placeholder"] = placeholder.map(HADashboardValue.string)
        return field(name, ["text": .object(options)], required: required, visible: visible, label: label)
    }

    static func flag(
        _ name: String,
        default defaultValue: Bool? = nil,
        visible: HADashboardValue? = nil,
        disabled: Bool = false,
        label: String? = nil,
        helper: String? = nil
    ) -> HADashboardValue {
        field(
            name,
            ["boolean": [:]],
            default: defaultValue.map(HADashboardValue.bool),
            visible: visible,
            disabled: disabled,
            label: label,
            helper: helper
        )
    }

    /// A number written in a box. No step takes any number.
    static func number(
        _ name: String,
        min: Double? = nil,
        max: Double? = nil,
        step: Double? = 1,
        slider: Bool = false,
        unit: String? = nil,
        default defaultValue: Double? = nil,
        visible: HADashboardValue? = nil,
        label: String? = nil
    ) -> HADashboardValue {
        var options: [String: HADashboardValue] = ["mode": slider ? "slider" : "box"]
        options["min"] = min.map(HADashboardValue.number)
        options["max"] = max.map(HADashboardValue.number)
        options["step"] = step.map(HADashboardValue.number) ?? "any"
        options["unit_of_measurement"] = unit.map(HADashboardValue.string)
        return field(
            name,
            ["number": .object(options)],
            default: defaultValue.map(HADashboardValue.number),
            visible: visible,
            label: label
        )
    }

    enum SelectMode: String {
        case box, dropdown, list
    }

    /// One of some fixed values, each with its words under `selector.<key>.options`.
    ///
    /// - Parameters:
    ///   - key: Where the words of the options are; the field's own name when none is given.
    ///   - disabled: The options shown but not to be picked.
    static func select(
        _ name: String,
        _ mode: SelectMode,
        _ options: [String],
        key: String? = nil,
        multiple: Bool = false,
        reorder: Bool = false,
        custom: Bool = false,
        required: Bool = false,
        default defaultValue: HADashboardValue? = nil,
        visible: HADashboardValue? = nil,
        disabledOptions: Set<String> = [],
        disabled: Bool = false,
        label: String? = nil,
        helper: String? = nil
    ) -> HADashboardValue {
        var select: [String: HADashboardValue] = [
            "mode": .string(mode.rawValue),
            "translation_key": .string(key ?? name),
            "options": .array(options.map {
                disabledOptions.contains($0)
                    ? ["value": .string($0), "label": .string($0), "disabled": true]
                    : .string($0)
            }),
        ]
        for (flag, key) in [(multiple, "multiple"), (reorder, "reorder"), (custom, "custom_value")] where flag {
            select[key] = true
        }
        return field(
            name,
            ["select": .object(select)],
            required: required,
            default: defaultValue,
            visible: visible,
            disabled: disabled,
            label: label,
            helper: helper
        )
    }

    static func theme() -> HADashboardValue {
        field("theme", ["theme": [:]])
    }

    static func hoursToShow(min: Double = 1) -> HADashboardValue {
        number("hours_to_show", min: min, default: 24)
    }

    static func features(context: [String: String] = ["entity_id": "entity"], types: [String]? = nil)
        -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        options["types"] = types.map { .array($0.map(HADashboardValue.string)) }
        return field("features", ["ui_card_features": .object(options)], context: context, label: "features.name")
    }

    /// A list of rows, each opening the editor of its kind.
    ///
    /// - Parameters:
    ///   - picker: What the picker that adds one asks for.
    static func rows(
        _ name: String,
        _ kind: DashboardConfigFormKind,
        picker: HADashboardValue? = nil,
        label: String
    ) -> HADashboardValue {
        var options: [String: HADashboardValue] = ["item": .string(kind.rawValue)]
        options["picker"] = picker
        return field(name, own(.rows, .object(options)), label: label)
    }

    static func own(_ type: DashboardEditorSelectorType, _ options: HADashboardValue = [:]) -> HADashboardValue {
        .object([type.rawValue: options])
    }

    /// Words between the fields.
    static func info(_ key: String) -> HADashboardValue {
        field(key, own(.info), label: key)
    }

    // MARK: Actions

    /// What touching a card does.
    static func action(
        _ name: String,
        default defaultAction: String?,
        actions: [String]? = nil,
        required: Bool = false,
        visible: HADashboardValue? = nil,
        context: [String: String] = ["entity_id": "entity", "area_id": "area"]
    ) -> HADashboardValue {
        var options: [String: HADashboardValue] = [:]
        options["default_action"] = defaultAction.map(HADashboardValue.string)
        options["actions"] = actions.map { .array($0.map(HADashboardValue.string)) }
        return field(name, ["ui_action": .object(options)], required: required, visible: visible, context: context)
    }

    /// The actions a card has only once they are asked for.
    static func optionalActions(_ schema: Schema) -> HADashboardValue {
        ["type": "optional_actions", "name": "", "flatten": true, "schema": .array(schema)]
    }

    /// The section every card with actions ends with.
    static func interactions(
        tap: String?,
        actions: [String]? = nil,
        hold: String = "none",
        holdIsOptional: Bool = true,
        before: Schema = []
    ) -> HADashboardValue {
        let hold = action("hold_action", default: hold, actions: actions)
        let double = action("double_tap_action", default: "none", actions: actions)
        return section(
            "interactions",
            icon: "mdi:gesture-tap",
            before + [action("tap_action", default: tap, actions: actions)]
                + (holdIsOptional ? [optionalActions([hold, double])] : [hold, optionalActions([double])])
        )
    }

    /// Actions of a card about no entity.
    static let plainActions = ["navigate", "url", "perform-action", "none"]

    // MARK: Conditions

    static func when(_ field: String, is value: HADashboardValue) -> HADashboardValue {
        ["field": .string(field), "value": value]
    }

    static func when(_ field: String, isNot value: HADashboardValue) -> HADashboardValue {
        ["field": .string(field), "operator": "not_eq", "value": value]
    }

    static func when(exists field: String) -> HADashboardValue {
        ["field": .string(field), "operator": "exists"]
    }

    static func any(_ conditions: HADashboardValue...) -> HADashboardValue {
        ["condition": "or", "conditions": .array(conditions)]
    }
}
