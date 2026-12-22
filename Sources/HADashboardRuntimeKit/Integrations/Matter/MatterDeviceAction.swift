import Foundation

/// What a Matter device's page offers to do with it (`getMatterDeviceDefaultActions`,
/// `getMatterDeviceActions`), in the frontend's order.
public enum MatterDeviceAction: String, CaseIterable, Sendable {
    /// Share device: `dialog-matter-open-commissioning-window`.
    case openCommissioningWindow = "open_commissioning_window"
    case manageFabrics = "manage_fabrics"
    case reinterview = "reinterview_device"
    /// Goes to `/config/thread`.
    case viewThreadNetwork = "view_thread_network"
    /// Manage access: `dialog-matter-lock-manage`.
    case manageLock = "manage_lock"
    case ping = "ping_device"

    /// The actions a device is offered.
    ///
    /// - Parameters:
    ///   - isBridged: whether the device is reached through another (`via_device_id` is set):
    ///     only top-level nodes are offered anything.
    ///   - diagnostics: what its node says of itself; `nil` while it is not known, when only the
    ///     ping is offered.
    ///   - isThreadLoaded: whether the server has the Thread integration.
    ///   - hasLock: whether the device has a lock entity.
    public static func actions(
        isBridged: Bool,
        diagnostics: MatterNodeDiagnostics?,
        isThreadLoaded: Bool,
        hasLock: Bool
    ) -> [MatterDeviceAction] {
        guard !isBridged else {
            return []
        }
        var actions: [MatterDeviceAction] = []
        if let diagnostics {
            if diagnostics.isAvailable {
                actions += [.openCommissioningWindow, .manageFabrics, .reinterview]
            }
            if diagnostics.networkType == .thread, isThreadLoaded {
                actions.append(.viewThreadNetwork)
            }
            if hasLock {
                actions.append(.manageLock)
            }
        }
        // The default action, which the device page lists after the integration's own.
        actions.append(.ping)
        return actions
    }
}
