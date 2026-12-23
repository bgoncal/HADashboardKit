import HADashboardKit

/// The choices several forms share, each kept in the configuration by which keys it has rather than
/// by one of its own.
extension DashboardConfigForms {
    /// A list a feature shows whole until somebody picks and orders it: a switch the configuration
    /// knows nothing of, and the list once it is there.
    ///
    /// - Parameters:
    ///   - toggle: The switch: `customize_modes`.
    ///   - field: The key of the list.
    ///   - selector: What picks from it.
    ///   - defaults: What the list starts with.
    @MainActor
    static func customizable(
        _ source: DashboardConfigFormSource,
        words: String,
        toggle: String = "customize",
        field: String,
        selector: HADashboardValue,
        defaults: [String],
        shown: [String: HADashboardValue] = [:],
        before: Schema = [],
        after: Schema = [],
        context: [String: String] = [:]
    ) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: words,
            defaults: shown,
            show: [toggle: .bool(source.has(field))],
            tabs: [DashboardConfigFormTab(.config, before + [
                flag(toggle),
                Self.field(field, selector, visible: when(toggle, is: true), context: context),
            ] + after)],
            finish: { config, data, changed in
                config[toggle] = nil
                guard data[toggle] == true else {
                    if changed.contains(toggle) {
                        config[field] = nil
                    }
                    return
                }
                if config[field] == nil || config[field]?.isNull == true {
                    // An emptied list stays one: without it the feature shows everything again.
                    config[field] = changed.contains(toggle) ? .array(defaults.map(HADashboardValue.string)) : []
                }
            }
        )
    }

    /// How a gauge is coloured: one colour, from which value on each of three starts, or parts of
    /// its own.
    enum GaugeColorMode: String, CaseIterable {
        case color, severity, segments

        @MainActor
        init(_ source: DashboardConfigFormSource) {
            self = source.has("segments") ? .segments : source.has("severity") ? .severity : .color
        }
    }

    static let gaugeColorMode = select(
        "color_mode",
        .dropdown,
        GaugeColorMode.allCases.map(\.rawValue),
        required: true
    )

    /// - Parameter label: Whether a part may have a name of its own.
    static func gaugeColors(label: Bool) -> Schema {
        var fields: [String: HADashboardValue] = [
            "from": ["required": true, "selector": ["number": ["mode": "box", "step": "any"]]],
            "color": ["required": true, "selector": ["ui_color": [:]]],
        ]
        var order: [HADashboardValue] = ["from", "color"]
        if label {
            fields["label"] = ["selector": ["text": [:]]]
            order.append("label")
        }
        return [
            field("segments", ["object": [
                "multiple": true, "translation_key": "segments",
                "fields": .object(fields), "field_order": .array(order),
            ]], visible: when("color_mode", is: "segments")),
            group("severity", number("green", step: nil), number("yellow", step: nil), number("red", step: nil))
                .setting("visible", to: when("color_mode", is: "severity")),
        ]
    }

    /// Leaves in the configuration only what the picked way of colouring needs.
    static func finishGaugeColors(
        _ config: inout [String: HADashboardValue],
        data: [String: HADashboardValue],
        changed: Set<String>,
        severity: HADashboardValue
    ) {
        config["color_mode"] = nil
        if changed.contains("color_mode") {
            let mode = data["color_mode"]?.stringValue.flatMap(GaugeColorMode.init(rawValue:)) ?? .color
            if mode != .segments {
                config["segments"] = nil
            } else if config["segments"]?.arrayValue == nil {
                config["segments"] = []
            }
            if mode != .severity {
                config["severity"] = nil
            } else if config["severity"]?.objectValue == nil {
                config["severity"] = severity
            }
        }
        if changed.contains("segments"), let segments = config["segments"]?.arrayValue {
            config["segments"] = .array(segments.sorted {
                ($0["from"]?.doubleValue ?? 0) < ($1["from"]?.doubleValue ?? 0)
            })
        }
    }

    /// Cards write `vertical: true`; their editors ask how the contents are laid out.
    static func contentLayout(_ mode: SelectMode = .box, visible: HADashboardValue? = nil) -> HADashboardValue {
        select("content_layout", mode, ["horizontal", "vertical"], required: true, visible: visible)
    }

    static func finishContentLayout(
        _ config: inout [String: HADashboardValue],
        data: [String: HADashboardValue],
        changed: Set<String>
    ) {
        config["content_layout"] = nil
        guard changed.contains("content_layout") else {
            return
        }
        config["vertical"] = data["content_layout"] == "vertical" ? true : nil
    }

    /// A choice between a frame and none, kept as a flag that is only written when it is on.
    static func finishFrameless(
        _ config: inout [String: HADashboardValue],
        data: [String: HADashboardValue],
        changed: Set<String>,
        flag: String,
        style: String
    ) {
        config["style"] = nil
        if changed.contains("style") {
            config[flag] = data["style"]?.stringValue == style ? true : nil
        }
    }
}

extension HADashboardValue {
    /// A mapping with one key set; anything else as it is.
    func setting(_ key: String, to value: HADashboardValue?) -> HADashboardValue {
        guard var object = objectValue else {
            return self
        }
        object[key] = value
        return .object(object)
    }
}
