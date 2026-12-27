import HADashboardKit
import Testing

/// The cards past the ones a generated dashboard uses: each is read into its own model.
struct MoreCardTypesTests {
    @Test func theEnergyCardsShareOneModelAndSayWhichTheyAre() throws {
        let card = try HADashboardParser.card(yaml: """
        type: energy-devices-graph
        collection_key: energy_dashboard
        title: Devices
        max_devices: 5
        modes: [bar, pie]
        hide_compound_stats: true
        """)
        guard case let .energy(energy) = card.content else {
            Issue.record("not an energy card")
            return
        }
        #expect(energy.kind == .energyDevicesGraph)
        #expect(energy.options.collectionKey == "energy_dashboard")
        #expect(energy.options.title == "Devices")
        #expect(energy.options.maxDevices == 5)
        #expect(energy.options.modes == [.bar, .pie])
        #expect(energy.options.hidesCompoundStats == true)
    }

    @Test(arguments: HADashboardEnergyCardKind.allCases.filter { $0 != .unknown })
    func everyEnergyCardIsAnEnergyCard(kind: HADashboardEnergyCardKind) {
        let card = HADashboardParser.card(from: ["type": .string(kind.rawValue)])
        guard case let .energy(energy) = card.content else {
            Issue.record("\(kind.rawValue) is not an energy card")
            return
        }
        #expect(energy.kind == kind)
    }

    @Test func aStatisticReadsTheEntityTheFrontendShows() throws {
        // The frontend's type lists `entities`; its card reads `entity`, `icon` and `unit`.
        let card = try HADashboardParser.card(yaml: """
        type: statistic
        entity: sensor.energy
        icon: mdi:flash
        unit: Wh
        stat_type: change
        period:
          calendar:
            period: month
        """)
        guard case let .statistic(statistic) = card.content else {
            Issue.record("not a statistic card")
            return
        }
        #expect(statistic.entity == "sensor.energy")
        #expect(statistic.icon == "mdi:flash")
        #expect(statistic.unit == "Wh")
        #expect(statistic.statType == .change)
        guard case let .calendar(calendar) = statistic.period else {
            Issue.record("not a calendar period")
            return
        }
        #expect(calendar.period == "month")
    }

    @Test func aStatisticsGraphReadsItsTitle() throws {
        let card = try HADashboardParser.card(yaml: "type: statistics-graph\ntitle: Energy\nentities: [sensor.energy]")
        guard case let .statisticsGraph(graph) = card.content else {
            Issue.record("not a statistics graph")
            return
        }
        #expect(graph.title == "Energy")
        #expect(graph.entities.map(\.entity) == ["sensor.energy"])
    }

    @Test func aMapReadsItsEntitiesAndSources() throws {
        let card = try HADashboardParser.card(yaml: """
        type: map
        default_zoom: 12
        hours_to_show: 4
        theme_mode: dark
        entities:
          - person.bruno
          - entity: device_tracker.car
            label_mode: attribute
            attribute: speed
            unit: km/h
            focus: false
            color: red
        geo_location_sources:
          - all
          - source: gdacs
            focus: false
        """)
        guard case let .map(map) = card.content else {
            Issue.record("not a map")
            return
        }
        #expect(map.defaultZoom == 12)
        #expect(map.hoursToShow == 4)
        #expect(map.themeMode == .dark)
        #expect(map.entities.map(\.entity) == ["person.bruno", "device_tracker.car"])
        #expect(map.entities[1].labelMode == .attribute)
        #expect(map.entities[1].attribute == "speed")
        #expect(map.entities[1].unit == "km/h")
        #expect(map.entities[1].isInFocus == false)
        #expect(map.entities[1].color == "red")
        #expect(map.geoLocationSources.map(\.source) == ["all", "gdacs"])
    }

    @Test func aHistoryGraphReadsItsEntitiesAndAxis() throws {
        let card = try HADashboardParser.card(yaml: """
        type: history-graph
        title: Temperatures
        hours_to_show: 48
        min_y_axis: 10
        max_y_axis: 30
        fit_y_data: true
        logarithmic_scale: false
        entities:
          - sensor.inside
          - entity: sensor.outside
            name: Outside
            color: blue
        """)
        guard case let .historyGraph(graph) = card.content else {
            Issue.record("not a history graph")
            return
        }
        #expect(graph.title == "Temperatures")
        #expect(graph.hoursToShow == 48)
        #expect(graph.minYAxis == 10)
        #expect(graph.maxYAxis == 30)
        #expect(graph.fitsYData == true)
        #expect(graph.usesLogarithmicScale == false)
        #expect(graph.entities.map(\.entity) == ["sensor.inside", "sensor.outside"])
        #expect(graph.entities[1].name == .text("Outside"))
        #expect(graph.entities[1].color == "blue")
    }

