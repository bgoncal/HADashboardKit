import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// What the cards draw from and act through: the requests their controls make, what visibility
/// conditions are checked against, and what the context reads out of the home.
@MainActor
struct DashboardContextTests {
    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) throws -> HAEntity {
        try #require(Fixtures.entity(entityId, state, attributes))
    }

    private func context(
        hass: HomeAssistantSnapshot = HomeAssistantSnapshot(),
        entities: [HAEntity] = []
    ) -> (DashboardContext, () -> [DashboardActionRequest]) {
        let context = DashboardContext(hass: hass, states: DashboardStateStore(entities: entities))
        var requests: [DashboardActionRequest] = []
        context.perform = { requests.append($0) }
        return (context, { requests })
    }

    // MARK: - Actions

    @Test func aConfiguredActionBecomesWhatIsAskedOfTheHost() {
        let (context, requests) = context()
        let call = HADashboardServiceCall(domain: "scene", service: "turn_on", target: ["entity_id": "scene.movie"])

        context.run(nil)
        context.run(HADashboardAction.none)
        context.run(nil, entityId: "light.a", fallback: .moreInfo(entityId: nil))
        context.run(.moreInfo(entityId: "light.b"), entityId: "light.a")
        // About "this entity" on a card with none: nothing to open or toggle.
        context.run(.moreInfo(entityId: nil))
        context.run(.toggle)
        context.run(.toggle, entityId: "light.a")
        context.run(.url(path: "https://example.com"))
        context.run(.performAction(call))
        context.run(.assist(pipelineId: nil, startListening: false))
        context.run(.fireDomEvent(["browser_mod": ["service": "popup"]]))
        context.run(.unknown("teleport"))

        #expect(requests() == [
            .moreInfo(entityId: "light.a"),
            .moreInfo(entityId: "light.b"),
            .toggle(entityId: "light.a"),
            .openURL("https://example.com"),
            .performAction(call),
            .assist,
            .homePanel(["browser_mod": ["service": "popup"]]),
            .unsupported(action: "teleport"),
        ])
    }

    @Test func whereADoubleTapDoesSomethingATapWaitsForASecond() async throws {
        let (context, requests) = context()
        let wait = DashboardContext.doubleTapInterval * 3

        // One tap: the tap's action, once the wait is over.
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        #expect(requests().isEmpty)
        try await Task.sleep(for: wait)
        #expect(requests() == [.toggle(entityId: "light.a")])

        // Two: the double tap's action instead.
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        try await Task.sleep(for: wait)
        #expect(requests() == [.toggle(entityId: "light.a"), .moreInfo(entityId: "light.a")])

        // A double tap that does nothing does not hold the tap back.
        context.run(.toggle, entityId: "light.b", doubleTap: HADashboardAction.none)
        #expect(requests().last == .toggle(entityId: "light.b"))
    }

    @Test func aTapThatWaitsForASecondIsFeltAtOnceAndNotAgainWhenItRuns() async throws {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let wait = DashboardContext.doubleTapInterval * 3

        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        // Felt under the finger, before the action has run.
        #expect(felt == [.tap])
        #expect(requests().isEmpty)

        try await Task.sleep(for: wait)
        #expect(requests() == [.toggle(entityId: "light.a")])
        #expect(felt == [.tap])
    }

    @Test func twoTapsAreFeltOnceWhicheverActionRuns() async throws {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let wait = DashboardContext.doubleTapInterval * 3

        // The first tap was felt: the double tap's action, though one that is felt, is not again.
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        context.run(.toggle, entityId: "light.a", doubleTap: .moreInfo(entityId: nil))
        #expect(felt == [.tap])
        try await Task.sleep(for: wait)
        #expect(requests() == [.moreInfo(entityId: "light.a")])
        #expect(felt == [.tap])
    }

    @Test func aWaitingTapThatIsNotFeltLeavesTheFeelingToTheActionThatRuns() async throws {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let wait = DashboardContext.doubleTapInterval * 3
        let url = HADashboardAction.url(path: "https://example.com")

        // A tap that leaves the app is not felt, at once or later.
        context.run(url, entityId: "light.a", doubleTap: .toggle)
        #expect(felt.isEmpty)
        try await Task.sleep(for: wait)
        #expect(requests() == [.openURL("https://example.com")])
        #expect(felt.isEmpty)

        // Its double tap acts, and is felt when it does.
        context.run(url, entityId: "light.a", doubleTap: .toggle)
        context.run(url, entityId: "light.a", doubleTap: .toggle)
        #expect(felt == [.tap])
        #expect(requests().last == .toggle(entityId: "light.a"))

        // The card type's default action is the one a tap with none configured is felt for.
        context.run(nil, entityId: "light.b", fallback: .moreInfo(entityId: nil), doubleTap: .toggle)
        #expect(felt == [.tap, .tap])
        try await Task.sleep(for: wait)
        #expect(requests().last == .moreInfo(entityId: "light.b"))
        #expect(felt == [.tap, .tap])
    }

    @Test func aWaitingTapThatAsksFirstIsFeltAsAWarningOnce() async throws {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let call = HADashboardServiceCall(domain: "scene", service: "turn_on")
        let asked = HADashboardAction.confirmed(.performAction(call), HADashboardActionConfirmation(text: "Sure?"))

        context.run(asked, doubleTap: .toggle)
        #expect(felt == [.warning])
        try await Task.sleep(for: DashboardContext.doubleTapInterval * 3)
        #expect(requests().count == 1)
        #expect(felt == [.warning])
    }

    @Test func whatAnActionIsFeltAs() {
        let (context, _) = context()
        let call = HADashboardServiceCall(domain: "scene", service: "turn_on")
        let confirmation = HADashboardActionConfirmation(text: "Sure?")

        #expect(context.feedback(for: .toggle, entityId: "light.a") == .tap)
        #expect(context.feedback(for: .toggle, entityId: nil) == nil)
        #expect(context.feedback(for: .moreInfo(entityId: nil), entityId: "light.a") == .tap)
        #expect(context.feedback(for: .moreInfo(entityId: "light.b"), entityId: nil) == .tap)
        #expect(context.feedback(for: .moreInfo(entityId: nil), entityId: nil) == nil)
        #expect(context.feedback(for: .navigate(path: "/home/areas-kitchen", replace: false), entityId: nil) == .tap)
        #expect(context.feedback(for: .performAction(call), entityId: nil) == .tap)
        #expect(context.feedback(for: .confirmed(.toggle, confirmation), entityId: "light.a") == .warning)
        #expect(context.feedback(for: .none, entityId: "light.a") == nil)
        #expect(context.feedback(for: .url(path: "https://example.com"), entityId: "light.a") == nil)
        #expect(context.feedback(for: .assist(pipelineId: nil, startListening: false), entityId: nil) == nil)
        #expect(context.feedback(for: .fireDomEvent(["a": "b"]), entityId: nil) == nil)
        #expect(context.feedback(for: .unknown("teleport"), entityId: nil) == nil)
    }

    @Test func anActionThatActsIsFeltAndOneThatLeavesTheAppIsNot() {
        let (context, _) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let call = HADashboardServiceCall(domain: "scene", service: "turn_on")

        context.run(.url(path: "https://example.com"))
        // Details with no entity to open them for are not opened, and nothing is felt.
        context.run(.moreInfo(entityId: nil))
        #expect(felt.isEmpty)

        context.run(.toggle, entityId: "light.a")
        context.run(.performAction(call))
        context.run(.confirmed(.performAction(call), HADashboardActionConfirmation(text: "Sure?")))
        #expect(felt == [.tap, .tap, .warning])
        #expect(DashboardFeedback.allCases.map(\.rawValue) == ["tap", "warning", "failure"])
    }

    @Test func aTapThatOpensAnotherPageIsFelt() {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }

        // An area's card opening its area.
        context.run(.navigate(path: "/home/areas-kitchen", replace: false))

        #expect(felt == [.tap])
        #expect(requests() == [.navigate(path: "/home/areas-kitchen", origin: .card)])
    }

    @Test func aTapThatOpensAnEntitysDetailsIsFelt() {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }

        // A tile's default tap, and a card configured to open another entity's details.
        context.run(nil, entityId: "light.a", fallback: .moreInfo(entityId: nil))
        context.run(.moreInfo(entityId: "light.b"), entityId: "light.a")

        #expect(felt == [.tap, .tap])
        #expect(requests() == [.moreInfo(entityId: "light.a"), .moreInfo(entityId: "light.b")])
    }

    @Test func aChangeToATodoListIsSentAndFelt() {
        let (context, requests) = context()
        var felt: [DashboardFeedback] = []
        context.feedback = { felt.append($0) }
        let call = TodoActions.setCompleted(true, uid: "milk", entityId: "todo.shopping")

        context.changeTodoList(call)

        #expect(felt == [.tap])
        #expect(requests() == [.performAction(call)])
    }

    @Test func aCardsOwnControlsCallAnActionOnTheirEntity() {
        let (context, requests) = context()

        context.callService(domain: .light, service: .turnOn, entityId: "light.a")
        context.callService(domain: .light, service: .turnOn, entityId: "light.a", data: ["brightness_pct": 40])
        context.setPower(false, entityId: "switch.plug")
        context.setPower(true, entityIds: ["light.a", "light.b"])

        #expect(requests() == [
            .performAction(HADashboardServiceCall(
                domain: "light",
                service: "turn_on",
                target: ["entity_id": "light.a"]
            )),
            .performAction(HADashboardServiceCall(
                domain: "light",
                service: "turn_on",
                target: ["entity_id": "light.a"],
                data: ["brightness_pct": 40]
            )),
            .performAction(HADashboardServiceCall(
                domain: "homeassistant",
                service: "turn_off",
                target: ["entity_id": ["switch.plug"]]
            )),
            .performAction(HADashboardServiceCall(
                domain: "homeassistant",
                service: "turn_on",
                target: ["entity_id": ["light.a", "light.b"]]
            )),
        ])
    }

    // MARK: - Conditions

    @Test func conditionsAreCheckedAgainstTheStatesAndWhoIsLooking() throws {
        let (context, _) = context(
            hass: HomeAssistantSnapshot(user: DashboardUser(id: "user-1")),
            entities: [
                try entity("light.a", "on", ["brightness": 128, "effect": "rainbow", "nothing": NSNull()]),
            ]
        )
        let now = Date(timeIntervalSince1970: 1000)

        let conditions = context.conditionContext(viewColumns: 3, entityId: "light.a", now: now)

        #expect(conditions.state("light.a") == "on")
        #expect(conditions.state("light.gone") == nil)
        #expect(conditions.attribute("light.a", "effect") == "rainbow")
        #expect(conditions.attribute("light.a", "brightness") == "128")
        #expect(conditions.attribute("light.a", "nothing") == nil)
        #expect(conditions.attribute("light.a", "missing") == nil)
        #expect(conditions.viewColumns == 3)
        #expect(conditions.userId == "user-1")
        #expect(conditions.entityId == "light.a")
        #expect(conditions.now == now)
    }

    @Test func aConditionSeesTheStatesAsTheyWereWhenItWasAsked() throws {
        let (context, _) = context(entities: [try entity("light.a", "on")])
        let conditions = context.conditionContext(viewColumns: nil)

        context.states.update(HACachedStates(entitiesDictionary: ["light.a": try entity("light.a", "off")]))

        #expect(conditions.state("light.a") == "on")
        #expect(context.conditionContext(viewColumns: nil).state("light.a") == "off")
    }

    // MARK: - Reading the home

    @Test func updatesThatCanBeInstalledAreCounted() throws {
        let hass = HomeAssistantSnapshot(
            states: [
                DashboardEntityState(entityId: "update.core", state: "on"),
                DashboardEntityState(entityId: "update.addon", state: "on"),
                DashboardEntityState(entityId: "update.hidden", state: "on"),
                DashboardEntityState(entityId: "update.done", state: "off"),
                DashboardEntityState(entityId: "light.a", state: "on"),
            ],
            entities: [DashboardEntityRegistryEntry(entityId: "update.hidden", isHidden: true)]
        )
        let (context, _) = context(hass: hass, entities: [
            try entity("update.core", "on", ["supported_features": 1]),
            // An update that cannot be installed from here is not one to count.
            try entity("update.addon", "on", ["supported_features": 4]),
            try entity("update.hidden", "on", ["supported_features": 1]),
            try entity("update.done", "off", ["supported_features": 1]),
            try entity("light.a", "on", ["supported_features": 1]),
        ])

        #expect(context.installableUpdateCount == 1)
    }

    @Test func theRegistriesItIsGivenAreTheOnesNamesAreReadFrom() throws {
        let (context, _) = context(entities: [try entity("light.a", "on", ["friendly_name": "Lamp"])])
        #expect(context.entityName("light.a") == "Lamp")
        #expect(context.entityName("light.gone") == "light.gone")

        context.update(
            hass: HomeAssistantSnapshot(entities: [DashboardEntityRegistryEntry(entityId: "light.a", name: "Ceiling")]),
            wording: DashboardWording()
        )

        #expect(context.entityName("light.a") == "Ceiling")
        #expect(context.hass.entities["light.a"]?.name == "Ceiling")
    }
}
