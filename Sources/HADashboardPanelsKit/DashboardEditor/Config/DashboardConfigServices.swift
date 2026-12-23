import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What a card's form asks the server for, without the pages of the form knowing whose host it is.
struct DashboardConfigServices {
    /// The people who can sign in, for a condition about who is looking.
    let users: @MainActor () async -> [ConfigUser]
    /// The form of an action to perform: which one, on what and with which data.
    let serviceForm: @MainActor (Binding<HADashboardValue>) -> AnyView

    @MainActor
    init(host: some DashboardPanelsHost) {
        users = {
            let users = await host.config(.users, ConfigUser.list(from:))
            return (users ?? []).filter { !$0.isSystemGenerated }
        }
        serviceForm = { value in
            AnyView(DashboardAutomationServiceForm(host: host, value: value, isReadOnly: false, keepsResponse: false))
        }
    }
}
