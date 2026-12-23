import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

@MainActor
@Suite("Editing a configuration as a form or as YAML")
struct DashboardConfigEditorModelTests {
    private let tile: HADashboardValue = ["type": "tile", "entity": "light.ceiling", "future": ["a": .null]]

    @Test func aCardOpensInItsForm() {
        let model = DashboardConfigEditorModel(kind: .card, value: tile, context: ServerFixtures.context())
        #expect(!model.isYAML)
        #expect(model.canToggle(tile))
    }

    @Test func aCardWithoutAFormOpensAsYAMLAndSaysWhy() {
        let card: HADashboardValue = ["type": "custom:mushroom-card", "entity": "light.ceiling"]
        let model = DashboardConfigEditorModel(kind: .card, value: card, context: ServerFixtures.context())
        #expect(model.isYAML)
        #expect(!model.canToggle(card))
        #expect(model.form(for: card).problem == DashboardConfigFormProblem(.noEditor(type: "custom:mushroom-card")))
    }

    @Test func goingThereAndBackLosesNothing() throws {
        let model = DashboardConfigEditorModel(kind: .card, value: tile, context: ServerFixtures.context())
        model.toggle(tile)
        #expect(model.isYAML)
        let written = try #require(model.edit(yaml: model.yaml))
        #expect(written == tile)
        model.valueChanged(written)
        model.toggle(written)
        #expect(!model.isYAML)
        let changed = model.applying(
            ["name": "Lamp"].merging(try model.form(for: written).get().data) { new, _ in new },
            to: written
        )
        #expect(changed["future"] == ["a": .null])
        #expect(changed["name"] == "Lamp")
    }

    @Test func textThatSaysNoCardCannotBeUsed() {
        let model = DashboardConfigEditorModel(kind: .card, value: tile, context: ServerFixtures.context())
        model.toggle(tile)
        #expect(model.edit(yaml: "type: [") == nil)
        #expect(model.yamlProblem == .invalid)
        #expect(!model.canToggle(tile))
        #expect(model.edit(yaml: "entity: light.ceiling") == nil)
        #expect(model.yamlProblem == .missingType)
        #expect(model.edit(yaml: "type: tile") == ["type": "tile"])
        #expect(model.yamlProblem == nil)
    }

    @Test func whatIsTypedKeepsItsSpelling() {
        let model = DashboardConfigEditorModel(kind: .card, value: tile, context: ServerFixtures.context())
        model.toggle(tile)
        let text = "type:   tile  # mine"
        if let value = model.edit(yaml: text) {
            model.valueChanged(value)
        }
        #expect(model.yaml == text)
    }

    @Test func anotherCardWithoutAFormGoesToYAML() {
        let model = DashboardConfigEditorModel(kind: .card, value: tile, context: ServerFixtures.context())
        model.valueChanged(["type": "tile", "entity": ["not": "text"]])
        #expect(model.isYAML)
        #expect(model.yaml.contains("not: text"))
    }

    @Test func aBareEntityStaysOneUntilMoreIsSaid() throws {
        let row: HADashboardValue = "light.ceiling"
        let model = DashboardConfigEditorModel(kind: .row, value: row, context: ServerFixtures.context())
        var data = try model.form(for: row).get().data
        #expect(model.applying(data, to: row) == row)
        data["entity"] = "climate.living_room"
        #expect(model.applying(data, to: row) == "climate.living_room")
        data["name"] = "Room"
        #expect(model.applying(data, to: row) == ["entity": "climate.living_room", "name": "Room"])
    }
}

private extension Result where Failure == DashboardConfigFormProblem {
    var problem: Failure? {
        guard case let .failure(problem) = self else {
            return nil
        }
        return problem
    }
}
