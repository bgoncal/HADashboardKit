import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The dialog that adds a Z-Wave device, step by step (`dialog-zwave_js-add-node.ts`).
struct ZWaveJSAddNodeFlowTests {
    @Test func theStagesAreTheFrontends() {
        #expect(ZWaveJSAddNodeStage.allCases.map(\.rawValue) == [
            "loading", "qr_scan", "select_method", "select_other_method", "qr_code_input", "search_devices",
            "search_smart_start_device", "search_s2_device", "choose_security_strategy", "configure_device",
            "interviewing", "failed", "timed_out", "added_insecure", "validate_dsk_enter_pin",
            "grant_security_classes", "waiting_for_device", "rename_device",
        ])
        #expect(ZWaveJSAddNodeStage.backButtonStages.map(\.rawValue) == [
            "qr_scan", "select_other_method", "qr_code_input", "choose_security_strategy", "configure_device",
        ])
        #expect(ZWaveJSAddNodeStage.closeButtonStages.map(\.rawValue) == [
            "select_method", "search_devices", "search_smart_start_device", "search_s2_device", "failed",
            "interviewing", "validate_dsk_enter_pin", "added_insecure", "grant_security_classes", "rename_device",
        ])
        #expect(ZWaveJSAddNodeStage.allCases.filter(\.preventsClose).map(\.rawValue) == [
            "loading", "qr_scan", "qr_code_input", "search_smart_start_device", "search_s2_device",
            "choose_security_strategy", "configure_device", "interviewing", "validate_dsk_enter_pin",
            "grant_security_classes", "waiting_for_device",
        ])
        #expect(ZWaveJSAddNodeStage.qrCodeInput.titleKey == "qr.manual.title")
        #expect(ZWaveJSAddNodeStage.renameDevice.titleKey == "configure_device.title")
        #expect(ZWaveJSAddNodeStage.loading.titleKey == "title")
    }

    @Test func theFirstStepDependsOnSmartStartAndTheScanner() {
        var plain = ZWaveJSAddNodeFlow()
        let plainStarts = plain.showFirstStep()
        #expect(plainStarts)
        #expect(plain.stage == .searchDevices)
        #expect(plain.closesFromBar)
        var smart = ZWaveJSAddNodeFlow(supportsSmartStart: true)
        let smartStarts = smart.showFirstStep()
        #expect(!smartStarts)
        #expect(smart.stage == .selectMethod)
        var scanning = ZWaveJSAddNodeFlow(supportsSmartStart: true, hasScanner: true)
        scanning.showFirstStep()
        #expect(scanning.stage == .qrScan)
    }

    @Test func aQRCodeIsLongEnoughAndStartsWith90() {
        #expect(!ZWaveJSAddNodeFlow.isValidQRCode("9001"))
        #expect(ZWaveJSAddNodeFlow.isValidQRCode("90" + String(repeating: "1", count: 50)))
        #expect(!ZWaveJSAddNodeFlow.isValidQRCode("80" + String(repeating: "1", count: 50)))
        #expect(ZWaveJSAddNodeFlow.isCompletePIN("12345"))
        #expect(!ZWaveJSAddNodeFlow.isCompletePIN("1234"))
        #expect(ZWaveJSAddNodeFlow.timeoutMinutes == 5)
    }

    @Test func anInclusionGoesFromTheSearchToTheDevicesName() {
        var flow = ZWaveJSAddNodeFlow()
        flow.startInclusion()
        #expect(flow.stage == .loading)
        let started = flow.handle(["event": "inclusion started"], isS2Device: false)
        #expect(started.isEmpty)
        #expect(flow.stage == .searchDevices)
        let found = flow.handle(["event": "node found"], isS2Device: false)
        #expect(found.isEmpty)
        #expect(flow.stage == .waitingForDevice)
        let stopped = flow.handle(["event": "inclusion stopped"], isS2Device: false)
        #expect(stopped == [.cancelTimeout])
        let registered = flow.handle(
            ["event": "device registered", "device": ["id": "d1", "name": "Switch"]],
            isS2Device: false
        )
        #expect(registered.isEmpty)
        #expect(flow.deviceId == "d1")
        #expect(flow.deviceName == "Switch")
        _ = flow.handle(
            ["event": "node added", "node": ["node_id": 9, "low_security": true, "low_security_reason": 3]],
            isS2Device: false
        )
        #expect(flow.stage == .interviewing)
        #expect(flow.lowSecurity)
        #expect(flow.lowSecurityReason == 3)
        _ = flow.handle(["event": "interview progress", "progress": 40], isS2Device: false)
        #expect(flow.interviewProgress == 40)
        let completed = flow.handle(["event": "interview completed"], isS2Device: false)
        #expect(completed == [.unsubscribe])
        #expect(flow.stage == .configureDevice)
        // Joined with less security than it could: the warning comes before the device.
        let isOver = flow.deviceSaved()
        #expect(!isOver)
        #expect(flow.stage == .addedInsecure)
    }

    @Test func anS2DeviceIsSearchedForOnItsOwnStep() {
        var flow = ZWaveJSAddNodeFlow(supportsSmartStart: true)
        flow.startInclusion()
        _ = flow.handle(["event": "inclusion started"], isS2Device: true)
        #expect(flow.stage == .searchS2Device)
        _ = flow.handle(["event": "validate dsk and enter pin", "dsk": "-54321-11111"], isS2Device: true)
        #expect(flow.stage == .validateDSKEnterPIN)
        #expect(flow.dsk == "-54321-11111")
        #expect(flow.stopRequests(entryId: "e") == [.stopInclusion(entryId: "e"), .cancelSecureBootstrapS2(entryId: "e")])
        flow.waitForDevice()
        #expect(flow.stage == .waitingForDevice)
        flow.refused("Wrong PIN", at: .validateDSKEnterPIN)
        #expect(flow.stage == .validateDSKEnterPIN)
        #expect(flow.error == "Wrong PIN")
    }

    @Test func theSecurityClassesAreGrantedWithoutAskingUnlessAStrategyWasChosen() {
        let message: HADashboardValue = [
            "event": "grant security classes",
            "requested_grant": ["securityClasses": [0, 1], "clientSideAuth": false],
        ]
        var automatic = ZWaveJSAddNodeFlow()
        automatic.startInclusion()
        let granted = automatic.handle(message, isS2Device: false)
        #expect(granted == [.grantSecurityClasses([.s2Unauthenticated, .s2Authenticated], clientSideAuth: false)])
        #expect(automatic.stage == .loading)
        var asked = ZWaveJSAddNodeFlow()
        asked.inclusionStrategy = .securityS2
        asked.startInclusion()
        let askedEffects = asked.handle(message, isS2Device: false)
        #expect(askedEffects.isEmpty)
        #expect(asked.stage == .grantSecurityClasses)
        #expect(asked.requestedSecurityClasses == [.s2Unauthenticated, .s2Authenticated])
        #expect(asked.selectedSecurityClasses == [.s2Unauthenticated, .s2Authenticated])
    }

    @Test func aFailedInclusionClosesTheSubscription() {
        var flow = ZWaveJSAddNodeFlow()
        flow.startInclusion()
        let failed = flow.handle(["event": "inclusion failed"], isS2Device: false)
        #expect(failed == [.unsubscribe])
        #expect(flow.stage == .failed)
        #expect(flow.stopRequests(entryId: "e") == [.stopInclusion(entryId: "e")])
        flow.fail("Timed out")
        #expect(flow.error == "Timed out")
    }

    @Test func goingBackFollowsTheFrontendsSteps() {
        var flow = ZWaveJSAddNodeFlow(supportsSmartStart: true)
        flow.go(to: .qrCodeInput)
        let startsFromCode = flow.back()
        #expect(!startsFromCode)
        #expect(flow.stage == .selectMethod)
        flow.go(to: .searchDevices)
        // The search closes from the bar, whatever the controller supports.
        #expect(flow.closesFromBar)
        flow.back()
        #expect(flow.stage == .selectMethod)
        flow.inclusionStrategy = .insecure
        flow.go(to: .chooseSecurityStrategy)
        // Leaving the security options searches again, with no strategy.
        let startsFromOptions = flow.back()
        #expect(startsFromOptions)
        #expect(flow.inclusionStrategy == nil)
        #expect(flow.stage == .loading)
        var scanning = ZWaveJSAddNodeFlow(supportsSmartStart: true, hasScanner: true)
        scanning.go(to: .qrCodeInput)
        scanning.back()
        #expect(scanning.stage == .selectOtherMethod)
        scanning.back()
        #expect(scanning.stage == .qrScan)
        scanning.back()
        #expect(scanning.stage == .selectMethod)
    }

    @Test func aProvisionedDeviceIsWaitedFor() {
        var flow = ZWaveJSAddNodeFlow(supportsSmartStart: true)
        flow.provisioned(deviceId: "d9")
        #expect(flow.stage == .searchSmartStartDevice)
        #expect(flow.deviceId == "d9")
        let isOver = flow.deviceSaved()
        #expect(isOver)
    }

    @Test func theRoutesProgressCountsTheNodesByStatus() throws {
        let progress = try #require(ZWaveJSRebuildRoutesProgress(message: [
            "event": "rebuild routes progress",
            "rebuild_routes_status": ["5": "done", "7": "skipped", "12": "pending", "14": "failed", "20": "pending"],
        ]))
        #expect(progress.count(.pending) == 2)
        #expect(progress.nodes[.pending] == [12, 20])
        #expect(progress.count(.done) == 1)
        #expect(progress.total == 5)
        #expect(progress.fraction == 0.6)
        #expect(ZWaveJSRebuildRoutesProgress(message: ["event": "rebuild routes done"]) == nil)
        #expect(ZWaveJSRebuildRoutesProgress().fraction == nil)
    }

    @Test func aDevicesNameAndAreaAreSavedThroughTheRegistry() {
        #expect(IntegrationsCommonServerRequest.updateDevice(deviceId: "d1", nameByUser: "Switch", areaId: nil).message
            == .command(type: "config/device_registry/update", data: ["device_id": "d1", "name_by_user": "Switch"]))
        let withArea = IntegrationsCommonServerRequest.updateDevice(deviceId: "d1", nameByUser: "Switch", areaId: "office")
        #expect(withArea.message.data["area_id"] == "office")
        #expect(withArea.changesServer)
        #expect(!withArea.isDestructive)
    }
}
