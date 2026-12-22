import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The fixed words of the Matter panel, as the frontend and the server write them.
struct MatterVocabularyTests {
    @Test func theNetworkAndNodeTypes() {
        #expect(MatterNetworkType.allCases.map(\.rawValue) == ["thread", "wifi", "ethernet", "unknown"])
        #expect(MatterNodeType.allCases.map(\.rawValue) == [
            "end_device", "sleepy_end_device", "routing_end_device", "bridge", "unknown",
        ])
        #expect(MatterNetworkType(name: "bluetooth") == .unknown)
        #expect(MatterNetworkType(name: nil) == .unknown)
        #expect(MatterNodeType(name: "sleepy_end_device") == .sleepyEndDevice)
        #expect(MatterNodeType(name: "made_up") == .unknown)
    }

    @Test func theTopologysWords() {
        #expect(MatterTopologyStrength.allCases.map(\.rawValue) == ["strong", "medium", "weak", "none", "unknown"])
        #expect(MatterTopologyStrength(name: "excellent") == .unknown)
        #expect(MatterTopologyNodeCategory.allCases.map(\.rawValue) == [
            "border_router", "router", "end_device", "wifi_ap", "offline", "unknown", "bridge",
        ])
        #expect(MatterShareTarget.allCases.map(\.rawValue) == ["apple_home", "app_chooser"])
    }

    @Test func theLocksWords() {
        #expect(MatterLockUserType.allCases.map(\.rawValue) == [
            "unrestricted_user", "year_day_schedule_user", "week_day_schedule_user", "programming_user",
            "non_access_user", "forced_user", "disposable_user", "expiring_user", "schedule_restricted_user",
            "remote_only_user", "unknown",
        ])
        #expect(MatterLockUserType.simple == [.unrestrictedUser, .disposableUser])
        #expect(MatterLockUserStatus.allCases.map(\.rawValue) == [
            "available", "occupied_enabled", "occupied_disabled", "unknown",
        ])
        #expect(MatterLockCredentialRule.allCases.map(\.rawValue) == ["single", "dual", "tri", "unknown"])
        #expect(MatterLockCredentialType.allCases.map(\.rawValue) == [
            "pin", "rfid", "fingerprint", "finger_vein", "face", "aliro_credential", "aliro_evictable",
            "aliro_non_evictable", "unknown",
        ])
        #expect(MatterLockCredentialType(name: "voice") == .unknown)
    }

    @Test func theAddDeviceStepsAndTheirWayBack() {
        #expect(MatterAddDeviceStep.allCases.map(\.rawValue) == [
            "main", "new", "existing", "google_home", "google_home_fallback", "apple_home", "generic",
            "commissioning", "device_added",
        ])
        #expect(MatterAddDeviceStep.allCases.map(\.back) == [
            nil, .main, .main, .existing, .googleHome, .existing, .existing, nil, nil,
        ])
        #expect(MatterAddDeviceStep.allCases.filter(\.takesCode) == [.googleHomeFallback, .appleHome, .generic])
    }

    @Test func theDeviceActions() {
        #expect(MatterDeviceAction.allCases.map(\.rawValue) == [
            "open_commissioning_window", "manage_fabrics", "reinterview_device", "view_thread_network",
            "manage_lock", "ping_device",
        ])
    }
}
