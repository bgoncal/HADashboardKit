import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The fixed vocabularies of the Z-Wave panel, value by value, as `data/zwave_js.ts` numbers and
/// names them.
struct ZWaveJSVocabularyTests {
    @Test func inclusionStates() {
        #expect(ZWaveJSInclusionState.allCases.map(\.rawValue) == [0, 1, 2, 3, 4, -1])
        #expect(ZWaveJSInclusionState(number: 2) == .excluding)
        #expect(ZWaveJSInclusionState(number: 9) == .unknown)
        #expect(ZWaveJSInclusionState(value: nil) == .unknown)
        #expect(ZWaveJSInclusionState.allCases.filter(\.allowsInclusion) == [.idle, .smartStart])
    }

    @Test func inclusionStrategies() {
        #expect(ZWaveJSInclusionStrategy.allCases.map(\.rawValue) == [0, 1, 2, 3, 4])
        #expect(ZWaveJSInclusionStrategy.securityS0.rawValue == 3)
        #expect(ZWaveJSInclusionStrategy.securityS2.rawValue == 4)
    }

    @Test func securityClasses() {
        #expect(ZWaveJSSecurityClass.allCases.map(\.rawValue) == [-2, -1, 0, 1, 2, 7, -100])
        #expect(ZWaveJSSecurityClass.allCases.map(\.name) == [
            "Temporary", "None", "S2_Unauthenticated", "S2_Authenticated", "S2_AccessControl", "S0_Legacy", "Unknown",
        ])
        #expect(ZWaveJSSecurityClass(number: 7) == .s0Legacy)
        #expect(ZWaveJSSecurityClass(number: 5) == .unknown)
    }

    @Test func featuresProtocolsAndStatuses() {
        #expect(ZWaveJSFeature.allCases.map(\.rawValue) == [0])
        #expect(ZWaveJSProtocol.allCases.map(\.rawValue) == [0, 1, -1])
        #expect(ZWaveJSNodeStatus.allCases.map(\.rawValue) == [0, 1, 2, 3, 4])
        #expect(ZWaveJSNodeStatus(number: 3) == .dead)
        #expect(ZWaveJSNodeStatus(number: 12) == .unknown)
        #expect(ZWaveJSProvisioningEntryStatus.allCases.map(\.rawValue) == [0, 1, -1])
        #expect(ZWaveJSClientState.allCases.map(\.rawValue) == ["connected", "disconnected", "unknown"])
        #expect(ZWaveJSClientState(name: "connecting") == .unknown)
        #expect(ZWaveJSRebuildRouteStatus.allCases.map(\.rawValue) == ["pending", "skipped", "done", "failed", "unknown"])
        #expect(ZWaveJSSetConfigParameterStatus.allCases.map(\.rawValue) == ["accepted", "queued", "unknown"])
        #expect(ZWaveJSCommentLevel.allCases.map(\.rawValue) == ["info", "warning", "error", "unknown"])
        #expect(ZWaveJSLogLevel.allCases.map(\.rawValue) == ["error", "warn", "info", "verbose", "debug", "silly"])
    }

    @Test func radioRegions() {
        #expect(ZWaveJSRFRegion.allCases.map(\.rawValue) == [0, 1, 2, 3, 5, 6, 7, 8, 9, 11, 32, 33, 254, 255])
        #expect(ZWaveJSRFRegion.allCases.map(\.translationKey) == [
            "europe", "usa", "australia_new_zealand", "hong_kong", "india", "israel", "russia", "china",
            "usa_long_range", "europe_long_range", "japan", "korea", "unknown", "default_eu",
        ])
        #expect(ZWaveJSRFRegion(number: 4) == .unknown)
    }

    @Test func firmwareUpdateStatuses() {
        #expect(ZWaveJSNodeFirmwareUpdateStatus.allCases.map(\.rawValue) == [
            -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 253, 254, 255, -100,
        ])
        #expect(ZWaveJSNodeFirmwareUpdateStatus(number: 253).name == "OK_WaitingForActivation")
        #expect(ZWaveJSNodeFirmwareUpdateStatus(number: -1).name == "Error_Timeout")
        #expect(ZWaveJSControllerFirmwareUpdateStatus.allCases.map(\.rawValue) == [0, 1, 2, 3, 255, -100])
        #expect(ZWaveJSControllerFirmwareUpdateStatus.allCases.map(\.name) == [
            "Error_Timeout", "Error_RetryLimitReached", "Error_Aborted", "Error_NotSupported", "OK", "Unknown",
        ])
    }

    @Test func signalAndDataRates() {
        #expect(ZWaveJSRSSIError.allCases.map(\.rawValue) == [127, 126, 125])
        #expect(ZWaveJSProtocolDataRate.allCases.map(\.rawValue) == [1, 2, 3, 4, 0])
        #expect(ZWaveJSProtocolDataRate(number: 9) == .unknown)
    }

    @Test func theHomeIdIsWrittenInHexadecimal() {
        #expect(ZWaveJSHomeId.hex(3_735_928_559) == "0xDEADBEEF")
        #expect(ZWaveJSHomeId.hex(255) == "0x000000FF")
    }
}