    @Test func anEntityFilterReadsWhatItFiltersBy() throws {
        let card = try HADashboardParser.card(yaml: """
        type: entity-filter
        show_empty: false
        state_filter:
          - "on"
          - operator: ">"
            value: 20
            attribute: temperature
        entities:
          - light.a
          - entity: light.b
            state_filter: ["off"]
        card:
          type: glance
        """)
        guard case let .entityFilter(filter) = card.content else {
            Issue.record("not an entity filter")
            return
        }
        #expect(filter.showsEmpty == false)
        #expect(filter.stateFilter?.map(\.values) == [["on"], ["20"]])
        #expect(filter.stateFilter?[1].comparison == ">")
        #expect(filter.stateFilter?[1].attribute == "temperature")
        #expect(filter.entities.map(\.entity) == ["light.a", "light.b"])
        #expect(filter.entities[1].stateFilter?.map(\.values) == [["off"]])
        #expect(filter.card?["type"]?.stringValue == "glance")
    }

    @Test func theSmallerCardsReadTheirOptions() throws {
        guard case let .alarmPanel(alarm) = try HADashboardParser.card(
            yaml: "type: alarm-panel\nentity: alarm_control_panel.home\nstates: [arm_home, arm_away, arm_elsewhere]"
        ).content else {
            Issue.record("not an alarm panel")
            return
        }
        #expect(alarm.entity == "alarm_control_panel.home")
        #expect(alarm.states == [.armHome, .armAway, .unknown])

        guard case let .iframe(iframe) = try HADashboardParser.card(
            yaml: "type: iframe\nurl: https://www.home-assistant.io\naspect_ratio: 50%\nhide_background: true"
        ).content else {
            Issue.record("not an iframe")
            return
        }
        #expect(iframe.url == "https://www.home-assistant.io")
        #expect(iframe.aspectRatio == "50%")
        #expect(iframe.hidesBackground == true)

        guard case let .calendar(calendar) = try HADashboardParser.card(
            yaml: "type: calendar\nentities: [calendar.home, calendar.work]\ninitial_view: listWeek"
        ).content else {
            Issue.record("not a calendar")
            return
        }
        #expect(calendar.entities == ["calendar.home", "calendar.work"])
        #expect(calendar.initialView == .listWeek)

        guard case let .todoList(todo) = try HADashboardParser.card(yaml: """
        type: todo-list
        entity: todo.shopping
        hide_completed: true
        due_date_period:
          calendar:
            period: week
            offset: 1
        """).content else {
            Issue.record("not a to-do list")
            return
        }
        #expect(todo.entity == "todo.shopping")
        #expect(todo.hidesCompleted == true)
        #expect(todo.dueDatePeriod?.period == "week")
        #expect(todo.dueDatePeriod?.offset == 1)

        guard case let .error(error) = try HADashboardParser.card(
            yaml: "type: error\nerror: No card type configured\nseverity: warning"
        ).content else {
            Issue.record("not an error card")
            return
        }
        #expect(error.error == "No card type configured")
        #expect(error.severity == .warning)
    }

    @Test func theOlderNamesOfCardsReadAsWhatReplacedThem() {
        #expect(caseName(HADashboardParser.card(from: ["type": "entity-button"]).content) == "button")
        #expect(caseName(HADashboardParser.card(from: ["type": "shopping-list"]).content) == "todoList")
    }

    @Test func aCardThatCannotDoWithoutItsEntityIsUnknownWithoutIt() {
        for type in ["alarm-panel", "humidifier", "plant-status", "iframe"] {
            #expect(HADashboardParser.card(from: ["type": .string(type)]).content == .unknown)
        }
    }

    @Test func aGaugeAndASensorReadTheirColourAndLimits() throws {
        guard case let .gauge(gauge) = try HADashboardParser.card(yaml: """
        type: gauge
        entity: sensor.power
        color: orange
        segments:
          - from: 0
            color: green
            label: Low
        """).content else {
            Issue.record("not a gauge")
            return
        }
        #expect(gauge.color == "orange")
        #expect(gauge.segments.map(\.label) == ["Low"])
        guard case let .sensor(sensor) = try HADashboardParser.card(
            yaml: "type: sensor\nentity: sensor.power\nlimits:\n  min: 0\n  max: 3000"
        ).content else {
            Issue.record("not a sensor card")
            return
        }
        #expect(sensor.limits?.min == 0)
        #expect(sensor.limits?.max == 3000)
    }

    @Test func aPictureGlanceCanOpenDetailsInPlaceOfSwitching() throws {
        let forces: (String) throws -> Bool? = { options in
            let card = try HADashboardParser.card(yaml: "type: picture-glance\nentities: [light.lamp]\n\(options)")
            guard case let .pictureGlance(glance) = card.content else { return nil }
            return glance.forcesDialog
        }
        #expect(try forces("") == false)
        #expect(try forces("force_dialog: true") == true)
    }

    @Test func aLogbookKeepsWhatItIsAimedAt() throws {
        let card = try HADashboardParser.card(yaml: """
        type: logbook
        target:
          area_id: kitchen
          entity_id: light.lamp
        """)
        guard case let .logbook(logbook) = card.content else {
            Issue.record("not a logbook card")
            return
        }
        #expect(logbook.entities == ["light.lamp"])
        #expect(logbook.target?.raw["area_id"]?.stringValue == "kitchen")
        let older = try HADashboardParser.card(yaml: "type: logbook\nentities: [light.lamp]")
        guard case let .logbook(list) = older.content else {
            Issue.record("not a logbook card")
            return
        }
        #expect(list.target == nil)
        #expect(list.entities == ["light.lamp"])
    }
}
