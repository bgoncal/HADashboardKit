import HADashboardUIKit
import SwiftUI

/// What a route whose page is not drawn yet shows: its address, and nothing to do.
struct SystemPagesPendingPage: View {
    let address: String

    var body: some View {
        HAEmptyStateView(icon: .progressWrenchIcon, description: address) {}
    }
}

#Preview {
    SystemPagesPendingPage(address: "/config/backup/settings")
}
