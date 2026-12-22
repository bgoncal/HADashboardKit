import HADashboardUIKit
import SwiftUI

extension View {
    /// Shows an editor in a sheet, in a navigation stack of its own and the host's surroundings,
    /// while `item` is set.
    func registriesSheet<Item: Identifiable>(
        host: some DashboardPanelsHost,
        item: Binding<Item?>,
        @ViewBuilder content: @escaping (Item) -> some View
    ) -> some View {
        sheet(item: item) { item in
            NavigationStack {
                content(item)
            }
            .modifier(host.surroundings())
        }
    }
}
