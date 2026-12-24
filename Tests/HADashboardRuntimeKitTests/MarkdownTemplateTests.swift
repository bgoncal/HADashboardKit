import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The markdown card's template, which the server renders as the frontend's `hui-markdown-card`
/// asks it to.
@MainActor
struct MarkdownTemplateTests {
    private let config: HADashboardValue = [
        "type": "markdown",
        "title": "Greeting",
        "content": "Good {{ 'morning' if now().hour < 12 else 'evening' }}, {{ user }}",
        "entity_id": ["sun.sun", "person.bruno"],
    ]

    @Test func theRequestIsWhatTheFrontendSubscribesWith() {
        let request = HADashboardMarkdownCard(value: config).templateRequest(config: config, userName: "Bruno")

        #expect(request == DashboardTemplateRequest(
            template: "Good {{ 'morning' if now().hour < 12 else 'evening' }}, {{ user }}",
            variables: ["config": config, "user": "Bruno"],
            entityIds: ["sun.sun", "person.bruno"],
            strict: true,
            reportsErrors: false
        ))
        #expect(request.data == [
            "template": "Good {{ 'morning' if now().hour < 12 else 'evening' }}, {{ user }}",
            "variables": ["config": config, "user": "Bruno"],
            "entity_ids": ["sun.sun", "person.bruno"],
            "strict": true,
            "report_errors": false,
        ])
    }

    @Test func aCardWithoutEntitiesOrUserSendsNoneAndAnEmptyName() {
        let config: HADashboardValue = ["type": "markdown", "content": "Hi {{ user }}"]
        let request = HADashboardMarkdownCard(value: config).templateRequest(config: config, userName: nil)

        #expect(request.data == [
            "template": "Hi {{ user }}",
            "variables": ["config": config, "user": ""],
            "strict": true,
            "report_errors": false,
        ])
    }

    @Test func aTemplateIsToldFromTextThatRendersToItself() {
        let template = HADashboardMarkdownCard(value: ["content": "Hi {{ user }}"])
        let statement = HADashboardMarkdownCard(value: ["content": "{% if true %}Yes{% endif %}"])
        let comment = HADashboardMarkdownCard(value: ["content": "Text {# note #}"])
        let text = HADashboardMarkdownCard(value: ["content": "Some **bold** {words}"])

        #expect([template, statement, comment, text].map(\.hasTemplate) == [true, true, true, false])
        #expect(template.unrenderedContent(userName: "Bruno") == "Hi Bruno")
        #expect(template.unrenderedContent(userName: nil) == "Hi ")
        #expect(template.pendingContent(userName: "Bruno") == "")
        #expect(text.pendingContent(userName: "Bruno") == "Some **bold** {words}")
    }

    @Test func onlyShowEmptyFalseHidesACardThatRenderedToNothing() {
        let hiding = HADashboardMarkdownCard(value: ["content": "{{ '' }}", "show_empty": false])
        let showing = HADashboardMarkdownCard(value: ["content": "{{ '' }}"])

        #expect(hiding.isHidden(rendered: ""))
        #expect(!hiding.isHidden(rendered: nil))
        #expect(!hiding.isHidden(rendered: "Text"))
        #expect(!showing.isHidden(rendered: ""))
    }

    @Test func aMessageIsReadAsTheServerSendsIt() {
        let listeners: HADashboardValue = ["all": false, "domains": [], "entities": ["sun.sun"], "time": true]
        #expect(
            DashboardTemplateResult(value: ["result": "Good morning", "listeners": listeners]) ==
                .rendered("Good morning")
        )
        // The server parses what a template renders to.
        #expect(DashboardTemplateResult(value: ["result": 42, "listeners": listeners]) == .rendered("42", type: .number))
        #expect(DashboardTemplateResult(value: ["result": 2.5]) == .rendered("2.5", type: .number))
        #expect(DashboardTemplateResult(value: ["result": true]) == .rendered("true", type: .boolean))
        #expect(DashboardTemplateResult(value: .object(["result": .null])) == .rendered("", type: .unknown))
        #expect(DashboardTemplateResult(value: ["listeners": listeners]) == .rendered("", type: .unknown))
        #expect(DashboardTemplateResult(value: ["result": [1, "a"]]) == .rendered("[1,\"a\"]", type: .list))
        #expect(DashboardTemplateResult(value: ["result": ["a": 1]]) == .rendered("{\"a\":1}", type: .dict))
        #expect(
            DashboardTemplateResult(value: ["error": "UndefinedError: 'x' is undefined", "level": "ERROR"]) ==
                .error(DashboardTemplateError(message: "UndefinedError: 'x' is undefined", level: .error))
        )
        #expect(
            DashboardTemplateResult(value: ["error": "Deprecated", "level": "WARNING"]) ==
                .error(DashboardTemplateError(message: "Deprecated", level: .warning))
        )
        #expect(
            DashboardTemplateResult(value: ["error": "Odd", "level": "CRITICAL"]) ==
                .error(DashboardTemplateError(message: "Odd", level: .unknown))
        )
        #expect(DashboardTemplateResult(value: ["other": "field"]) == nil)
        #expect(DashboardTemplateResult(value: "text") == nil)
    }

    @Test func theLatestErrorIsSaidOrAWarningWhileThereIsNone() {
        let error = DashboardTemplateError(message: "Broken", level: .error)
        let otherError = DashboardTemplateError(message: "Still broken", level: .error)
        let warning = DashboardTemplateError(message: "Careful", level: .warning)
        let otherWarning = DashboardTemplateError(message: "Careful again", level: .warning)
        var state = DashboardTemplateState()

        state.apply(.error(warning))
        #expect(state == DashboardTemplateState(error: warning))
        state.apply(.error(otherWarning))
        #expect(state.error == otherWarning)
        state.apply(.error(error))
        #expect(state.error == error)
        state.apply(.error(warning))
        #expect(state.error == error)
        state.apply(.error(otherError))
        state.apply(.rendered("Text"))
        #expect(state.rendered == "Text")
        #expect(state.type == .string)
        #expect(state.error == otherError)
        state.apply(.rendered("4", type: .number))
        #expect(state.type == .number)
    }

    @Test func resultTypesAreNamedAsTheTemplateEditorNamesThem() {
        #expect(DashboardTemplateResultType.allCases.map(\.rawValue) == [
            "string", "number", "boolean", "list", "dict", "unknown",
        ])
    }

    @Test func errorLevelsAreNamedAsTheServerNamesThem() {
        #expect(DashboardTemplateErrorLevel.allCases.map(\.rawValue) == ["ERROR", "WARNING", "unknown"])
        #expect(DashboardTemplateErrorLevel(value: nil) == .unknown)
        #expect(DashboardTemplateErrorLevel.allCases.filter(\.isWarning) == [.warning])
    }

    @Test func theCacheKeyIsTheRequestWhateverTheOrderOfItsVariables() {
        let card = HADashboardMarkdownCard(value: config)
        let request = card.templateRequest(config: config, userName: "Bruno")
        let reordered = DashboardTemplateRequest(
            template: request.template,
            variables: ["user": "Bruno", "config": config],
            entityIds: request.entityIds,
            strict: true
        )

        #expect(request.cacheKey == reordered.cacheKey)
        #expect(request.cacheKey != card.templateRequest(config: config, userName: "Anna").cacheKey)
    }

    @Test func withoutAServerATemplateFinishesUnrendered() async {
        let context = DashboardContext()
        var results: [DashboardTemplateResult] = []
        for await result in context.renderTemplate(DashboardTemplateRequest(template: "{{ user }}")) {
            results.append(result)
        }
        #expect(results.isEmpty)
    }
}
