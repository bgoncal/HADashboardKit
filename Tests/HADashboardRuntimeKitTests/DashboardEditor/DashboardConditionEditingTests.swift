import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

@MainActor
@Suite("Editing the conditions of a visibility")
struct DashboardConditionEditingTests {
    private func model(
        _ value: HADashboardValue,
        _ surroundings: [String: HADashboardValue] = [:]
    ) -> DashboardConfigEditorModel {
        DashboardConfigEditorModel(
            kind: .condition, value: value, context: ServerFixtures.context(), surroundings: surroundings
        )
    }

    private func edited(
        _ value: HADashboardValue,
        _ surroundings: [String: HADashboardValue] = [:],
        _ changes: [String: HADashboardValue]
    ) throws -> HADashboardValue {
        let model = model(value, surroundings)
        let data = try model.form(for: value).get().data.merging(changes) { _, new in new }
        return model.applying(data, to: value)
    }

    @Test(arguments: DashboardConditionType.allCases) func everyTypeIsKnown(_ type: DashboardConditionType) {
        #expect(DashboardConditionType(["condition": .string(type.rawValue)]) == type)
        #expect(type.icon.hasPrefix("mdi:"))
    }

    @Test func aConditionWithoutATypeAsksForAState() {
        #expect(DashboardConditionType(["entity": "light.ceiling", "state": "on"]) == .state)
        #expect(DashboardConditionType(["condition": "moon"]) == .unknown)
        #expect(!DashboardConditionType.offered(isFilter: false).contains(.viewColumns))
        #expect(!DashboardConditionType.offered(isFilter: true).contains(.template))
    }

    @Test(arguments: DashboardConditionType.offered(isFilter: false)) func aNewOneHasItsForm(
        _ type: DashboardConditionType
    ) {
        let stub = type.stub(entityId: "light.ceiling")
        let hasForm = (try? model(stub).form(for: stub).get()) != nil
        #expect(hasForm == (type != .device))
    }

    @Test func anUntouchedConditionStaysAsItWasWritten() throws {
        let old: HADashboardValue = ["entity": "light.ceiling", "state": "on", "future": .null]
        #expect(try edited(old, [:], [:]) == old)
    }

    @Test func aStateIsWrittenInTheAutomationsWordsOnceEdited() throws {
        let old: HADashboardValue = ["entity": "light.ceiling", "state": "on", "future": .null]
        #expect(try edited(old, [:], ["state": ["off"]]) == [
            "condition": "state", "entity_id": "light.ceiling", "state": ["off"], "future": .null,
        ])
    }

    @Test func aStateThatIsNotBecomesANot() throws {
        let old: HADashboardValue = ["condition": "state", "state_not": "on", "alias": "Dark"]
        let form = try model(old, ["entity": "light.ceiling"]).form(for: old).get()
        #expect(form.data["alias"] == "Dark")
        #expect(form.data["conditions"] == [
            ["condition": "state", "entity_id": "light.ceiling", "state": "on"],
        ])
    }

    @Test func aFilterNamesNoEntity() throws {
        let filter: [String: HADashboardValue] = ["condition_filter": true]
        #expect(try edited(["state": "home"], filter, ["invert": "true"]) == [
            "condition": "state", "state_not": "home",
        ])
        let named: HADashboardValue = ["condition": "state", "entity": "light.ceiling", "state": "on"]
        #expect(model(named, filter).isYAML)
    }

    @Test func screensAreAMediaQuery() throws {
        #expect(DashboardScreenSize.mediaQuery(for: [.mobile, .tablet, .wide])
            == "(min-width: 0px) and (max-width: 1023px), (min-width: 1280px)")
        for size in DashboardScreenSize.allCases {
            #expect(DashboardScreenSize.sizes(of: DashboardScreenSize.mediaQuery(for: [size])) == [size])
        }
        let mobile: HADashboardValue = [
            "condition": "screen", "media_query": "(min-width: 0px) and (max-width: 767px)",
        ]
        #expect(try model(mobile).form(for: mobile).get().data["breakpoints"] == ["mobile"])
        #expect(try edited(mobile, [:], ["breakpoints": ["wide"]]) == [
            "condition": "screen", "media_query": "(min-width: 1280px)",
        ])
        let own: HADashboardValue = ["condition": "screen", "media_query": "(orientation: landscape)"]
        #expect(model(own).form(for: own).problem == DashboardConfigFormProblem(.unknownMediaQuery))
    }

    @Test func zonesAreNamedByTheirIds() {
        let migrated = DashboardConditionConversion.location(
            ["condition": "location", "locations": ["home", "not_home", "Work", "Café bar"], "future": 1],
            zones: [("zone.home", "Home"), ("zone.work", "Work"), ("zone.office", "Work")],
            taken: ["zone.cafe_bar"]
        )
        #expect(migrated == [
            "condition": "location",
            "target": ["entity_id": ["zone.home", "zone.work", "zone.office", "zone.cafe_bar_2"]],
            "match_mode": "active_zone",
            "away": true,
            "future": 1,
        ])
    }

    @Test func aTimeLosesWhatIsEmptied() throws {
        let time: HADashboardValue = ["condition": "time", "after": "08:00", "weekdays": ["mon"], "future": 1]
        #expect(try edited(time, [:], ["weekdays": []]) == ["condition": "time", "after": "08:00", "future": 1])
    }

    @Test func whatOnlyTheServerKnowsIsUnknown() {
        let context = HADashboardConditionContext(state: { $0 == "light.ceiling" ? "on" : nil })
        let isOn: HADashboardValue = ["condition": "state", "entity": "light.ceiling", "state": "on"]
        let isOff: HADashboardValue = ["condition": "state", "entity": "light.ceiling", "state": "off"]
        let sun: HADashboardValue = ["condition": "sun", "after": "sunset"]
        #expect(DashboardConditionState(isOn, in: context) == .pass)
        #expect(DashboardConditionState(sun, in: context) == .unknown)
        #expect(DashboardConditionState(["condition": "state"], in: context) == .invalid)
        #expect(DashboardConditionState(all: [isOn, sun], in: context) == .unknown)
        #expect(DashboardConditionState(all: [isOff, sun], in: context) == .fail)
        #expect(DashboardConditionState(all: [], in: context) == .pass)
        let either: HADashboardValue = ["condition": "or", "conditions": [isOn, sun]]
        #expect(DashboardConditionState(either, in: context) == .pass)
        #expect(DashboardConditionState(["condition": "and"], in: context) == .invalid)
        #expect(DashboardConditionState(["condition": "time", "after": "8:00", "before": "8:00"], in: context)
            == .invalid)
    }

    @Test func pluralsSayTheirNumber() {
        let words = DashboardFrontendWords(lookup: { _ in nil })
        let text = words.text(
            "condition-editor.condition.location.passive_zones", ["count": "2", "zones": "A and B"]
        )
        #expect(!text.contains("#") && !text.contains("{"))
    }
}
