import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The server's answers to the Matter panel, read.
struct MatterModelsTests {
    private static let diagnostics: HADashboardValue = [
        "node_id": 12,
        "network_type": "thread",
        "node_type": "sleepy_end_device",
        "network_name": "ha-thread-1a2b",
        "ip_adresses": ["fd12:3456::1", "fe80::1"],
        "mac_address": "00:11:22:33:44:55",
        "available": true,
        "active_fabrics": [
            ["fabric_id": 1, "vendor_id": 4939, "fabric_index": 1, "fabric_label": "", "vendor_name": .null],
            ["fabric_id": 2, "vendor_id": 4937, "fabric_index": 2, "fabric_label": "Home", "vendor_name": "Apple"],
            ["fabric_id": 3, "vendor_id": 24582, "fabric_index": 3, "fabric_label": "Google", "vendor_name": .null],
        ],
        "active_fabric_index": 1,
    ]

    @Test func aNodesDiagnosticsAreRead() {
        let diagnostics = MatterNodeDiagnostics(value: Self.diagnostics)
        #expect(diagnostics.nodeIdText == "12")
        #expect(diagnostics.networkType == .thread)
        #expect(diagnostics.nodeType == .sleepyEndDevice)
        #expect(diagnostics.networkName == "ha-thread-1a2b")
        #expect(diagnostics.ipAddresses == ["fd12:3456::1", "fe80::1"])
        #expect(diagnostics.macAddress == "00:11:22:33:44:55")
        #expect(diagnostics.isAvailable)
        #expect(diagnostics.activeFabricIndex == 1)
        #expect(diagnostics.activeFabrics.map(\.name) == ["4939", "Apple", "Google"])
    }

    @Test func aFabricIsRemovableWhenTheDeviceAnswersAndItIsNotOurs() {
        var diagnostics = MatterNodeDiagnostics(value: Self.diagnostics)
        #expect(diagnostics.activeFabrics.map(diagnostics.canRemove) == [false, true, true])
        diagnostics.isAvailable = false
        #expect(diagnostics.activeFabrics.map(diagnostics.canRemove) == [false, false, false])
    }

    @Test func anAnswerWithNothingReadsAsUnknown() {
        let diagnostics = MatterNodeDiagnostics(value: [:])
        #expect(diagnostics.networkType == .unknown)
        #expect(diagnostics.nodeType == .unknown)
        #expect(diagnostics.networkName == nil)
        #expect(!diagnostics.isAvailable)
        #expect(diagnostics.activeFabrics.isEmpty)
        // A node id larger than an Int32, written whole: every digit, no exponent.
        #expect(MatterNodeDiagnostics(nodeId: 18_446_744_060_824_649).nodeIdText == "18446744060824648")
    }

