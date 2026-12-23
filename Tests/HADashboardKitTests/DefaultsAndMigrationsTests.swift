import HADashboardKit
import Testing

/// A missing option takes the frontend's default, and the spellings the frontend has since
/// replaced are read into the current ones.
struct DefaultsAndMigrationsTests {
    // MARK: - Views

    @Test func aViewWithNoTypeTakesTheLayoutOfWhatItHas() {
        #expect(HADashboardParser.view(from: [:]).type == .sections)
        #expect(HADashboardParser.view(from: ["sections": []]).type == .sections)
        #expect(HADashboardParser.view(from: ["cards": []]).type == .masonry)
        #expect(HADashboardParser.view(from: ["cards": [], "sections": []]).type == .sections)
        #expect(HADashboardParser.view(from: ["type": "custom:grid-layout"]).type == .unknown)
        #expect(HADashboardParser.view(from: ["panel": true]).type == .panel)
        #expect(HADashboardParser.view(from: ["type": "sections"]).type == .sections)
        #expect(HADashboardParser.view(from: ["type": "sidebar"]).type == .sidebar)
    }

    @Test func aViewTakesTheFrontendsDefaults() {
        let view = HADashboardParser.view(from: [:])
        #expect(view.maxColumns == HADashboardView.defaultMaxColumns)
        #expect(view.maxColumns == 4)
        #expect(!view.isSubview)
        #expect(view.title == nil)
        #expect(view.strategy == nil)
    }

