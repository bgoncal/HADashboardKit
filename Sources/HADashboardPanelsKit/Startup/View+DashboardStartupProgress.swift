import HADashboardUIKit
import SwiftUI

public extension View {
    /// Shows the details of the server's startup in a sheet, in a navigation stack of its own,
    /// while `isPresented` is set: half the screen's height to begin with, as the frontend's
    /// dialog is.
    func dashboardStartupProgress(host: some DashboardPanelsHost, isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            NavigationStack {
                DashboardStartupProgressPage(host: host)
            }
            .modifier(host.surroundings())
            .presentationDetents([.medium, .large])
        }
    }
}
