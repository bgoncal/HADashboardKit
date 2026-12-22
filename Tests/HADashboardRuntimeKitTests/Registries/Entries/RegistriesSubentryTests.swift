import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The sub-entries of an integration's entry: `SubEntry` of `src/data/config_entries.ts`.
struct RegistriesSubentryTests {
    @Test func subentriesAreReadAsTheServerListsThem() {
        let list = RegistriesSubentry.list(from: [
            ["subentry_id": "a", "subentry_type": "group", "title": "Living room lights", "unique_id": .null],
            ["subentry_id": "b", "subentry_type": "conversation", "title": "Assistant", "unique_id": "u1"],
            ["title": "No id"],
        ])
        #expect(list == [
            RegistriesSubentry(subentryId: "a", subentryType: "group", title: "Living room lights"),
            RegistriesSubentry(subentryId: "b", subentryType: "conversation", title: "Assistant", uniqueId: "u1"),
        ])
        #expect(list.map(\.id) == ["a", "b"])
    }

    @Test func theRequestsAreTheFrontends() {
        #expect(RegistriesServerRequest.subentries(entryId: "zha").command == "config_entries/subentries/list")
        #expect(RegistriesServerRequest.subentries(entryId: "zha").data == ["entry_id": "zha"])
        let delete = RegistriesServerRequest.deleteSubentry(entryId: "zha", subentryId: "a")
        #expect(delete.command == "config_entries/subentries/delete")
        #expect(delete.data == ["entry_id": "zha", "subentry_id": "a"])
        #expect(delete.isDestructive)
    }
}
