@testable import HADashboardRuntimeKit
import HAKit
import Testing

@MainActor
struct DashboardCardPickerTests {
    private let context: DashboardContext
    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    init() {
        context = ServerFixtures.context()
        DashboardGenerator().regenerate(context: context, data: ServerFixtures.data, fallbackLanguage: "en")
    }

    @Test("Every card of the picker has a name and an example that says its type")
    func catalog() {
        let catalog = DashboardCardCatalog(words: words, suggested: ["tile"])
        let stubs = DashboardCardStubs(context: context)
        #expect(catalog.suggested.map(\.name) == ["Tile"])
        #expect(!catalog.core.contains { $0.type == .tile })
        #expect(Set(DashboardCardCatalog.coreTypes).isDisjoint(with: DashboardCardCatalog.energyTypes))
        for entry in catalog.suggested + catalog.core + catalog.energy {
            #expect(words.optional("card.\(entry.id).name") != nil, "\(entry.id)")
            #expect(stubs.card(entry.type)["type"] == .string(entry.id))
        }
        #expect(catalog.matching("horizontal").map(\.id).contains("horizontal-stack"))
        #expect(catalog.matching("no such card").isEmpty)
        #expect(DashboardCardCatalog.name(ofType: "custom:mini-graph", words: words) == "mini-graph")
    }

    @Test("A new card shows an entity the dashboard does not show yet")
    func unusedEntities() throws {
        let lights: (HADashboardValue) -> [String] = { dashboard in
            DashboardCardStubs(context: context, dashboard: dashboard).card(.light)["entity"]?.stringArrayValue ?? []
        }
        let first = lights(.null)
        try #require(!first.isEmpty)
        let other = lights(["views": [["sections": [["cards": [["type": "light", "entity": .string(first[0])]]]]]]])
        #expect(first[0].hasPrefix("light."))
        #expect(other[0].hasPrefix("light."))
        #expect(first != other)
        // The one that cannot be reached is never the example.
        #expect(first != ["light.garden"] && other != ["light.garden"])
        #expect(DashboardCardStubs(context: context).card(.plantStatus)["entity"] == "")
    }

    @Test("What a dashboard shows is found in cards, elements, badges and actions")
    func usedEntities() {
        let ids = DashboardUsedEntities.ids(in: ["views": [[
            "badges": ["sensor.a", ["entity": "sensor.b"]],
            "cards": [
                ["type": "conditional", "card": ["entity": "light.c", "camera_image": "camera.d"]],
                [
                    "entities": ["light.e", ["entity": "light.f"]],
                    "tap_action": ["action": "call-service", "data": ["entity_id": ["light.g", "light.h"]]],
                    "hold_action": ["action": "navigate", "data": ["entity_id": "light.no"]],
                ],
            ],
        ]]])
        #expect(ids == [
            "sensor.a", "sensor.b", "light.c", "camera.d", "light.e", "light.f", "light.g", "light.h",
        ])
    }

    @Test("Cards are suggested for what an entity can do")
    func suggestions() {
        let suggestions = DashboardCardSuggestions(context: context)
        let titles = { (id: String) in suggestions.cards(for: id).map { $0.title(words: words) } }
        #expect(titles("light.ceiling").first == "Tile")
        #expect(titles("light.ceiling").contains("Tile (Light brightness)"))
        #expect(!titles("light.floor_lamp").contains("Tile (Light brightness)"))
        #expect(titles("alarm_control_panel.home").contains("Alarm panel"))
        #expect(titles("sensor.nothing").isEmpty)
        let sensor = suggestions.cards(for: "sensor.living_room_humidity", preferring: ["history-graph"])
        #expect(sensor.first?.config["type"] == "history-graph")
        #expect(sensor.contains { $0.config["type"] == "gauge" })
        #expect(Set(sensor.map(\.id)).count == sensor.count)
    }

    @Test("Entities are listed by floor, area and device")
    func tree() throws {
        let tree = DashboardEntityTree(context: context)
        #expect(tree.home.map(\.name) == ["Ground floor", "First floor", "Other areas"])
        #expect(tree.initiallyExpanded.isEmpty)
        let living = try #require(tree.home[0].children.first { $0.name == "Living room" })
        // Devices first, then the entities that are in the area themselves.
        #expect(living.children.first?.entityId == nil)
        #expect(living.children.contains { $0.entityId == "light.floor_lamp" })
        #expect(living.children.contains { $0.name == "Ceiling" && $0.children.map(\.entityId) == ["light.ceiling"] })
        #expect(!tree.home[0].children.contains { $0.name == "Office" })
        #expect(!tree.unassigned.isEmpty)

        #expect(tree.matching("lamp").contains { $0.id == "light.floor_lamp" })
        #expect(tree.matching("living humidity").map(\.id) == ["sensor.living_room_humidity"])
        #expect(tree.matching("  ").isEmpty)
    }

    @Test("Every badge of the picker has a name and an example, and an entity is suggested its own")
    func badges() {
        let catalog = DashboardBadgeCatalog(words: words)
        let stubs = DashboardCardStubs(context: context)
        #expect(catalog.badges.map(\.name) == ["Alert", "Entity", "Shortcut"])
        for entry in catalog.badges {
            #expect(!entry.description.isEmpty)
            #expect(stubs.badge(entry.type)["type"] == .string(entry.type))
        }
        #expect(catalog.matching("short").map(\.type) == ["shortcut"])
        #expect(DashboardBadgeCatalog.name(ofType: "custom:x", words: words) == "x")

        let titles = { (id: String) in
            DashboardBadgeSuggestions(context: context).badges(for: id).map { $0.title(words: words) }
        }
        #expect(titles("light.ceiling") == ["Entity", "Entity - With name"])
        #expect(titles("alarm_control_panel.home") == ["Entity", "Entity - With name", "Alert"])
        #expect(titles("sensor.nothing").isEmpty)
    }
}
