import HADashboardKit

/// The entities card, its rows, and what it draws over and under them.
@MainActor
extension DashboardConfigForms {
    static func entitiesCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        // The switch in the header is there by itself once it has two entities to turn on and off.
        let toggles = source.entityIds().filter {
            DashboardConfigFormSource.domain(of: $0)?.togglesOnTap == true
        }
        return DashboardConfigForm(
            source,
            words: "card.entities",
            base: DashboardConfigMigrations.stateColor(source.config),
            defaults: ["show_header_toggle": .bool(toggles.count > 1)],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                theme(),
                color(default: "state", state: true, none: true),
                flag("show_header_toggle"),
                field("header", own(.headerFooter, ["place": "header"]), label: "header-footer.header"),
                field("footer", own(.headerFooter, ["place": "footer"]), label: "header-footer.footer"),
                rows("entities", .row, label: "card.generic.entities"),
            ])]
        )
    }

    static func entityRow(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let base = DashboardConfigMigrations.row(source.config)
        let domain = source.domain
        let isTimestamp: Bool = switch domain {
        case .button, .inputButton, .scene, .dateTime: false
        case .event: true
        default: domain?.stateIsTimestamp == true || isTimestampSensor(source.entity)
        }
        let time = timeFormat(
            hasTimestamp: isTimestamp
                || showsTimestamp(parts(base["secondary"]), entityId: source.entityId, entity: source.entity),
            // Only the row of a sensor shows a day as words, the others let it be changed.
            hasDate: domain == .sensor && hasDateState(source.entity)
        )
        return DashboardConfigForm(
            source,
            words: "card.entity-row",
            base: base,
            tabs: [DashboardConfigFormTab(.config, [
                entity(),
                entityName(),
                grid(icon(), color(state: true, none: true)),
                content("secondary", default: nil),
                time,
            ].compactMap { $0 })],
            finish: { config, _, changed in
                if changed.contains("secondary") {
                    dropEmpty("secondary", in: &config)
                }
            }
        )
    }

    /// The graph an entities card can draw over or under its rows.
    static func graphHeaderFooter(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.sensor",
            show: ["detail": .bool(source["detail"]?.intValue == 2)],
            tabs: [DashboardConfigFormTab(.config, [
                entity(domains: ["sensor"]),
                flag("detail", label: "card.sensor.show_more_detail"),
                hoursToShow(),
            ])],
            finish: finishDetail
        )
    }

    /// `detail` is one of two numbers, asked as a switch.
    static let finishDetail: DashboardConfigForm.Finish = { config, data, changed in
        if changed.contains("detail") {
            config["detail"] = data["detail"] == true ? 2 : 1
        }
    }
}
