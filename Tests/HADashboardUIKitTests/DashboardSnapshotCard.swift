/// Each card type the renderer draws natively, as the snapshot tests configure it.
///
/// Not among them: the clock, which shows the time the test runs at, the iframe card, a web view
/// the layer capture does not draw, the picture card, whose picture comes from the network, and
/// the card shown while Home Assistant starts, whose spinner is never still, and the map card,
/// whose tiles come from the network after the capture (what it shows is `MapCardPlacesTests`').
/// The charts are drawn up to `DashboardSnapshotFixtures.now`, over its made-up history.
enum DashboardSnapshotCard: String, CaseIterable {
    case heading
    case tile
    case area
    case homeSummary = "home-summary"
    case shortcut
    case repairs
    case updates
    case discoveredDevices = "discovered-devices"
    case markdown
    case emptyState = "empty-state"
    case conditional
    case pictureEntity = "picture-entity"
    case mediaControl = "media-control"
    case entities
    case verticalStack = "vertical-stack"
    case horizontalStack = "horizontal-stack"
    case grid
    case button
    case entity
    case glance
    case gauge
    case light
    case thermostat
    case sensor
    case weatherForecast = "weather-forecast"
    case toggleGroup = "toggle-group"
    case alert
    case logbook
    case historyGraph = "history-graph"
    case historyGraphOptions = "history-graph-options"
    case statisticsGraph = "statistics-graph"
    case statisticsGraphBars = "statistics-graph-bars"
    case statistic
    case distribution
    case distributionMismatch = "distribution-mismatch"
    case unsupported

    var yaml: String {
        switch self {
        case .heading:
            """
            type: heading
            heading: Living room
            icon: mdi:sofa
            badges:
              - type: entity
                entity: sensor.living_room_temperature
            """
        case .tile:
            "type: tile\nentity: light.ceiling"
        case .area:
            "type: area\narea: living_room"
        case .homeSummary:
            "type: home-summary\nsummary: light"
        case .shortcut:
            """
            type: shortcut
            label: Energy
            icon: mdi:lightning-bolt
            color: amber
            tap_action:
              action: navigate
              navigation_path: /energy
            """
        case .repairs:
            "type: repairs"
        case .updates:
            "type: updates"
        case .discoveredDevices:
            "type: discovered-devices"
        case .markdown:
            """
            type: markdown
            content: |
              ## Good morning
              The **coffee machine** is on, and the front door is locked.
            """
        case .emptyState:
            """
            type: empty-state
            icon: mdi:sofa
            title: Nothing here yet
            content: Add devices to this area to see them here.
            """
        case .conditional:
            """
            type: conditional
            conditions:
              - condition: state
                entity: light.ceiling
                state: "on"
            card:
              type: tile
              entity: light.ceiling
            """
        case .pictureEntity:
            "type: picture-entity\nentity: light.ceiling"
        case .mediaControl:
            "type: media-control\nentity: media_player.living_room"
        case .entities:
            """
            type: entities
            title: Living room
            entities:
              - light.ceiling
              - light.floor_lamp
              - sensor.living_room_temperature
              - cover.blinds
              - switch.coffee_machine
            """
        case .verticalStack:
            """
            type: vertical-stack
            cards:
              - type: tile
                entity: light.ceiling
              - type: tile
                entity: lock.front_door
            """
        case .horizontalStack:
            """
            type: horizontal-stack
            cards:
              - type: button
                entity: light.ceiling
              - type: button
                entity: switch.coffee_machine
            """
        case .grid:
            """
            type: grid
            columns: 3
            cards:
              - type: button
                entity: light.ceiling
              - type: button
                entity: light.floor_lamp
              - type: button
                entity: switch.coffee_machine
            """
        case .button:
            "type: button\nentity: light.ceiling"
        case .entity:
            "type: entity\nentity: sensor.living_room_temperature"
        case .glance:
            """
            type: glance
            title: At a glance
            entities:
              - sensor.living_room_temperature
              - sensor.living_room_humidity
              - lock.front_door
            """
        case .gauge:
            "type: gauge\nentity: sensor.living_room_humidity"
        case .light:
            "type: light\nentity: light.ceiling"
        case .thermostat:
            "type: thermostat\nentity: climate.living_room"
        case .sensor:
            "type: sensor\nentity: sensor.living_room_temperature"
        case .weatherForecast:
            "type: weather-forecast\nentity: weather.home\nshow_forecast: false"
        case .toggleGroup:
            """
            type: toggle-group
            entities:
              - light.ceiling
              - light.floor_lamp
              - switch.coffee_machine
            """
        case .alert:
            "type: alert\nentity: sensor.remote_battery"
        case .logbook:
            "type: logbook\nentities:\n  - lock.front_door"
        case .historyGraph:
            """
            type: history-graph
            title: Laundry
            hours_to_show: 12
            entities:
              - binary_sensor.back_door
              - sensor.washer_power
              - entity: sensor.dryer_power
                name: Dryer
            """
        case .statistic:
            """
            type: statistic
            entity: sensor.washer_power
            name: Washer this month
            stat_type: mean
            period:
              calendar:
                period: month
            """
        case .distribution:
            """
            type: distribution
            title: Laundry room
            entities:
              - sensor.washer_power
              - sensor.dryer_power
              - entity: sensor.fridge_power
                color: teal
            """
        case .distributionMismatch:
            """
            type: distribution
            entities:
              - sensor.washer_power
              - sensor.living_room_temperature
            """
        case .historyGraphOptions:
            """
            type: history-graph
            label_position: below
            min_y_axis: 0
            max_y_axis: 400
            entities:
              - binary_sensor.back_door
              - entity: sensor.washer_power
                color: deep-orange
              - sensor.fridge_power
            """
        case .statisticsGraph:
            """
            type: statistics-graph
            title: Washer
            days_to_show: 2
            period: hour
            stat_types:
              - mean
              - min
              - max
            entities:
              - sensor.washer_power
            """
        case .statisticsGraphBars:
            """
            type: statistics-graph
            chart_type: bar
            period: day
            days_to_show: 7
            stat_types: change
            entities:
              - sensor.washer_power
              - entity: sensor.dryer_power
                name: Dryer
            """
        case .unsupported:
            "type: custom:button-card\nentity: light.ceiling"
        }
    }
}
