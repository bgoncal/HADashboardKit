import HADashboardUIKit
import SwiftUI

/// Where a row of the helpers list leads for a helper the frontend edits with a form of its own
/// (toggle, button, date and time, number, dropdown, text, counter, timer, schedule): its form,
/// where it is changed and deleted. Any other helper, or a host that cannot change the
/// registries, has none, and the row leads where it always did.
@MainActor
enum RegistriesHelperLink {
    /// - Parameter type: The helper's kind as the helpers table has it: one of the helper domains,
    ///   or the domain of the integration a helper's entry belongs to.
    static func page(host: any DashboardPanelsHost, type: String, entityId: String) -> AnyView? {
        guard let domain = HelperDomain(rawValue: type), let host = host as? any DashboardRegistriesHost else {
            return nil
        }
        return form(host: host, domain: domain, entityId: entityId)
    }

    /// "Create helper" with the forms of the helpers the frontend creates itself, for a host that
    /// can change the registries.
    static func addPage(host: any DashboardPanelsHost, onFinish: @escaping () -> Void) -> AnyView? {
        guard let host = host as? any DashboardRegistriesHost else {
            return nil
        }
        return addPage(registries: host, onFinish: onFinish)
    }

    private static func addPage(
        registries host: some DashboardRegistriesHost,
        onFinish: @escaping () -> Void
    ) -> AnyView {
        AnyView(
            RegistriesHelpersAddPage(host: host, domain: nil, onFinish: onFinish)
                .environment(\.registriesIsPushed, false)
        )
    }

    private static func form(host: some DashboardRegistriesHost, domain: HelperDomain, entityId: String) -> AnyView {
        AnyView(
            RegistriesHelperFormPage(host: host, domain: domain, entityId: entityId)
                .environment(\.registriesIsPushed, true)
        )
    }
}
