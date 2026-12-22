import HADashboardUIKit
import SwiftUI

/// `/config/helpers/add?domain=<domain>`: the form of a helper the frontend draws itself, the
/// config flow of any other helper, and the list of helpers to create when no domain is given.
///
/// It is shown in a navigation stack of its own, in a sheet.
public struct RegistriesHelpersAddPage<Host: DashboardRegistriesHost>: View {
    @ObservedObject private var host: Host
    @State private var picked: HelperDomain?
    private let domain: String?

    /// - Parameter domain: The address's `domain`, as written.
    public init(host: Host, domain: String?) {
        self.host = host
        self.domain = domain
    }

    public var body: some View {
        if let domain, !domain.isEmpty {
            if let helper = HelperDomain(rawValue: domain) {
                RegistriesHelperFormPage(host: host, domain: helper)
            } else {
                DashboardDataEntryFlowPage(host: host, start: .config(handler: domain))
            }
        } else {
            DashboardCreateHelperPage(host: host, onFormHelper: { helper in
                picked = HelperDomain(rawValue: helper.domain)
                return picked != nil
            })
            .navigationDestination(isPresented: Binding(get: { picked != nil }, set: { if !$0 { picked = nil } })) {
                if let picked {
                    RegistriesHelperFormPage(host: host, domain: picked)
                        .modifier(host.surroundings())
                }
            }
        }
    }
}

#Preview("Form helper") {
    NavigationStack {
        RegistriesHelpersAddPage(host: DashboardRegistriesPreviewHost(), domain: "timer")
    }
}

#Preview("No domain") {
    NavigationStack {
        RegistriesHelpersAddPage(host: DashboardRegistriesPreviewHost(), domain: nil)
    }
}
