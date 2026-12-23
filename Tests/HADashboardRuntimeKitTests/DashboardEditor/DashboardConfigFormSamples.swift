import Foundation
import HADashboardKit
@testable import HADashboardRuntimeKit

/// A configuration of each type that has a visual editor, as somebody would have written it.
enum DashboardConfigFormSamples {
    struct Sample: CustomStringConvertible, Sendable {
        let kind: DashboardConfigFormKind
        let json: String

        init(_ kind: DashboardConfigFormKind, _ json: String) {
            self.kind = kind
            self.json = json
        }

        var description: String {
            "\(kind.rawValue): \(json.prefix(60))"
        }
    }

    static func config(_ json: String) -> [String: HADashboardValue] {
        guard let object = try? JSONSerialization.jsonObject(with: Data(json.utf8)) else {
            return [:]
        }
        return HADashboardValue(preserving: object).objectValue ?? [:]
    }

    static let action = #"{"action": "navigate", "navigation_path": "/x", "confirmation": {"text": null}}"#

    static let cards: [Sample] = [
        #"{"type": "alarm-panel", "entity": "alarm_control_panel.home", "states": ["arm_home"]}"#,
        #"{"type": "alert", "entity": "binary_sensor.smoke", "vertical": true, "state_content": "state"}"#,
        #"{"type": "area", "area": "living_room", "display_type": "compact", "vertical": true, "sensor_classes": []}"#,
        #"{"type": "button", "entity": "light.ceiling", "icon_height": "40px", "tap_action": \#(action)}"#,
        #"{"type": "calendar", "entities": ["calendar.home"], "initial_view": "listWeek"}"#,
        #"{"type": "clock", "clock_style": "analog", "time_zone": "Europe/Amsterdam"}"#,
        #"{"type": "conditional", "conditions": [{"condition": "moon"}], "card": {"type": "custom:x", "a": null}}"#,
        #"{"type": "date"}"#,
        #"{"type": "distribution", "entities": [{"entity": "sensor.coffee_machine_power", "x": null}]}"#,
        #"{"type": "empty-state", "content_only": true, "buttons": [{"text": "Go", "x": 1}]}"#,
        #"{"type": "entities", "entities": ["light.ceiling", {"type": "divider"}, {"type": "custom:row", "a": null}]}"#,
        #"{"type": "entity", "entity": "light.ceiling", "attribute": "brightness"}"#,
        #"{"type": "gauge", "entity": "sensor.living_room_humidity", "severity": {"green": 1, "yellow": 2, "red": 3}}"#,
        #"{"type": "gauge", "entity": "sensor.living_room_humidity", "segments": [{"from": 0, "color": "red", "x": 1}]}"#,
        #"{"type": "glance", "entities": ["light.ceiling", {"entity": "light.desk", "x": null}]}"#,
        #"{"type": "grid", "cards": [{"type": "custom:x", "a": null}], "columns": 2}"#,
        #"{"type": "heading", "heading": "Kitchen", "badges": [{"type": "custom:x", "a": null}]}"#,
        #"{"type": "history-graph", "entities": ["light.ceiling", {"entity": "sensor.a", "x": null}]}"#,
        #"{"type": "horizontal-stack", "cards": [{"type": "custom:x", "a": null}]}"#,
        #"{"type": "humidifier", "entity": "humidifier.a"}"#,
        #"{"type": "iframe", "url": "https://example.com"}"#,
        #"{"type": "light", "entity": "light.ceiling", "tap_action": \#(action)}"#,
        #"{"type": "logbook", "target": {"entity_id": ["light.ceiling"]}, "hours_to_show": 12}"#,
        #"{"type": "map", "entities": ["person.alex", {"entity": "zone.home", "x": null}], "hours_to_show": 2}"#,
        #"{"type": "markdown", "content": "Hello {{ 1 }}", "text_only": true}"#,
        #"{"type": "media-control", "entity": "media_player.tv"}"#,
        #"{"type": "picture", "image": "/local/a.png", "tap_action": \#(action)}"#,
        #"{"type": "picture-elements", "image": "/local/a.png", "elements": [{"type": "custom:x", "a": null}]}"#,
        #"{"type": "picture-entity", "entity": "light.ceiling", "image": "/local/a.png"}"#,
        #"{"type": "picture-glance", "title": "A", "image": "/local/a.png", "entities": [{"entity": "light.desk"}]}"#,
        #"{"type": "plant-status", "entity": "plant.a"}"#,
        #"{"type": "sensor", "entity": "sensor.living_room_humidity", "detail": 2, "limits": {"min": 1, "x": null}}"#,
        #"{"type": "shortcut", "tap_action": \#(action), "vertical": true}"#,
        #"{"type": "statistic", "entity": "sensor.a", "stat_type": "mean", "period": {"calendar": {"period": "day"}}}"#,
        #"{"type": "statistics-graph", "entities": ["sensor.a", {"entity": "sensor.b", "x": null}], "period": "day"}"#,
        #"{"type": "thermostat", "entity": "climate.living_room"}"#,
        #"{"type": "tile", "entity": "light.ceiling", "primary": "Lamp", "vertical": true}"#,
        #"{"type": "timer-list", "entity": "timer.a"}"#,
        #"{"type": "todo-list", "entity": "todo.a"}"#,
        #"{"type": "vertical-stack", "cards": [{"type": "custom:x", "a": null}]}"#,
        #"{"type": "weather-forecast", "entity": "weather.home", "show_forecast": false}"#,
        #"{"type": "energy-date-selection"}"#,
        #"{"type": "energy-devices-graph", "collection_key": "energy_x"}"#,
        #"{"type": "power-sankey"}"#,
    ].map { Sample(.card, $0) }

