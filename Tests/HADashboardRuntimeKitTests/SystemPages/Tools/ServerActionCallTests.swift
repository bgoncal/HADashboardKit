@testable import HADashboardRuntimeKit
import Testing

/// What the actions tool writes and checks before it asks the server to perform an action.
@Suite struct ServerActionCallTests {
    private let turnOn = ServerAction(domain: "light", service: "turn_on", acceptsTarget: true)
    private let notify = ServerAction(domain: "notify", service: "notify", fields: [
        ServerActionField(key: "message", example: "The garage door is open", isRequired: true),
        ServerActionField(key: "title"),
        ServerActionField(key: "data", example: #"{"platform": 1}"#),
    ])

    @Test func anActionStartsWithNothingGivenToIt() {
        let call = ServerActionCall(action: "light.turn_on")
        #expect(call.value == ["action": "light.turn_on", "target": [:], "data": [:]])
        #expect(call.yaml == "action: light.turn_on\ntarget: {}\ndata: {}")
        #expect(ServerActionCall().action.isEmpty)
    }

    @Test func yamlReadsAsACallWhenItIsAMapping() {
        #expect(ServerActionCall(yaml: "action: light.turn_on")?.action == "light.turn_on")
        #expect(ServerActionCall(yaml: "")?.value == [:])
        #expect(ServerActionCall(yaml: "light.turn_on") == nil)
        #expect(ServerActionCall(yaml: "action: [") == nil)
    }

    @Test(arguments: ["light", "light.", ".turn_on"])
    func anActionNeedsADomainAndAName(action: String) {
        let call = ServerActionCall(action: action)
        #expect(call.parts == nil)
        #expect(call.problem(for: nil) == .invalidAction)
    }

    @Test func onlyTheFirstDotSeparatesTheParts() {
        let parts = ServerActionCall(action: "script.a.b").parts
        #expect(parts?.domain == "script")
        #expect(parts?.service == "a.b")
    }

    @Test func nothingIsPerformedWithoutAnAction() {
        #expect(ServerActionCall().problem(for: nil) == .noAction)
        #expect(ServerActionCall(value: [:]).problem(for: nil) == .noAction)
    }

    @Test func aTargetCanBeWrittenInTheDataOrLeftEmpty() {
        func problem(_ value: HADashboardValue) -> ServerActionProblem? {
            ServerActionCall(value: value).problem(for: turnOn)
        }
        #expect(problem(["action": "light.turn_on"]) == .noTarget)
        #expect(problem(["action": "light.turn_on", "data": ["brightness": 3]]) == .noTarget)
        #expect(problem(["action": "light.turn_on", "target": [:]]) == nil)
        #expect(problem(["action": "light.turn_on", "data": ["entity_id": "light.a"]]) == nil)
        #expect(problem(["action": "light.turn_on", "data": ["device_id": "a"]]) == nil)
        #expect(problem(["action": "light.turn_on", "data": ["area_id": "a"]]) == nil)
    }

    @Test func requiredFieldsHaveToBeWrittenUnlessTheDataIsATemplate() {
        func problem(_ value: HADashboardValue) -> ServerActionProblem? {
            ServerActionCall(value: value).problem(for: notify)
        }
        #expect(problem(["action": "notify.notify"]) == .missingField("message"))
        #expect(problem(["action": "notify.notify", "data": ["title": "A"]]) == .missingField("message"))
        #expect(problem(["action": "notify.notify", "data": ["message": "A"]]) == nil)
        #expect(problem(["action": "notify.notify", "data": "{{ data }}"]) == nil)
        #expect(problem(["action": "notify.notify", "data": "text"]) == .missingField("message"))
    }

    @Test func anActionTheServerDoesNotDescribeIsLeftToIt() {
        #expect(ServerActionCall(action: "custom.thing").problem(for: nil) == nil)
    }

    @Test func templatesOutsideTheDataAndTheTargetNeedYAML() {
        #expect(ServerActionCall(value: ["action": "{{ action }}"]).needsYAML)
        #expect(ServerActionCall(value: ["action": "a.b", "extra": [["deep": "{% if a %}"]]]).needsYAML)
        #expect(!ServerActionCall(value: [
            "action": "a.b", "data": ["a": "{{ a }}"], "target": "{# a #}", "enabled": true,
        ]).needsYAML)
    }

    @Test func theExamplesReplaceTheData() {
        var call = ServerActionCall(value: ["action": "notify.notify", "data": ["title": "A"]])
        call.fillExamples(of: notify)
        #expect(call.data == ["message": "The garage door is open", "data": ["platform": 1]])
        #expect(call.action == "notify.notify")
    }

    @Test func theAnswerIsCopiedAsAVariable() {
        #expect(ServerActionCall(action: "a.b").template(settingTo: ["a": 1])
            == #"{% set action_response = {"a":1} %}"#)
        let named = ServerActionCall(value: ["action": "a.b", "response_variable": "mine"])
        #expect(named.template(settingTo: [1]) == "{% set mine = [1] %}")
    }

    @Test func fieldsSayWhetherTheyHaveAControlAndKeepTheirExample() {
        let actions = ServerAction.actions(in: ["light": ["turn_on": ["fields": [
            "brightness": ["selector": ["number": [:]], "example": 47],
            "effects": ["example": ["a", "b"]],
        ]]]])
        let fields = actions.first?.fields ?? []
        #expect(fields.map(\.key) == ["brightness", "effects"])
        #expect(fields.map(\.hasSelector) == [true, false])
        #expect(fields.map(\.example) == ["47", #"["a","b"]"#])
    }

    @Test func templatesAreSentAsTheDataAndTheTarget() {
        let request = SystemServerRequest.performAction(
            domain: "light", service: "turn_on", data: "{{ data }}", target: "{{ target }}", returnsResponse: false
        )
        let text = ToolsJSON.string(request.data)
        #expect(text.contains("{{ data }}"))
        #expect(text.contains("{{ target }}"))
    }
}
