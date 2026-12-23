import HADashboardKit

/// The cards that hold other cards.
@MainActor
extension DashboardConfigForms {
    static func gridCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.grid",
            defaults: ["square": true, "columns": 3],
            tabs: [DashboardConfigFormTab(.config, [
                grid(text("title"), number("columns", min: 1, default: 3), flag("square")),
                field("cards", own(.cards)),
            ])]
        )
    }

    static func stackCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.\(source.string("type") ?? "vertical-stack")", [
            text("title"),
            field("cards", own(.cards)),
        ])
    }

    static func conditionalCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.conditional",
            tabs: [
                DashboardConfigFormTab(.conditions, [
                    field("conditions", ["ui_condition": [:]], label: "card.conditional.conditions"),
                ]),
                DashboardConfigFormTab(.card, [field("card", own(.card), label: "card.conditional.card")]),
            ]
        )
    }

    static func pictureElementsCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.picture-elements",
            show: imageShown(source, "image").merging(imageShown(source, "dark_mode_image")) { $1 },
            tabs: [DashboardConfigFormTab(.config, [
                section("card_options", icon: "mdi:cog", expanded: true, [
                    text("title"),
                    image("image"),
                    image("dark_mode_image"),
                    entity("camera_image", domains: ["camera"], required: false),
                    cameraView,
                    theme(),
                    field("state_filter", ["object": [:]]),
                    field("dark_mode_filter", ["object": [:]]),
                ]),
                rows("elements", .element, label: "card.picture-elements.elements"),
            ])]
        )
    }

    // MARK: Elements of a picture

    // swiftlint:disable:next function_body_length
    static func element(_ type: DashboardPictureElementType, _ source: DashboardConfigFormSource)
        -> DashboardConfigForm? {
        let words = "elements.\(type.rawValue)"
        let title = text("title")
        let style = field("style", ["object": [:]])
        let actions = interactions(tap: "more-info", hold: "more-info", holdIsOptional: false)
        switch type {
        case .conditional:
            return simple(source, words, [
                title,
                field("conditions", ["ui_condition": [:]], label: "card.conditional.conditions"),
                rows("elements", .element, label: "card.picture-elements.elements"),
            ])
        case .icon:
            return simple(source, words, [
                icon(entity: nil), title, entity(required: false), actions, style,
            ])
        case .image:
            return DashboardConfigForm(
                source,
                words: words,
                show: imageShown(source, "image"),
                tabs: [DashboardConfigFormTab(.config, [
                    entity(required: false),
                    title,
                    actions,
                    image("image"),
                    entity("camera_image", domains: ["camera"], required: false),
                    cameraView,
                    field("state_image", ["object": [:]]),
                    text("filter"),
                    field("state_filter", ["object": [:]]),
                    text("aspect_ratio"),
                    style,
                ])]
            )
        case .serviceButton, .actionButton:
            return serviceButton(source, words: "elements.service-button", style: style)
        case .stateBadge:
            return simple(source, words, [entity(), text("name"), title, actions, style])
        case .stateIcon:
            return simple(source, words, [
                entity(), icon(entity: nil), title, flag("state_color", default: true), actions, style,
            ])
        case .stateLabel:
            return simple(source, words, [
                entity(),
                field("attribute", ["attribute": [:]], context: ["filter_entity": "entity"]),
                text("prefix"),
                text("suffix"),
                title,
                actions,
                style,
            ])
        case .unknown:
            return nil
        }
    }

    /// The action is spread over the element's own keys, some of them under older names.
    private static func serviceButton(
        _ source: DashboardConfigFormSource,
        words: String,
        style: HADashboardValue
    ) -> DashboardConfigForm {
        var action: [String: HADashboardValue] = ["action": "perform-action"]
        action["perform_action"] = source["action"] ?? source["service"]
        action["data"] = source["data"] ?? source["service_data"]
        action["target"] = source["target"]
        return DashboardConfigForm(
            source,
            words: words,
            show: ["performed": .object(action)],
            tabs: [DashboardConfigFormTab(.config, [
                text("title", required: true),
                style,
                field("performed", ["perform_action": [:]], label: "action-editor.actions.perform-action"),
            ])],
            finish: { config, data, changed in
                config["performed"] = nil
                guard changed.contains("performed") else {
                    return
                }
                let performed = data["performed"]
                config["service"] = nil
                config["service_data"] = nil
                config["action"] = performed?["perform_action"]
                config["data"] = performed?["data"]
                config["target"] = performed?["target"]
            }
        )
    }
}
