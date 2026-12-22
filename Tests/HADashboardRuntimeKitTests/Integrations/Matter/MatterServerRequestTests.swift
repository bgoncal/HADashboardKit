import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Matter panel sends the server, field by field, as `src/data/matter.ts` and
/// `src/data/matter-lock.ts` send it.
struct MatterServerRequestTests {
    @Test func theTopologyIsAskedForWithWhetherToCollectItAgain() {
        #expect(MatterServerRequest.networkTopology(refresh: false).message
            == .command(type: "matter/network_topology", data: ["refresh": false]))
        #expect(MatterServerRequest.networkTopology(refresh: true).message.data == ["refresh": true])
        #expect(MatterServerSubscription.networkTopology.message
            == .command(type: "matter/subscribe_network_topology", data: [:]))
        #expect(!MatterServerSubscription.networkTopology.changesServer)
        #expect(!MatterServerSubscription.networkTopology.isDestructive)
    }

    @Test func aDeviceIsAddedByItsCode() {
        #expect(MatterServerRequest.commission(code: "MT:Y.K9042C00KA0648G00", networkOnly: false).message
            == .command(
                type: "matter/commission",
                data: ["code": "MT:Y.K9042C00KA0648G00", "network_only": false]
            ))
        #expect(MatterServerRequest.commission(code: "34970112332", networkOnly: true).message.data
            == ["code": "34970112332", "network_only": true])
        #expect(MatterServerRequest.commissionOnNetwork(pin: 20_202_021).message
            == .command(type: "matter/commission_on_network", data: ["pin": 20_202_021]))
    }

    @Test func theNetworksDevicesAreGivenAreSet() {
        #expect(MatterServerRequest.setWifiCredentials(networkName: "Home", password: "secret").message
            == .command(type: "matter/set_wifi_credentials", data: ["network_name": "Home", "password": "secret"]))
        #expect(MatterServerRequest.setThread(dataset: "0e08").message
            == .command(type: "matter/set_thread", data: ["thread_operation_dataset": "0e08"]))
    }

    @Test func aDevicesCommandsNameIt() {
        #expect(MatterServerRequest.nodeDiagnostics(deviceId: "abc").message
            == .command(type: "matter/node_diagnostics", data: ["device_id": "abc"]))
        #expect(MatterServerRequest.pingNode(deviceId: "abc").message
            == .command(type: "matter/ping_node", data: ["device_id": "abc"]))
        #expect(MatterServerRequest.openCommissioningWindow(deviceId: "abc").message
            == .command(type: "matter/open_commissioning_window", data: ["device_id": "abc"]))
        #expect(MatterServerRequest.removeFabric(deviceId: "abc", fabricIndex: 3).message
            == .command(type: "matter/remove_matter_fabric", data: ["device_id": "abc", "fabric_index": 3]))
        #expect(MatterServerRequest.interviewNode(deviceId: "abc").message
            == .command(type: "matter/interview_node", data: ["device_id": "abc"]))
    }

    @Test func aLocksActionsTargetItsEntity() {
        #expect(MatterServerRequest.lockInfo(entityId: "lock.front").message == .action(
            domain: "matter",
            service: "get_lock_info",
            data: [:],
            target: ["entity_id": "lock.front"],
            returnsResponse: true
        ))
        #expect(MatterServerRequest.lockUsers(entityId: "lock.front").message == .action(
            domain: "matter",
            service: "get_lock_users",
            data: [:],
            target: ["entity_id": "lock.front"],
            returnsResponse: true
        ))
        #expect(MatterServerRequest.clearLockUser(entityId: "lock.front", userIndex: 2).message == .action(
            domain: "matter",
            service: "clear_lock_user",
            data: ["user_index": 2],
            target: ["entity_id": "lock.front"],
            returnsResponse: false
        ))
    }

    @Test func aLocksUserIsSetWithOnlyWhatIsGiven() {
        let rename = MatterServerRequest.setLockUser(
            entityId: "lock.front",
            MatterLockUserParameters(userIndex: 1, userName: "Ana")
        )
        #expect(rename.message == .action(
            domain: "matter",
            service: "set_lock_user",
            data: ["user_index": 1, "user_name": "Ana"],
            target: ["entity_id": "lock.front"],
            returnsResponse: false
        ))
        let edit = MatterLockUserParameters(
            userIndex: 1,
            userName: "Ana",
            userType: .disposableUser,
            credentialRule: .single
        )
        #expect(edit.value == [
            "user_index": 1, "user_name": "Ana", "user_type": "disposable_user", "credential_rule": "single",
        ])
        #expect(MatterLockUserParameters().value == [:])
    }

    @Test func aCredentialIsSetWithItsTypeAndData() {
        let request = MatterServerRequest.setLockCredential(
            entityId: "lock.front",
            MatterLockCredentialParameters(credentialType: .pin, credentialData: "1234", userType: .unrestrictedUser)
        )
        #expect(request.message == .action(
            domain: "matter",
            service: "set_lock_credential",
            data: ["credential_type": "pin", "credential_data": "1234", "user_type": "unrestricted_user"],
            target: ["entity_id": "lock.front"],
            returnsResponse: true
        ))
        let full = MatterLockCredentialParameters(
            credentialType: .rfid,
            credentialData: "AB",
            credentialIndex: 2,
            userIndex: 3,
            userStatus: .occupiedDisabled,
            userType: .disposableUser
        )
        #expect(full.value == [
            "credential_type": "rfid", "credential_data": "AB", "credential_index": 2, "user_index": 3,
            "user_status": "occupied_disabled", "user_type": "disposable_user",
        ])
    }

    private static let all: [MatterServerRequest] = [
        .networkTopology(refresh: true), .commission(code: "1", networkOnly: true), .commissionOnNetwork(pin: 1),
        .setWifiCredentials(networkName: "a", password: "b"), .setThread(dataset: "0e"),
        .nodeDiagnostics(deviceId: "a"), .pingNode(deviceId: "a"), .openCommissioningWindow(deviceId: "a"),
        .removeFabric(deviceId: "a", fabricIndex: 1), .interviewNode(deviceId: "a"), .lockInfo(entityId: "lock.a"),
        .lockUsers(entityId: "lock.a"), .setLockUser(entityId: "lock.a", MatterLockUserParameters()),
        .clearLockUser(entityId: "lock.a", userIndex: 1),
        .setLockCredential(
            entityId: "lock.a",
            MatterLockCredentialParameters(credentialType: .pin, credentialData: "1234")
        ),
    ]

    @Test func onlyReadingAndPingingChangeNothing() {
        let reads = Self.all.filter { !$0.changesServer }
        #expect(reads == [
            .networkTopology(refresh: true), .nodeDiagnostics(deviceId: "a"), .pingNode(deviceId: "a"),
            .lockInfo(entityId: "lock.a"), .lockUsers(entityId: "lock.a"),
        ])
    }

    @Test func removingAFabricOrALocksUserCannotBeTakenBack() {
        #expect(Self.all.filter(\.isDestructive) == [
            .removeFabric(deviceId: "a", fabricIndex: 1), .clearLockUser(entityId: "lock.a", userIndex: 1),
        ])
        // What cannot be taken back changes the server.
        let destructiveChange = Self.all.filter(\.isDestructive).allSatisfy { $0.changesServer }
        #expect(destructiveChange)
        #expect(IntegrationsServerRequest.matter(.removeFabric(deviceId: "a", fabricIndex: 1)).isDestructive)
    }
}
