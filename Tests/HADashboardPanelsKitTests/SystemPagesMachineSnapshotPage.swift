import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the machine's pages of the system pages' folder the snapshot tests draw, on the fixture
/// host, once it has read what it shows.
enum SystemPagesMachineSnapshotPage: String, CaseIterable {
    /// The network page on Home Assistant OS: hostname, interfaces, addresses, adapters, HTTP.
    case network
    /// The network page on a server without a Supervisor.
    case networkCore = "network-core"
    /// The hardware page on Home Assistant OS, with a minute of readings.
    case hardware
    /// The hardware page on a server without a Supervisor, before its first reading.
    case hardwareCore = "hardware-core"
    /// Every device the Supervisor sees.
    case hardwareAll = "hardware-all"

    /// The whole of a long page, at a phone's width.
    var size: CGSize {
        switch self {
        case .network, .networkCore: CGSize(width: 402, height: 2600)
        case .hardware: CGSize(width: 402, height: 1000)
        default: PanelSnapshotRenderer.phone
        }
    }

    /// The page on a host of its own, in a stack, as the app pushes it.
    @MainActor
    func view() -> some View {
        let host = SystemPagesMachineFixtures.host(supervisor: self != .networkCore && self != .hardwareCore)
        if self == .hardwareCore {
            host.subscriptionMessages["hardware/subscribe_system_status"] = []
        }
        let route: SystemPagesRoute = switch self {
        case .network, .networkCore: .network
        case .hardware, .hardwareCore: .hardware
        case .hardwareAll: .hardwareAll
        }
        return NavigationStack {
            SystemPagesRouteView(route: route, host: host)
        }
        .environmentObject(host.context)
        .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
    }
}
