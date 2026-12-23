import HADashboardKit

/// The cards made of a picture.
@MainActor
extension DashboardConfigForms {
    static func pictureCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.picture",
            show: imageShown(source, "image"),
            tabs: [DashboardConfigFormTab(.config, [
                image("image"),
                entity("image_entity", domains: ["image", "person"], required: false),
                text("alt_text"),
                theme(),
                interactions(tap: nil),
            ])]
        )
    }

    static func pictureEntityCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.picture-entity",
            defaults: ["show_state": true, "show_name": true, "camera_view": "auto", "fit_mode": "cover"],
            show: imageShown(source, "image"),
            tabs: [DashboardConfigFormTab(.config, [
                entity(),
                flag("show_entity_picture"),
                entityName(),
                image("image"),
                entity("camera_image", domains: ["camera"], required: false),
                pictureShape(source),
                grid(flag("show_name"), flag("show_state")),
                theme(),
                interactions(tap: "more-info"),
            ])]
        )
    }

    static func pictureGlanceCard(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        DashboardConfigForm(
            source,
            words: "card.picture-glance",
            defaults: ["camera_view": "auto", "fit_mode": "cover"],
            show: imageShown(source, "image"),
            tabs: [DashboardConfigFormTab(.config, [
                text("title"),
                image("image"),
                entity("image_entity", domains: ["image", "person"], required: false),
                entity("camera_image", domains: ["camera"], required: false),
                pictureShape(source),
                entity(required: false),
                theme(),
                interactions(tap: "more-info"),
                rows("entities", .pictureGlanceEntity, label: "card.generic.entities"),
            ])]
        )
    }

    static func pictureGlanceEntity(_ source: DashboardConfigFormSource) -> DashboardConfigForm {
        simple(source, "card.generic", [
            entity(),
            grid(icon(), flag("show_state")),
            interactions(tap: source.domain?.togglesOnTap == true ? "toggle" : "more-info"),
        ])
    }

    /// How a picture fills its card. The ratio does nothing once the layout says how tall it is.
    private static func pictureShape(_ source: DashboardConfigFormSource) -> HADashboardValue {
        let hasRows = if case .number? = source["grid_options"]?["rows"] { true } else { false }
        return grid(
            cameraView,
            select("fit_mode", .dropdown, ["cover", "contain", "fill"]),
            text("aspect_ratio")
                .setting("helper_key", to: hasRows ? "card.generic.aspect_ratio_ignored" : nil)
        )
    }

    /// An image written as its address is shown as what the media picker gives.
    static func imageShown(_ source: DashboardConfigFormSource, _ key: String) -> [String: HADashboardValue] {
        guard case let .string(address)? = source[key] else {
            return [:]
        }
        return [key: ["media_content_id": .string(address)]]
    }
}

extension DashboardConfigForms {
    static let cameraView = select("camera_view", .dropdown, ["auto", "live"])

    static func image(_ name: String) -> HADashboardValue {
        field(
            name,
            ["media": ["accept": ["image/*"], "image_upload": true, "hide_content_type": true]],
            helper: "card.picture.content_id_helper"
        )
    }
}
