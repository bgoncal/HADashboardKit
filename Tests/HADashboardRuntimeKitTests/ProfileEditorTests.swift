import Foundation
import HAKit
@testable import HADashboardRuntimeKit
import Testing

/// What a user changes of their own profile, and what of it is sent, as `dialog-edit-profile` does.
struct ProfileEditorTests {
    private let user = ProfileUser(id: "u1", name: "Alex")

    private func entity(_ entityId: String, _ attributes: [String: Any]) throws -> HAEntity {
        try HAEntity(
            entityId: entityId,
            state: "home",
            lastChanged: Date(timeIntervalSince1970: 0),
            lastUpdated: Date(timeIntervalSince1970: 0),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }

    private func person(_ attributes: [String: Any]) throws -> HAEntity {
        try entity("person.alex", attributes)
    }

    @Test func thePersonIsTheOneLinkedToTheUser() throws {
        let other = try entity("person.sam", ["user_id": "u2", "editable": true])
        #expect(try ProfilePerson(userId: "u1", states: [other]) == .unlinked)
        #expect(try ProfilePerson(userId: "u1", states: [other, person([
            "user_id": "u1", "editable": true, "entity_picture": "/api/image/serve/a/512x512",
        ])]) == .editable(picture: "/api/image/serve/a/512x512"))
        #expect(try ProfilePerson(userId: "u1", states: [
            person(["user_id": "u1", "editable": true, "entity_picture": ""]),
        ]) == .editable(picture: nil))
        #expect(try ProfilePerson(userId: "u1", states: [
            person(["user_id": "u1", "editable": false, "entity_picture": "/local/a.png"]),
        ]) == .readOnly(picture: "/local/a.png"))
        #expect(try ProfilePerson(userId: "u1", states: [person(["user_id": "u1"])]) == .readOnly(picture: nil))
    }

    @Test func onlyAnEntityOfThePersonDomainIsAPerson() throws {
        let tracker = try entity("device_tracker.alex", ["user_id": "u1", "editable": true])
        #expect(try ProfilePerson(userId: "u1", states: [tracker]) == .unlinked)
    }

    @Test func onlyWhatChangedIsSent() {
        var editor = ProfileEditor(user: user, person: .editable(picture: "/old"))
        #expect(!editor.isDirty && !editor.canSave)

        editor.name = " Alexandra "
        #expect(editor.canSave)
        #expect(editor.request.data == ["name": "Alexandra"])

        editor.picture = "/new"
        #expect(editor.request.data == ["name": "Alexandra", "picture": "/new"])

        editor.name = "Alex"
        editor.picture = nil
        #expect(editor.canSave)
        #expect(editor.request.data == .object(["picture": HADashboardValue.null]))

        editor.picture = "/old"
        #expect(!editor.canSave)
    }

    @Test func aNameIsNeeded() {
        var editor = ProfileEditor(user: user, person: .unlinked)
        editor.name = "  "
        #expect(editor.isNameMissing && editor.isDirty && !editor.canSave)
    }
}
