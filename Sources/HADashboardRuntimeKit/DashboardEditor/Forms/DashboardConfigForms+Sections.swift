import HADashboardKit

/// A section of a view (`hui-section-settings-editor`).
@MainActor
extension DashboardConfigForms {
    static func section(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let maxColumns = source.surroundings[DashboardViewSettings.maxColumnsKey]?.intValue
        let columns = max(maxColumns ?? HADashboardView.defaultMaxColumns, 1)
        let span = min(max(source["column_span"]?.intValue ?? 1, 1), columns)
        let background = HADashboardSectionBackground(value: source["background"])
        let isAutomatic = DashboardSectionGenerator.isAutomatic(.object(source.config))
        let width = Self.width(columns: columns, words: source.words)
        return DashboardConfigForm(
            source,
            words: "edit_section.settings",
            show: [
                "column_span": columns > longestChoice ? .number(Double(span)) : .string(String(span)),
                "background_enabled": .bool(background != nil),
                "background_color": HADashboardValue(background?.color),
                "background_opacity": .number(background?.opacity ?? HADashboardSectionBackground.defaultOpacity),
            ],
            tabs: (isAutomatic ? [DashboardConfigFormTab(.strategy, [])] : []) + [
                DashboardConfigFormTab(.appearance, [
                    width,
                    flag("background_enabled"),
                    section(
                        "background",
                        icon: "mdi:palette",
                        expanded: true,
                        visible: when("background_enabled", is: true),
                        [
                            field("background_color", ["ui_color": [
                                "default_color": "default",
                                "extra_options": [[
                                    "value": "default",
                                    "label": .string(
                                        source.words.text("edit_section.settings.background_color_default")
                                    ),
                                ]],
                            ]]),
                            number("background_opacity", min: 0, max: 100, slider: true, unit: "%"),
                        ]
                    ),
                    theme(),
                ].compactMap { $0 }),
            ],
            finish: { config, data, changed in
                if changed.contains("column_span") {
                    let span = data["column_span"]?.intValue ?? 1
                    config["column_span"] = span > 1 ? .number(Double(span)) : nil
                }
                finishBackground(&config, data: data, changed: changed)
                if data["theme"]?.stringValue?.isEmpty ?? true, changed.contains("theme") {
                    config["theme"] = nil
                }
            }
        )
    }

    /// The widths are named up to this many columns, and counted from there.
    private static let longestChoice = 4

    /// A section is as wide as its view when there is only one beside another.
    private static func width(columns: Int, words: DashboardFrontendWords) -> HADashboardValue? {
        guard columns > 1 else {
            return nil
        }
        guard columns <= longestChoice else {
            return number("column_span", min: 1, max: Double(columns), slider: true)
        }
        let names = ["single", "double", "triple"]
        let options: [HADashboardValue] = (1 ... columns).map { span in
            let name = span == columns || span > names.count ? "full" : names[span - 1]
            return [
                "value": .string(String(span)),
                "label": .string(words.text("edit_section.settings.column_span_options.\(name)")),
            ]
        }
        return field("column_span", ["select": ["mode": "box", "options": .array(options)]])
    }

    private nonisolated static func finishBackground(
        _ config: inout [String: HADashboardValue],
        data: [String: HADashboardValue],
        changed: Set<String>
    ) {
        let keys = ["background_enabled", "background_color", "background_opacity"]
        for key in keys {
            config[key] = nil
        }
        guard keys.contains(where: changed.contains) else {
            return
        }
        guard data["background_enabled"]?.boolValue == true else {
            config["background"] = nil
            return
        }
        var background = config["background"]?.objectValue ?? [:]
        let color = data["background_color"]?.stringValue
        background["color"] = color == "default" ? nil : color.map(HADashboardValue.string)
        background["opacity"] = data["background_opacity"]
        config["background"] = .object(background)
    }
}