    @Test func aPingIsListedByAddress() {
        let result = MatterPingResult(value: ["fe80::1": false, "fd12:3456::1": true])
        #expect(result.entries == [
            .init(address: "fd12:3456::1", isReachable: true), .init(address: "fe80::1", isReachable: false),
        ])
        #expect(MatterPingResult(value: [:]).entries.isEmpty)
    }

    @Test func theCommissioningParametersAreReadAndTheCodeIsSpaced() throws {
        let parameters = try #require(MatterCommissioningParameters(value: [
            "setup_pin_code": 20_202_021, "setup_manual_code": "34970112332", "setup_qr_code": "MT:Y.K9042C00KA0648G00",
            "discriminator": 3840, "vendor_id": 65521, "product_id": 32768, "commissioning_timeout": 300,
        ]))
        #expect(parameters.formattedManualCode == "3497-011-2332")
        #expect(parameters.setupPinCode == 20_202_021)
        #expect(parameters.expiresAfter == 270)
        #expect(parameters.remainingSeconds(after: 0) == 300)
        #expect(parameters.remainingSeconds(after: 30.5) == 269)
        // The clock went back: never more than the timeout.
        #expect(parameters.remainingSeconds(after: -20) == 300)
        #expect(MatterCommissioningParameters(value: ["setup_pin_code": 1]) == nil)
    }

    @Test func whatTheServerDoesNotReportIsLeftOutOfTheShare() throws {
        let bare = try #require(MatterCommissioningParameters(value: [
            "setup_pin_code": 1, "setup_manual_code": "34970112332", "setup_qr_code": "MT:A",
            "discriminator": .null, "commissioning_timeout": .null,
        ]))
        #expect(bare.expiresAfter == nil)
        #expect(bare.remainingSeconds(after: 10) == nil)
        #expect(bare.sharePayload(deviceName: nil, remainingSeconds: nil)
            == ["setup_qr_code": "MT:A", "setup_pin_code": 1])
        var full = bare
        full.discriminator = 3840
        full.vendorId = 1
        full.productId = 2
        #expect(full.sharePayload(deviceName: "Plug", remainingSeconds: 120) == [
            "setup_qr_code": "MT:A", "setup_pin_code": 1, "discriminator": 3840, "vendor_id": 1, "product_id": 2,
            "device_name": "Plug", "remaining_seconds": 120,
        ])
    }

    @Test func theShareTargetIsAppleHomeThenTheChooserWhenItHasWhatItNeeds() throws {
        var parameters = MatterCommissioningParameters(setupPinCode: 1, setupManualCode: "1", setupQRCode: "MT:A")
        #expect(MatterShareTarget.target(canShareToAppleHome: true, canShareToOtherApps: true, parameters: nil) == nil)
        #expect(MatterShareTarget.target(
            canShareToAppleHome: true,
            canShareToOtherApps: true,
            parameters: parameters
        ) == .appleHome)
        #expect(MatterShareTarget.target(
            canShareToAppleHome: false,
            canShareToOtherApps: true,
            parameters: parameters
        ) == nil)
        parameters.discriminator = 3840
        parameters.commissioningTimeout = 300
        #expect(MatterShareTarget.target(
            canShareToAppleHome: false,
            canShareToOtherApps: true,
            parameters: parameters
        ) == .appChooser)
        #expect(MatterShareTarget.target(
            canShareToAppleHome: false,
            canShareToOtherApps: false,
            parameters: parameters
        ) == nil)
    }

    @Test func aLocksInfoAndUsersAreReadFromTheAnswerByEntity() throws {
        let answer: HADashboardValue = ["response": ["lock.front": [
            "supports_user_management": true, "supported_credential_types": ["pin", "rfid", "voice"],
            "max_users": 10, "min_pin_length": 6, "max_pin_length": .null,
        ]]]
        let info = try MatterLockInfo(value: #require(MatterLockInfo.response(in: answer, entityId: "lock.front")))
        #expect(info.supportsUserManagement)
        #expect(info.supportedCredentialTypes == [.pin, .rfid, .unknown])
        #expect(info.supportsPin)
        #expect(info.maxUsers == 10)
        #expect(info.pinMinimum == 6)
        #expect(info.pinMaximum == 8)
        #expect(MatterLockInfo.response(in: answer, entityId: "lock.back") == nil)
        // A host that already took the answer out of its envelope.
        #expect(MatterLockInfo.response(in: ["lock.front": ["max_users": 2]], entityId: "lock.front")
            == ["max_users": 2])

        let users = MatterLockUser.list(from: ["max_users": 10, "users": [[
            "user_index": 1, "user_name": "Ana", "user_unique_id": 7, "user_status": "occupied_enabled",
            "user_type": "unrestricted_user", "credential_rule": "single",
            "credentials": [["type": "pin", "index": 1]], "next_user_index": 2,
        ], ["user_index": 2, "user_name": .null, "user_status": "made_up", "user_type": "made_up",
            "credential_rule": "unknown", "credentials": [], "next_user_index": .null]]])
        #expect(users.count == 2)
        #expect(users[0].userName == "Ana")
        #expect(users[0].credentials == [.init(type: .pin, index: 1)])
        #expect(users[0].userStatus == .occupiedEnabled)
        #expect(users[1].userStatus == .unknown)
        #expect(users[1].userType == .unknown)
        #expect(users[1].credentialRule == .unknown)
    }

    @Test func aLocksUserFormIsCheckedInTheFrontendsOrder() {
        let lock = MatterLockInfo(minPinLength: 4, maxPinLength: 6)
        #expect(MatterLockUserFormError.check(name: "  ", pin: "", isNew: true, lock: lock) == .nameRequired)
        #expect(MatterLockUserFormError.check(name: "Ana", pin: "", isNew: true, lock: lock) == .pinRequired)
        #expect(MatterLockUserFormError.check(name: "Ana", pin: "123", isNew: true, lock: lock)
            == .pinLength(minimum: 4, maximum: 6))
        #expect(MatterLockUserFormError.check(name: "Ana", pin: "1234567", isNew: true, lock: nil) == nil)
        #expect(MatterLockUserFormError.check(name: "Ana", pin: "12a4", isNew: true, lock: lock) == .pinDigitsOnly)
        #expect(MatterLockUserFormError.check(name: "Ana", pin: "1234", isNew: true, lock: lock) == nil)
        // An existing user is only renamed or given another type.
        #expect(MatterLockUserFormError.check(name: "Ana", pin: "", isNew: false, lock: lock) == nil)
    }
}
