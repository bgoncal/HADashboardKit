#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the pages that manage a Matter lock's users send, and that the fixture server keeps what
/// they change (`dialog-matter-lock-manage`, `dialog-matter-lock-user-edit`).
@MainActor
struct MatterLockPagesTests {
    private typealias Editor = MatterLockUserEditPage<DashboardPanelsPreviewHost>
    private let entityId = "lock.front_door"

    @Test func theFixturesReadAsTheFrontendsTypes() throws {
        let server = DashboardMatterPreviewServer()
        let info = try server.answer(.lockInfo(entityId: entityId)).get()
        let lock = MatterLockInfo(value: MatterLockInfo.response(in: info, entityId: entityId) ?? .null)
        #expect(lock.supportsUserManagement)
        #expect(lock.supportsPin)
        #expect(lock.pinMinimum == 4)
        #expect(lock.pinMaximum == 8)
        let answer = try server.answer(.lockUsers(entityId: entityId)).get()
        let users = MatterLockUser.list(from: MatterLockInfo.response(in: answer, entityId: entityId) ?? .null)
        #expect(users.map(\.userStatus) == [.occupiedEnabled, .occupiedEnabled, .available])
        #expect(users.map(MatterLockManageSheet<DashboardPanelsPreviewHost>.name(of:)) == ["Bruno", "User 2", "User 3"])
        #expect(users.map(\.credentials.count) == [2, 1, 0])
    }

    @Test func aNewUserIsMadeByItsCredentialAndThenNamed() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let failure = await Editor.send(
            host: host,
            entityId: entityId,
            user: nil,
            name: "Guest",
            pin: "4821",
            type: .disposableUser
        )
        #expect(failure == nil)
        #expect(host.integrationsServer.requests == [
            .matter(.setLockCredential(
                entityId: entityId,
                MatterLockCredentialParameters(credentialType: .pin, credentialData: "4821", userType: .disposableUser)
            )),
            .matter(.setLockUser(entityId: entityId, MatterLockUserParameters(userIndex: 4, userName: "Guest"))),
        ])
        let added = host.integrationsServer.matter.lockUsers.last
        #expect(added?["user_name"]?.stringValue == "Guest")
        #expect(added?["user_type"]?.stringValue == "disposable_user")
    }

    @Test func anExistingUserIsRenamedAndGivenItsKindOfAccess() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let user = MatterLockUser(userIndex: 1, userName: "Bruno")
        let failure = await Editor.send(
            host: host,
            entityId: entityId,
            user: user,
            name: "Ana",
            pin: "",
            type: .disposableUser
        )
        #expect(failure == nil)
        #expect(host.integrationsServer.requests == [.matter(.setLockUser(
            entityId: entityId,
            MatterLockUserParameters(userIndex: 1, userName: "Ana", userType: .disposableUser)
        ))])
        #expect(host.integrationsServer.matter.lockUsers.first?["user_name"]?.stringValue == "Ana")
    }

    @Test func whatTheLockRefusesIsHandedBackAndNothingElseIsSent() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Duplicate PIN")
        let failure = await Editor.send(
            host: host,
            entityId: entityId,
            user: nil,
            name: "Guest",
            pin: "4821",
            type: .unrestrictedUser
        )
        #expect(failure == DashboardPanelError(message: "Duplicate PIN"))
        #expect(host.integrationsServer.requests.count == 1)
    }

    @Test func theServerForgetsAUserThatIsCleared() {
        let server = DashboardMatterPreviewServer()
        _ = server.answer(.clearLockUser(entityId: entityId, userIndex: 2))
        #expect(server.lockUsers.compactMap { $0["user_index"]?.intValue } == [1, 3])
    }

    @Test func theWordsOfAUsersAccessAndOfTheFormsErrorsAreTheFrontends() {
        #expect(FrontendStrings.lockUserType(.unrestrictedUser) == "Unrestricted")
        #expect(FrontendStrings.lockUserType(.remoteOnlyUser) == "Remote-only")
        #expect(FrontendStrings.lockUserType(.unknown) == "unknown")
        #expect(
            MatterLockUserType.allCases.filter { $0 != .unknown }
                .allSatisfy { !FrontendStrings.lockUserType($0).isEmpty }
        )
        #expect(FrontendStrings.lockSimpleUserType(.unrestrictedUser).label == "Full access")
        #expect(FrontendStrings.lockSimpleUserType(.disposableUser).description == "Code works once, then is deleted")
        #expect(FrontendStrings.lockSimpleUserType(.forcedUser).description == nil)
        #expect(FrontendStrings.lockFormError(.nameRequired) == "Please enter a name for this user.")
        #expect(FrontendStrings.lockFormError(.pinRequired) == "Please enter a PIN code.")
        #expect(FrontendStrings.lockFormError(.pinLength(minimum: 4, maximum: 8)) == "PIN code must be 4-8 digits.")
        #expect(FrontendStrings.lockFormError(.pinDigitsOnly) == "PIN code must contain only numbers.")
        #expect(
            MatterLockEventType.allCases.filter { $0 != .unknown }.map(FrontendStrings.lockEvent)
                == ["Locked", "Unlocked", "Lock jammed", "Lock failure", "Invalid PIN"]
        )
    }
}
#endif
