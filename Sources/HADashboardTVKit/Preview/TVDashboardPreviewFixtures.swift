#if os(tvOS)
import Foundation
import HAKit

/// A small home for previews, tests and the demo app.
@MainActor
public enum TVDashboardPreviewFixtures {
    public static func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity {
        // swiftlint:disable:next force_try
        try! HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(timeIntervalSince1970: 1_780_000_000),
            lastUpdated: Date(timeIntervalSince1970: 1_780_000_000),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }

    public static let entities = [
        entity("light.ceiling", "on", [
            "friendly_name": "Ceiling light", "icon": "mdi:ceiling-light", "brightness": 153,
            "supported_color_modes": ["brightness"],
        ]),
        entity("light.floor_lamp", "off", ["friendly_name": "Floor lamp", "icon": "mdi:floor-lamp"]),
        entity("lock.front_door", "locked", ["friendly_name": "Front door", "icon": "mdi:lock"]),
        entity("climate.living_room", "heat", [
            "friendly_name": "Thermostat", "icon": "mdi:thermostat", "temperature": 21, "current_temperature": 20.5,
            "min_temp": 7, "max_temp": 30, "hvac_modes": ["off", "heat"],
        ]),
        entity("cover.blinds", "open", ["friendly_name": "Blinds", "icon": "mdi:blinds-open", "current_position": 60]),
        entity("media_player.speaker", "playing", [
            "friendly_name": "Kitchen speaker", "icon": "mdi:speaker", "media_title": "Night Drive",
            "media_artist": "The Midnight",
            "media_content_type": "music", "volume_level": 0.4, "supported_features": 4 | 1 | 16 | 32,
        ]),
        entity("sensor.temperature", "20.5", [
            "friendly_name": "Temperature", "icon": "mdi:thermometer", "device_class": "temperature",
            "unit_of_measurement": "°C",
        ]),
    ]

    public static let context: DashboardContext = {
        // Which icon an entity has is its host's to say: here, the one written on it.
        var describer = DashboardEntityDescriber()
        describer.icon = {
            MaterialDesignIcons(serversideValueNamed: $0.attributes.icon ?? "", fallback: .bookmarkIcon)
        }
        return DashboardContext(states: DashboardStateStore(entities: entities), describer: describer)
    }()

    public static let view: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "badges": [["type": "entity", "entity": "sensor.temperature"]],
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Living room", "icon": "mdi:sofa"],
                ["type": "tile", "entity": "light.ceiling"],
                ["type": "tile", "entity": "light.floor_lamp"],
                ["type": "tile", "entity": "lock.front_door"],
                ["type": "tile", "entity": "climate.living_room"],
                ["type": "tile", "entity": "cover.blinds"],
            ]],
            ["cards": [
                ["type": "heading", "heading": "Kitchen", "heading_style": "subtitle"],
                ["type": "media-control", "entity": "media_player.speaker"],
                ["type": "custom:mini-graph-card"],
            ]],
        ],
    ])

    /// Every kind of card with a picture. Whoever shows it says what the pictures are.
    public static let picturesView: HADashboardView = HADashboardParser.view(from: [
        "type": "sections",
        "sections": [
            ["cards": [
                ["type": "heading", "heading": "Outside", "icon": "mdi:home-outline"],
                [
                    "type": "picture-glance", "title": "Front door", "image": "/local/porch.png",
                    "entities": ["lock.front_door", "light.ceiling", "cover.blinds", "sensor.temperature"],
                ],
                ["type": "picture", "image": "/local/hills.png", "alt_text": "Hills"],
            ]],
            ["cards": [
                ["type": "heading", "heading": "Ground floor", "icon": "mdi:floor-plan"],
                ["type": "picture-elements", "image": "/local/floorplan.png", "elements": [
                    ["type": "state-icon", "entity": "light.ceiling", "style": ["top": "30%", "left": "25%"]],
                    ["type": "state-icon", "entity": "light.floor_lamp", "style": ["top": "2%", "left": "60%"]],
                    ["type": "state-label", "entity": "sensor.temperature", "style": ["top": "60%", "left": "70%"]],
                    ["type": "state-icon", "entity": "lock.front_door", "style": ["top": "88%", "left": "45%"]],
                    ["type": "icon", "icon": "mdi:compass", "style": ["top": "10%", "left": "94%"]],
                    [
                        "type": "action-button", "title": "All off", "action": "light.turn_off",
                        "style": ["top": "90%", "left": "90%"],
                    ],
                ]],
            ]],
        ],
    ])
}
#endif
