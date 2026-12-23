import Foundation
import HADashboardKit
import HAKit

/// What a new card, badge or part of a card starts as: `getStubConfig` of each, with an entity of the
/// house it can show something of, one the dashboard does not show yet where there is one.
@MainActor
public struct DashboardCardStubs {
    private let context: DashboardContext
    private let unused: [String]
    private let used: [String]

    /// - Parameter dashboard: the whole configuration the new thing goes into.
    public init(context: DashboardContext, dashboard: HADashboardValue = .null) {
        self.context = context
        let shown = DashboardUsedEntities.ids(in: dashboard)
        // `isValidEntityId` and the domains no card is suggested for.
        let offered = context.hass.entityIds.filter { id in
            guard let entity = context.states.entity(id) else {
                return false
            }
            return !["zone", "persistent_notification"].contains(entity.domain)
                && !DashboardEntityStates.common.contains(entity.state)
        }
        unused = offered.filter { !shown.contains($0) }
        used = offered.filter(shown.contains)
    }

    // MARK: Cards

    // One line for each card, as the frontend has one function for each.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    public func card(_ type: DashboardCardType) -> [String: HADashboardValue] {
        var stub: [String: HADashboardValue] = switch type {
        case .alarmPanel: alarmPanel
        case .alert: ["entity": first(Self.alertDomains)]
        case .area: ["area": .string(context.hass.areas.first?.areaId ?? "")]
        case .button: ["entity": first(["light", "switch"])]
        case .calendar: ["entities": list(2, ["calendar"])]
        case .conditional: ["conditions": [], "card": .object([:])]
        case .distribution: ["entities": .array(distribution.map { .string($0) })]
        case .emptyState: ["title": "Welcome Home", "content": "This is an empty state card."]
        case .entities: ["entities": list(3, ["light", "switch", "sensor"])]
        case .entity: ["entity": first(["sensor", "light", "switch"])]
        case .entityFilter: entityFilter
        case .gauge: ["entity": first(Self.numericDomains, where: isNumeric)]
        case .glance: ["entities": list(3, ["sensor"])]
        case .heading:
            ["icon": "mdi:fridge", "heading": .string(context.strings.form.words.text("card.heading.default_heading"))]
        case .historyGraph: ["entities": ["sun.sun"]]
        case .humidifier:
            ["entity": first(["humidifier"]), "features": [["type": "humidifier-toggle"]]]
        case .iframe: ["url": "https://www.home-assistant.io", "aspect_ratio": "50%"]
        case .light: ["entity": first(["light"])]
        case .logbook: ["target": ["entity_id": list(3, ["light", "switch"])]]
        case .map: ["entities": list(2, ["device_tracker"]), "theme_mode": "auto"]
        case .markdown: ["content": .string(Self.markdown)]
        case .mediaControl: ["entity": first(["media_player"])]
        case .picture: ["image": Self.image("t-shirt-promo")]
        case .pictureElements: pictureElements
        case .pictureEntity: ["entity": first(["light", "switch"]), "image": Self.image("bedroom")]
        case .pictureGlance:
            [
                "title": "Kitchen", "image": Self.image("kitchen"),
                "entities": list(2, ["sensor", "binary_sensor"]),
            ]
        case .plantStatus: ["entity": first(["plant"])]
        case .sensor: ["entity": first(Self.numericDomains, where: hasUnit), "graph": "line"]
        case .shortcut: ["tap_action": Self.homeAction]
        case .grid, .horizontalStack, .verticalStack: ["cards": []]
        case .statistic:
            ["entity": first(["sensor"], where: hasStateClass), "period": ["calendar": ["period": "month"]]]
        case .statisticsGraph: ["entities": [first(["sensor"], where: hasStateClass)]]
        case .thermostat: ["entity": first(["climate"])]
        case .tile: ["entity": first(["sensor", "light", "switch"])]
        case .timerList: ["entity": first(["timer_list"])]
        case .todoList: ["entity": first(["todo"])]
        case .weatherForecast: ["entity": first(["weather"])]
        case .energyDateSelection: ["vertical_opening_direction": "auto", "opening_direction": "auto"]
        case .energySourcesTable:
            ["show_only_totals": false, "types": ["grid", "solar", "battery", "home"]]
        default:
            type.rawValue.hasSuffix("-sankey")
                ? ["layout": "auto", "group_by_floor": true, "group_by_area": true] : [:]
        }
        stub["type"] = .string(type.rawValue)
        return stub
    }

    private var alarmPanel: [String: HADashboardValue] {
        let entity = first(["alarm_control_panel"])
        let features = DashboardEntityAttributes(entity.stringValue.flatMap(context.states.entity)).supportedFeatures
        let modes: [(AlarmMode, String)] = [(.armedHome, "arm_home"), (.armedAway, "arm_away")]
        return [
            "entity": entity,
            "states": .array(modes.filter { !AlarmMode.supported(by: features, in: [$0.0]).isEmpty }.map {
                .string($0.1)
            }),
        ]
    }

    private var entityFilter: [String: HADashboardValue] {
        let entities = find(3, ["light", "switch", "sensor"])
        let state = entities.first.flatMap(context.states.state)
        return [
            "entities": .array(entities.map { .string($0) }),
            "conditions": state.map { [["condition": "state", "state": .string($0)]] } ?? [],
            "card": ["type": "entities"],
        ]
    }

    private var pictureElements: [String: HADashboardValue] {
        [
            "elements": [[
                "type": "state-badge",
                "entity": first(["sensor", "binary_sensor"]),
                "style": ["top": "32%", "left": "40%"],
            ]],
            "image": Self.image("floorplan"),
        ]
    }

    /// Three sensors of power, else of the kind of sensor there are most of.
    private var distribution: [String] {
        let power = find(3, ["sensor"]) { entity in
            isNumeric(entity) && DashboardEntityAttributes(entity).string("device_class") == "power"
        }
        if power.count >= 2 {
            return power
        }
        var groups: [(name: String, ids: [String])] = []
        for id in used + unused {
            guard let entity = context.states.entity(id), entity.domain == "sensor", isNumeric(entity),
                  let name = DashboardEntityAttributes(entity).string("device_class")
            else {
                continue
            }
            if let index = groups.firstIndex(where: { $0.name == name }) {
                groups[index].ids.append(id)
            } else {
                groups.append((name, [id]))
            }
        }
        let largest = groups.reduce(nil as (name: String, ids: [String])?) { best, group in
            group.ids.count > (best?.ids.count ?? 1) ? group : best
        }
        return largest.map { Array($0.ids.prefix(3)) } ?? power
    }

    // MARK: Badges and parts of cards

    /// What a badge starts as, `nil` for one that needs nothing but its type.
    public func badge(_ type: String) -> [String: HADashboardValue] {
        switch type {
        case "entity": ["type": "entity", "entity": first(["sensor", "light", "switch"])]
        case "alert": ["type": "alert", "entity": first(Self.alertDomains)]
        case "shortcut": ["type": "shortcut", "tap_action": Self.homeAction]
        default: ["type": .string(type)]
        }
    }

    public func headingBadge(_ type: String) -> [String: HADashboardValue] {
        switch type {
        case "button": ["type": "button", "icon": "mdi:gesture-tap-button"]
        case "entity": ["type": "entity", "entity": first(nil)]
        default: ["type": .string(type)]
        }
    }

    public func headerFooter(_ type: String) -> [String: HADashboardValue] {
        switch type {
        case "graph": ["type": "graph", "entity": first(["sensor"], where: hasUnit)]
        case "buttons": ["type": "buttons", "entities": []]
        case "picture":
            [
                "type": "picture",
                "image": "https://www.home-assistant.io/images/lovelace/header-footer/balloons-header.png",
                "tap_action": ["action": "none"],
                "hold_action": ["action": "none"],
            ]
        default: ["type": .string(type)]
        }
    }

    /// What an element of a picture starts as.
    public func pictureElement(_ type: DashboardPictureElementType) -> [String: HADashboardValue] {
        switch type {
        case .icon:
            ["type": "icon", "icon": "mdi:alert-circle"]
        case .actionButton, .serviceButton:
            [
                "type": "action-button",
                "action": "homeassistant.turn_on",
                "title": .string(context.strings.form.words.text("ui.card.common.turn_on")),
            ]
        case .stateBadge, .stateIcon, .stateLabel:
            ["type": .string(type.rawValue), "entity": first(["light", "switch", "sensor"])]
        case .conditional, .image, .unknown:
            ["type": .string(type.rawValue)]
        }
    }

    // MARK: Entities

    /// `ALERT_DOMAINS`.
    static let alertDomains = ["alarm_control_panel", "binary_sensor", "cover", "lock"]
    private static let numericDomains = ["counter", "input_number", "number", "sensor"]

    /// `findEntities`: of those not shown yet first, then of the others.
    private func find(
        _ count: Int,
        _ domains: [String]?,
        where isOffered: (HAEntity) -> Bool = { _ in true }
    ) -> [String] {
        let found = (unused + used).filter { id in
            guard let entity = context.states.entity(id) else {
                return false
            }
            return domains?.contains(entity.domain) != false && isOffered(entity)
        }
        return Array(found.prefix(count))
    }

    private func list(_ count: Int, _ domains: [String]) -> HADashboardValue {
        .array(find(count, domains).map { .string($0) })
    }

    private func first(
        _ domains: [String]?,
        where isOffered: (HAEntity) -> Bool = { _ in true }
    ) -> HADashboardValue {
        .string(find(1, domains, where: isOffered).first ?? "")
    }

    private func isNumeric(_ entity: HAEntity) -> Bool {
        Double(entity.state) != nil
    }

    private func hasUnit(_ entity: HAEntity) -> Bool {
        isNumeric(entity) && DashboardEntityAttributes(entity).string("unit_of_measurement") != nil
    }

    private func hasStateClass(_ entity: HAEntity) -> Bool {
        DashboardEntityAttributes(entity).string("state_class") != nil
    }

    private static let homeAction: HADashboardValue = ["action": "navigate", "navigation_path": "/home"]

    private static func image(_ name: String) -> HADashboardValue {
        .string("https://demo.home-assistant.io/stub_config/\(name).png")
    }

    private static let markdown = """
    The **Markdown** card allows you to write any text. You can style it **bold**, *italicized*, \
    ~strikethrough~ etc. You can do images, links, and more.

    For more information see the [Markdown Cheatsheet](https://commonmark.org/help).
    """
}
