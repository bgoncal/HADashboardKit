import HADashboardKit

/// The clock, the date, the calendar and the lists of things to do.
@MainActor
extension DashboardConfigForms {
    static func clockCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let analog = when("clock_style", is: "analog")
        return DashboardConfigForm(
            source,
            words: "card.clock",
            defaults: [
                "clock_style": "digital", "clock_size": "small", "show_seconds": false, "no_background": false,
                "border": false, "ticks": "hour", "face_style": "markers",
            ],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                select("clock_style", .box, ["digital", "analog"]),
                select("clock_size", .dropdown, ["small", "medium", "large"]),
                flag("show_seconds"),
                flag("no_background"),
                field("date_format", ["ui_clock_date_format": [:]]),
                field(
                    "time_format", ["ui_clock_time_format": [:]], visible: when("clock_style", is: "digital")
                ),
                flag("border", visible: analog),
                select("ticks", .dropdown, ["none", "quarter", "hour", "minute"], visible: analog),
                select(
                    "seconds_motion", .dropdown, ["continuous", "tick"], default: "continuous",
                    visible: all(analog, when("show_seconds", is: true))
                ),
                select(
                    "face_style", .dropdown, ["markers", "numbers_upright", "roman"],
                    visible: all(analog, when("ticks", isNot: "none"))
                ),
                field("time_zone", ["timezone": [:]]),
            ])],
            finish: { config, data, changed in
                for key in ["date_format", "time_format"] where changed.contains(key) {
                    dropEmpty(key, in: &config)
                }
                if changed.contains("clock_style") {
                    let unused = data["clock_style"] == "analog"
                        ? ["time_format"]
                        : ["border", "ticks", "seconds_motion", "face_style"]
                    unused.forEach { config[$0] = nil }
                }
                if changed.contains("ticks"), data["ticks"] == "none" {
                    config["face_style"] = nil
                }
            }
        )
    }

    static func dateCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.date",
            defaults: ["date_size": "small", "no_background": false],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                select("date_size", .dropdown, ["small", "medium", "large"]),
                field("date_format", ["ui_clock_date_format": [:]]),
                flag("no_background"),
                field("time_zone", ["timezone": [:]]),
            ])],
            finish: { config, _, changed in
                if changed.contains("date_format") {
                    dropEmpty("date_format", in: &config)
                }
            }
        )
    }

    static func calendarCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let adds = when("show_add_event", is: true)
        return DashboardConfigForm(
            source,
            words: "card.calendar",
            defaults: ["initial_view": "dayGridMonth", "add_event_style": "below", "add_event_size": "small"],
            tabs: [DashboardConfigFormTab(.config, [
                grid(
                    text("title"),
                    select("initial_view", .dropdown, ["dayGridMonth", "dayGridDay", "listWeek"])
                ),
                theme(),
                flag("show_add_event"),
                grid(
                    select("add_event_style", .dropdown, ["below", "on_top", "header"], visible: adds),
                    select(
                        "add_event_size", .dropdown, ["small", "medium", "large"],
                        visible: all(adds, when("add_event_style", isNot: "header"))
                    )
                ),
                entity(
                    "entities", domains: ["calendar"], multiple: true, label: "card.calendar.calendar_entities"
                ),
            ])]
        )
    }

    static func timerListCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.timer-list", [
            entity(domains: ["timer_list"]),
            text("title"),
            theme(),
            flag("hide_create", label: "card.timer-list.hide_create"),
        ])
    }

    static func todoListCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        let canMove = TodoListFeature.moveItem
            .isSupported(by: DashboardEntityAttributes(source.entity).supportedFeatures)
        return DashboardConfigForm(
            source,
            words: "card.todo-list",
            defaults: ["display_order": "none", "item_tap_action": "edit"],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                entity(domains: ["todo"]),
                theme(),
                flag("hide_completed"),
                flag("hide_create"),
                flag("hide_section_headers"),
                select(
                    "display_order", .dropdown,
                    ["none", "alpha_asc", "alpha_desc", "duedate_asc", "duedate_desc"],
                    key: canMove ? "display_order_manual" : "display_order"
                ),
                field("due_date_period", ["period": ["options": [
                    "today", "tomorrow", "this_week", "next_week", "this_month", "next_month", "next_7d",
                    "next_30d", "none",
                ]]]),
                interactions([select("item_tap_action", .dropdown, ["edit", "toggle"])]),
            ])],
            finish: { config, _, changed in
                if changed.contains("item_tap_action"), config["item_tap_action"] == "edit" {
                    config["item_tap_action"] = nil
                }
            }
        )
    }

    static func logbookCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        // The card used to have a list of entities where it now has a target.
        var base = source.config
        if let entities = source["entities"] {
            base["target"] = ["entity_id": entities]
            base["entities"] = nil
        }
        let entities = base["target"]?["entity_id"]
        return DashboardConfigForm(
            source,
            words: "card.logbook",
            base: base,
            defaults: ["name_detail": "auto"],
            show: ["context_entities": entities ?? .null],
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                grid(theme(), hoursToShow()),
                select("name_detail", .dropdown, ["auto", "none", "entity", "device", "area"], required: true),
                field(
                    "state_filter", ["state": ["multiple": true]],
                    context: ["filter_entity": "context_entities"]
                ),
                field("target", ["target": [:]], label: "card.generic.entities"),
            ])],
            finish: { config, _, _ in config["context_entities"] = nil }
        )
    }
}
