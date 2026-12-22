import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The fields of the triggers', conditions' and actions' forms that take what a machine reads as
/// typed (an event's type, a topic, an id, a time pattern, a variable's name) say so, so that the
/// keyboard neither capitalises nor corrects them; the ones that take prose do not.
struct AutomationIdentifierFieldsTests {
    private func text(
        _ kind: AutomationElementKind,
        _ value: HADashboardValue,
        _ name: String
    ) throws -> HADashboardTextSelector {
        let fields = AutomationElementForm.fields(for: AutomationElement(kind: kind, value: value))
        let field = try #require(fields.first { $0.name == name })
        guard case let .selector(.text(text)) = field.kind else {
            Issue.record("\(name) is not a text field")
            return HADashboardTextSelector()
        }
        return text
    }

    @Test(arguments: [
        ("time_pattern", "hours"), ("time_pattern", "minutes"), ("time_pattern", "seconds"),
        ("event", "event_type"), ("webhook", "webhook_id"), ("mqtt", "topic"), ("mqtt", "payload"),
        ("geo_location", "source"), ("tag", "tag_id"), ("persistent_notification", "notification_id"),
    ])
    func aTriggersIdentifierIsTakenAsTyped(type: String, field: String) throws {
        #expect(try text(.trigger, ["trigger": .string(type)], field).autocomplete == "off")
    }

    @Test func anActionsIdentifiersAreTakenAsTypedAndItsProseIsNot() throws {
        #expect(try text(.action, ["event": ""], "event").autocomplete == "off")
        #expect(try text(.action, ["stop": ""], "response_variable").autocomplete == "off")
        // Why a sequence stops is a sentence.
        #expect(try text(.action, ["stop": ""], "stop").autocomplete == nil)
        guard case let .text(selector) = AutomationElementForm.identifierSelector else {
            Issue.record("the identifier selector is a text selector")
            return
        }
        #expect(selector.autocomplete == "off")
        #expect(!selector.isMultiline)
    }
}