    static let parts: [Sample] = [
        Sample(.badge, #"{"entity": "light.ceiling", "show_name": true, "x": null}"#),
        Sample(.badge, #"{"type": "entity", "entity": "light.ceiling", "label": "A", "content": ["state"]}"#),
        Sample(.badge, #"{"type": "state-label", "entity": "light.ceiling", "name": "Lamp"}"#),
        Sample(.badge, #"{"type": "alert", "entity": "binary_sensor.smoke", "show_state": true}"#),
        Sample(.badge, #"{"type": "shortcut", "text": "Go", "tap_action": \#(action)}"#),
        Sample(.row, #"{"entity": "sensor.living_room_temperature", "secondary": [{"type": "state", "x": null}]}"#),
        Sample(.headingBadge, #"{"type": "entity", "entity": "light.ceiling", "visibility": [{"condition": "moon"}]}"#),
        Sample(.headingBadge, #"{"type": "button", "text": "Go", "tap_action": \#(action)}"#),
        Sample(.headerFooter, #"{"type": "graph", "entity": "sensor.living_room_humidity", "detail": 2}"#),
        Sample(.historyEntity, #"{"entity": "sensor.living_room_humidity", "color": "red"}"#),
        Sample(.statisticEntity, #"{"entity": "sensor.living_room_humidity", "color": "red"}"#),
        Sample(.distributionEntity, #"{"entity": "sensor.coffee_machine_power", "color": "red"}"#),
        Sample(.glanceEntity, #"{"entity": "light.ceiling", "show_state": false}"#),
        Sample(.pictureGlanceEntity, #"{"entity": "light.ceiling", "show_state": true}"#),
        Sample(.mapEntity, #"{"entity": "person.alex", "label_mode": "state"}"#),
    ] + DashboardPictureElementType.allCases.filter { $0 != .unknown }.map {
        Sample(.element, """
        {"type": "\($0.rawValue)", "entity": "light.ceiling", "style": {"top": "1%", "x": null}, \
        "conditions": [], "elements": [{"type": "custom:x", "a": null}], "action": "light.toggle"}
        """)
    } + DashboardCardFeatureType.allCases.filter(\.isEditable).map {
        Sample(.feature, #"{"type": "\#($0.rawValue)"}"#)
    }
}
