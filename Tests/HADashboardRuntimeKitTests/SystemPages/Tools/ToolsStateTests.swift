import Foundation
import HADashboardRuntimeKit
import Testing

/// The states tool's rules, against `tools-state-filter.ts`, `tools-state-query-params.ts` and
/// `tools-state-sidebar.ts`.
@Suite
struct ToolsStateTests {
    // MARK: Search (`searchIds`)

    @Test
    func everyWordHasToBeFoundSomewhere() {
        let parts = ["light.ceiling", "Ceiling light", "light", "on", "brightness", "180"]
        #expect(ToolsStateSearch("ceiling on").matches(parts: parts))
        #expect(ToolsStateSearch("CEILING 180").matches(parts: parts))
        #expect(!ToolsStateSearch("ceiling off").matches(parts: parts))
        #expect(ToolsStateSearch("").isEmpty)
        #expect(ToolsStateSearch("   ").matches(parts: parts))
    }

    @Test
    func accentsAndCaseAreIgnored() {
        #expect(ToolsStateSearch("kuche").matches(parts: ["light.kuche", "Küche"]))
        #expect(ToolsStateSearch("KÜCHE").matches(parts: ["Kuche"]))
    }

    @Test
    func aStarMatchesAnythingWithinOnePart() {
        let parts = ["sensor.living_room_temperature", "21.5"]
        #expect(ToolsStateSearch("sensor.*temperature").matches(parts: parts))
        // Not across two parts: each is a line of its own.
        #expect(!ToolsStateSearch("temperature*21").matches(parts: parts))
    }

    // MARK: Attribute filter (`attributeFilterFunc`)

    @Test
    func aTextMatchesAnAttributesNameOrValue() {
        let attributes: [String: HADashboardValue] = ["friendly_name": "Ceiling", "brightness": 180, "hs": [1, 2]]
        #expect(ToolsStateAttributeFilter("bright").matches(attributes: attributes))
        #expect(ToolsStateAttributeFilter("ceiling").matches(attributes: attributes))
        #expect(ToolsStateAttributeFilter("180").matches(attributes: attributes))
        #expect(ToolsStateAttributeFilter("[1,2]").matches(attributes: attributes))
        #expect(!ToolsStateAttributeFilter("volume").matches(attributes: attributes))
    }

    @Test
    func nameAndValueAreMatchedTogether() {
        let attributes: [String: HADashboardValue] = ["friendly_name": "Ceiling", "brightness": 180]
        #expect(ToolsStateAttributeFilter("brightness: 180").matches(attributes: attributes))
        #expect(ToolsStateAttributeFilter("bright*:1*0").matches(attributes: attributes))
        #expect(!ToolsStateAttributeFilter("brightness:ceiling").matches(attributes: attributes))
        // The value is matched as JSON writes it: a string in quotes.
        #expect(ToolsStateAttributeFilter("friendly_name:\"Ceiling\"").matches(attributes: attributes))
    }

    // MARK: Links (`toolsStateViewFromUrl`, `toolsStateParamsFromView`)

    @Test
    func sidebarViewsAreTheFrontends() {
        #expect(ToolsStateSidebarView.allCases.map(\.rawValue) == ["details", "set_state", "unknown"])
        #expect(ToolsStateSidebarView(rawValue: "set_state") == .setState)
        #expect(ToolsStateSidebarView(rawValue: "anything") == .unknown)
    }

    @Test
    func aLinkSaysWhatToShow() {
        let link = ToolsStateLink(
            query: SystemPagesQuery("search=ceiling&attribute=brightness%3A1*&open=light.ceiling")
        )
        #expect(link == ToolsStateLink(search: "ceiling", attribute: "brightness:1*", open: "light.ceiling"))
        let setState = ToolsStateLink(query: SystemPagesQuery("open=light.ceiling&view=set_state"))
        #expect(setState.view == .setState)
        // Set state without an entity is nothing.
        #expect(ToolsStateLink(query: SystemPagesQuery("view=set_state")).view == .details)
        #expect(ToolsStateLink(query: SystemPagesQuery()) == ToolsStateLink())
    }

    @Test
    func aLinkIsWrittenBack() {
        let link = ToolsStateLink(search: "ceiling", open: "light.ceiling", view: .setState)
        #expect(link.query.string == "search=ceiling&open=light.ceiling&view=set_state")
        #expect(ToolsStateLink(search: "a", view: .setState).query.string == "search=a")
        #expect(ToolsStateLink().query.isEmpty)
    }

    @Test
    func historyIsFromAnHourBefore() {
        let date = Date(timeIntervalSince1970: 1_797_930_000) // 2026-12-22T09:00:00Z
        #expect(ToolsDate.iso(date) == "2026-12-22T09:00:00.000Z")
        #expect(ToolsStateHistory.address(entityId: "light.ceiling", since: date)
            == "/history?entity_id=light.ceiling&start_date=2026-12-22T08%3A00%3A00.000Z")
    }

    // MARK: Set state (`tools-state-sidebar`)

    @Test
    func attributesAreAMappingOrNothing() {
        var draft = ToolsSetStateDraft(entityId: "light.ceiling", state: "on", attributesYAML: "brightness: 180")
        #expect(draft.attributes == ["brightness": 180])
        #expect(draft.isValid)
        draft.attributesYAML = "  \n"
        #expect(draft.attributes == [:])
        draft.attributesYAML = "- a\n- b"
        #expect(draft.attributes == nil)
        #expect(!draft.isValid)
        #expect(draft.request == nil)
        draft.attributesYAML = "brightness: [1"
        #expect(!draft.isValid)
    }

    @Test
    func settingAStatePostsItWithItsAttributes() {
        let draft = ToolsSetStateDraft(
            entityId: "light.ceiling",
            state: "on",
            attributesYAML: "brightness: 180\nfriendly_name: Ceiling"
        )
        let call = draft.request?.call
        // `callApi("POST", "states/<entity_id>", {state, attributes})`
        #expect(call?.transport == .rest(method: .post, path: "/api/states/light.ceiling"))
        #expect(call?.fields == ["state": "on", "attributes": ["brightness": 180, "friendly_name": "Ceiling"]])
        #expect(call?.changesServer == true)
        #expect(call?.isDestructive == false)
        #expect(call?.key == "POST /api/states/light.ceiling")
    }
}
