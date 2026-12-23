@testable import HADashboardRuntimeKit
import Testing

/// What a user changes of their own profile, and what of it is sent, as `dialog-edit-profile` does.
struct ProfileEditorTests {
    private let user = ProfileUser(id: "u1", name: "Alex")

    private func person(_ attributes: [String: HADashboardValue]) -> DashboardEntityState {
        DashboardEntityState(entityId: "person.alex", state: "home", attributes: attributes)
    }

    @Test func thePersonIsTheOneLinkedToTheUser() {
        let other = DashboardEntityState(entityId: "person.sam", state: "home", attributes: [
            "user_id": "u2", "editable": true,
        ])
        #expect(ProfilePerson(userId: "u1", states: [other]) == .unlinked)
        #expect(ProfilePerson(userId: "u1", states: [other, person([
            "user_id": "u1", "editable": true, "entity_picture": "/api/image/serve/a/512x512",
        ])]) == .editable(picture: "/api/image/serve/a/512x512"))
        #expect(ProfilePerson(userId: "u1", states: [
            person(["user_id": "u1", "editable": true, "entity_picture": ""]),
        ]) == .editable(picture: nil))
        #expect(ProfilePerson(userId: "u1", states: [
            person(["user_id": "u1", "editable": false, "entity_picture": "/local/a.png"]),
        ]) == .readOnly(picture: "/local/a.png"))
        #expect(ProfilePerson(userId: "u1", states: [person(["user_id": "u1"])]) == .readOnly(picture: nil))
    }

    @Test func onlyAnEntityOfThePersonDomainIsAPerson() {
        let tracker = DashboardEntityState(entityId: "device_tracker.alex", state: "home", attributes: [
            "user_id": "u1", "editable": true,
        ])
        #expect(ProfilePerson(userId: "u1", states: [tracker]) == .unlinked)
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
