import HADashboardKit
import Testing

/// Every row of an entities card is in the model, in order, whatever kind it is.
struct RowsTests {
    private static let yaml = """
    type: entities
    title: Mixed
    entities:
      - light.ceiling
      - type: divider
      - type: section
        label: Outside
      - entity: sensor.temperature
        name: Temperature
        icon: mdi:thermometer
      - type: weblink
        url: https://www.home-assistant.io
        name: Home Assistant
        new_tab: true
      - type: text
        name: Note
        text: Hello
      - type: button
        entity: script.restart
        name: Restart
        action_name: Run
        tap_action:
          action: perform-action
          perform_action: homeassistant.restart
      - type: buttons
        entities:
          - light.a
          - entity: light.b
      - type: attribute
        entity: climate.living
        attribute: current_temperature
        suffix: " °C"
      - type: call-service
        name: Old style
        service: light.turn_on
        service_data:
          entity_id: light.ceiling
      - type: conditional
        conditions:
          - condition: state
            entity: light.ceiling
            state: "on"
        row:
          type: custom:fancy-row
          entity: light.ceiling
      - type: cover-entity
        entity: cover.blinds
      - type: cast
        view: 0
      - type: weblink
    """

    private func card() throws -> (HADashboardCard, HADashboardEntitiesCard) {
        let card = try HADashboardParser.card(yaml: Self.yaml)
        guard case let .entities(entities) = card.content else {
            throw HADashboardParserError.notADashboard
        }
        return (card, entities)
    }

    @Test func everyRowIsKeptInOrder() throws {
        let (_, entities) = try card()
        #expect(entities.title == "Mixed")
        #expect(entities.rows.map { caseName($0.content) } == [
            "entity", "divider", "section", "entity", "weblink", "text", "button", "buttons", "attribute",
            "performAction", "conditional", "entity", "unknown", "unknown",
        ])
        #expect(entities.rows.map(\.type) == [
            nil, "divider", "section", nil, "weblink", "text", "button", "buttons", "attribute", "call-service",
            "conditional", "cover-entity", "cast", "weblink",
        ])
        #expect(Set(entities.rows.map(\.id)).count == entities.rows.count)
    }

    @Test func entityRowsAreTheRowsThatAreAnEntitys() throws {
        let (_, entities) = try card()
        #expect(entities.entityRows.map(\.entity) == ["light.ceiling", "sensor.temperature", "cover.blinds"])
        #expect(entities.entityRows[1].name == .text("Temperature"))
        #expect(entities.entityRows[1].icon == "mdi:thermometer")
    }

    @Test func theRowsReadTheirOptions() throws {
        let (_, entities) = try card()
        let rows = entities.rows.map(\.content)
        guard case let .section(label) = rows[2], case let .weblink(link) = rows[4], case let .text(text) = rows[5],
              case let .button(button) = rows[6], case let .buttons(buttons) = rows[7],
              case let .attribute(attribute) = rows[8], case let .performAction(action) = rows[9],
              case let .conditional(conditional) = rows[10] else {
            Issue.record("a row was not read into its case")
            return
        }
        #expect(label == "Outside")
        #expect(link.url == "https://www.home-assistant.io")
        #expect(link.name == "Home Assistant")
        #expect(link.opensInNewTab)
        #expect(!link.isDownload)
        #expect(text.name == "Note")
        #expect(text.text == "Hello")
        #expect(button.entity == "script.restart")
        #expect(button.actionName == "Run")
        #expect(button.tapAction == .performAction(HADashboardServiceCall(domain: "homeassistant", service: "restart")))
        #expect(buttons.map(\.entity) == ["light.a", "light.b"])
        #expect(attribute.entity == "climate.living")
        #expect(attribute.attribute == "current_temperature")
        #expect(attribute.suffix == " °C")
        #expect(action.call == HADashboardServiceCall(
            domain: "light",
            service: "turn_on",
            data: ["entity_id": "light.ceiling"]
        ))
        #expect(conditional.conditions.count == 1)
        #expect(conditional.row.type == "custom:fancy-row")
        #expect(conditional.row.content == .unknown)
    }

    @Test func aRowWithNoModelKeepsItsTypeAndConfiguration() throws {
        let (card, entities) = try card()
        let cast = entities.rows[12]
        #expect(cast.content == .unknown)
        #expect(cast.type == "cast")
        #expect(cast.raw["view"]?.intValue == 0)
        // A weblink with no address cannot be one.
        #expect(entities.rows[13].content == .unknown)
        #expect(card.unknownTypes == ["entities:custom:fancy-row", "entities:cast", "entities:weblink"])
    }

    @Test func aRowThatNamesNothingIsUnknown() {
        guard case let .entities(entities) = HADashboardParser.card(from: [
            "type": "entities",
            "entities": [["name": "No entity"]],
        ]).content else {
            Issue.record("not an entities card")
            return
        }
        #expect(entities.rows.count == 1)
        #expect(entities.rows[0].content == .unknown)
        #expect(entities.entityRows.isEmpty)
    }
}
