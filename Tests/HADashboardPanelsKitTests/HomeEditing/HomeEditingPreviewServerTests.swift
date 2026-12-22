import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The preview host's answers to the editors around the home dashboard.
@MainActor
struct HomeEditingPreviewServerTests {
    @Test func itAnswersWhatIsKeptAndKeepsWhatIsSaved() async throws {
        let host = DashboardPanelsPreviewHost()
        let home = try await host.homeEditing(.systemData(.home)).get()
        #expect(home["value"]?["favorite_entities"]?.arrayValue?.count == 2)
        #expecttry await (host.homeEditing(.systemData(.security)).get() == ["value": .null])
        #expecttry await (host.homeEditing(.panels).get()["map"]?["title"] == "map")

        let save = HomeEditingServerRequest.saveSystemData(.home, ["hide_welcome_message": true])
        #expecttry await (host.homeEditing(save).get() == .null)
        #expect(host.homeEditingServer.saved == [save])
        #expecttry await (host.homeEditing(.systemData(.home)).get() == ["value": ["hide_welcome_message": true]])
    }

    @Test func aRefusedSaveKeepsNothing() async {
        let host = DashboardPanelsPreviewHost()
        host.homeEditingServer.acceptsSaves = false
        let result = await host.homeEditing(.saveSystemData(.home, [:]))
        #expect((try? result.get()) == nil)
        #expect(host.homeEditingServer.saved.isEmpty)
    }
}
