#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws every page of the Zigbee panel on the fixture host, in light and dark. Recorded as the
/// other pages are: on an iPhone 17 simulator running iOS 27.0.
@Suite(.serialized)
@MainActor
struct ZHASnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    @Test(arguments: ZHASnapshotPage.allCases)
    func page(_ page: ZHASnapshotPage) async {
        await IntegrationsSnapshot.assert(page.view(), suite: "ZHASnapshotTests", named: page.rawValue, size: page.size)
    }
}
#endif