    @Test func aViewIsNamedByItsPathOrItsIndex() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: """
        views:
          - title: First
          - title: Second
            path: second
        """)
        #expect(dashboard.views.map(\.id) == ["0", "second"])
        #expect(dashboard.view(atPath: "second")?.title == "Second")
        #expect(dashboard.view(atPath: "0")?.title == "First")
        #expect(dashboard.view(atPath: "1")?.title == "Second")
        #expect(dashboard.view(atPath: "missing") == nil)
        #expect(dashboard.view(atPath: "7") == nil)
    }

    // MARK: - Sections

    @Test func aSectionTakesTheFrontendsDefaults() {
        let view = HADashboardParser.view(from: ["sections": [["cards": []], ["column_span": 0], ["column_span": 3]]])
        #expect(view.sections.map(\.type) == ["grid", "grid", "grid"])
        #expect(view.sections.map(\.columnSpan) == [1, 1, 3])
        #expect(view.sections.allSatisfy { !$0.isDisabled })
    }

    @Test func aSectionTitleBecomesAHeadingCard() {
        let view = HADashboardParser.view(from: [
            "sections": [["title": "Kitchen", "cards": [["type": "tile", "entity": "light.kitchen"]]]],
        ])
        let cards = view.sections[0].cards
        #expect(cards.map(\.type) == ["heading", "tile"])
        guard case let .heading(heading) = cards[0].content else {
            Issue.record("not a heading")
            return
        }
        #expect(heading.heading == "Kitchen")
    }

    // MARK: - Tiles

    @Test func aTileTakesTheFrontendsDefaults() {
        guard case let .tile(tile) = HADashboardParser.card(from: ["type": "tile", "entity": "light.a"]).content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.primary == nil)
        #expect(tile.secondary == nil)
        #expect(!tile.isVertical)
        #expect(!tile.showsEntityPicture)
        #expect(tile.features.isEmpty)
        #expect(tile.featuresPosition == .bottom)
        #expect(tile.tapAction == nil)
    }

    @Test func aTilesOldNameAndStateOptionsBecomePrimaryAndSecondary() throws {
        let named = try HADashboardParser.card(yaml: "type: tile\nentity: light.a\nname: Lamp\nhide_state: true")
        guard case let .tile(tile) = named.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.primary == .text("Lamp"))
        #expect(tile.secondary == .hidden)

        let content = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.a
        state_content:
          - state
          - brightness
        """)
        guard case let .tile(withContent) = content.content, case let .parts(parts) = withContent.secondary else {
            Issue.record("state_content was not read into secondary")
            return
        }
        #expect(parts.count == 2)
    }

    @Test func aTilesCurrentOptionsWinOverTheOldOnes() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.a
        name: Old
        primary: New
        hide_state: true
        secondary: Shown
        """)
        guard case let .tile(tile) = card.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.primary == .text("New"))
        #expect(tile.secondary == .text("Shown"))
    }

    // MARK: - Actions

    @Test func theOldNamesOfPerformActionAreRead() throws {
        let value = try HADashboardValue(yaml: """
        type: button
        tap_action:
          action: call-service
          service: light.turn_on
          service_data:
            brightness: 255
          target:
            entity_id: light.ceiling
        hold_action:
          action: perform-action
          perform_action: light.turn_off
          data:
            transition: 2
        """)
        guard case let .button(button) = HADashboardParser.card(from: value).content else {
            Issue.record("not a button")
            return
        }
        #expect(button.tapAction == .performAction(HADashboardServiceCall(
            domain: "light",
            service: "turn_on",
            target: ["entity_id": "light.ceiling"],
            data: ["brightness": 255]
        )))
    }

    @Test func anActionMissingWhatItNeedsDoesNothing() throws {
        let navigate = try HADashboardParser.card(yaml: "type: tile\nentity: light.a\ntap_action:\n  action: navigate")
        guard case let .tile(tile) = navigate.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.tapAction == HADashboardAction.none)
        #expect(tile.tapAction?.isActionable == false)
    }

    @Test func actionsAreReadIntoTheirCases() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.a
        tap_action:
          action: navigate
          navigation_path: /lovelace/kitchen
          navigation_replace: true
        icon_tap_action:
          action: url
          url_path: https://example.com
        """)
        guard case let .tile(tile) = card.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.tapAction == .navigate(path: "/lovelace/kitchen", replace: true))
        #expect(tile.iconTapAction == .url(path: "https://example.com"))
    }

    // MARK: - Grid options

    @Test func gridOptionsAreReadAsWritten() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.a
        grid_options:
          columns: full
          rows: 2
          min_columns: 6
        """)
        #expect(card.gridOptions.columns == .full)
        #expect(card.gridOptions.rows == .count(2))
        #expect(card.gridOptions.minColumns == 6)
        #expect(card.gridOptions.maxRows == nil)
    }

    @Test func theOldLayoutOptionsAreReadOnTheCurrentGrid() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.a
        layout_options:
          grid_columns: 2
          grid_rows: 3
          grid_min_columns: 1
        """)
        // The grid has three times the columns `layout_options` was written for.
        #expect(card.gridOptions.columns == .count(6))
        #expect(card.gridOptions.rows == .count(3))
        #expect(card.gridOptions.minColumns == 3)
    }

    @Test func aCardWithNoGridOptionsLeavesThemToTheReader() {
        let card = HADashboardParser.card(from: ["type": "tile", "entity": "light.a"])
        #expect(card.gridOptions == HADashboardGridOptions())
        let defaults = HADashboardGridOptions(columns: .count(6), rows: .count(1), minColumns: 6)
        #expect(card.gridOptions.merged(over: defaults) == defaults)
    }

    @Test func writtenGridOptionsWinOverTheReadersDefaults() {
        let written = HADashboardGridOptions(columns: .full)
        let merged = written.merged(over: HADashboardGridOptions(columns: .count(6), rows: .count(1)))
        #expect(merged.columns == .full)
        #expect(merged.rows == .count(1))
    }

    // MARK: - Badges

    @Test func aBareEntityIdIsAnEntityBadge() {
        let view = HADashboardParser.view(from: ["badges": ["sensor.temperature"]])
        guard case let .entity(badge) = view.badges[0].content else {
            Issue.record("not an entity badge")
            return
        }
        #expect(badge.entity == "sensor.temperature")
        #expect(view.badges[0].type == "entity")
        #expect(badge.showsIcon)
        #expect(badge.label == nil)
        #expect(badge.content == nil)
    }

    @Test func anEntityBadgesOldOptionsBecomeLabelAndContent() throws {
        func badge(_ yaml: String) throws -> HADashboardEntityBadge? {
            try HADashboardEntityBadge(value: HADashboardValue(yaml: yaml))
        }
        // Name and state: the name is the label over the state.
        let complete = try badge("entity: sensor.t\nname: Outside\nshow_name: true")
        #expect(complete?.label == .text("Outside"))
        #expect(complete?.content == nil)
        // Name alone: the name is the content.
        let nameOnly = try badge("entity: sensor.t\nname: Outside\nshow_name: true\nshow_state: false")
        #expect(nameOnly?.label == nil)
        #expect(nameOnly?.content == .text("Outside"))
        // Neither: the icon alone.
        let minimal = try badge("entity: sensor.t\ndisplay_type: minimal")
        #expect(minimal?.label == nil)
        #expect(minimal?.content == .hidden)
    }

    // MARK: - Glance

    @Test func aGlanceCardTakesTheFrontendsDefaults() {
        guard case let .glance(glance) = HADashboardParser.card(from: [
            "type": "glance",
            "entities": ["light.a", ["entity": "light.b", "name": "B"], ["name": "No entity"]],
        ]).content else {
            Issue.record("not a glance card")
            return
        }
        #expect(glance.showsName)
        #expect(glance.showsIcon)
        #expect(glance.showsState)
        #expect(glance.columns == nil)
        #expect(glance.entities.map(\.entity) == ["light.a", "light.b"])
    }
}
