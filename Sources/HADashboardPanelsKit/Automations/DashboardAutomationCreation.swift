import HADashboardUIKit
import SwiftUI

/// Creates an automation or a script from the page that lists them: the sheet that asks what to
/// start from, then the editor of a new one, pushed once the sheet is gone.
struct DashboardAutomationCreation<Host: DashboardPanelsHost>: ViewModifier {
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject var host: Host
    let kind: ConfigAutomationKind
    @Binding var isPresented: Bool
    /// The editor chosen in the sheet.
    @State private var editor: AnyView?
    @State private var showsEditor = false

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented) {
                showsEditor = editor != nil
            } content: {
                DashboardAutomationCreateSheet(host: host, domain: kind == .script ? .script : .automation) {
                    editor = page(for: $0)
                }
                .modifier(host.surroundings())
            }
            .navigationDestination(isPresented: $showsEditor) {
                editor
            }
            .onChange(of: showsEditor) { isShown in
                if !isShown {
                    editor = nil
                }
            }
    }

    /// The editor of a new one: at its address when it starts from scratch, else with the
    /// blueprint, which no address says.
    private func page(for blueprint: Blueprint?) -> AnyView? {
        let route: AutomationsRoute = kind == .script ? .scriptEditor(id: nil) : .automationEditor(id: nil)
        guard let blueprint, let host = host as? any DashboardAutomationsHost else {
            return destination(route.address)
        }
        return Self.editor(route, host: host, blueprint: blueprint)
    }

    private static func editor(
        _ route: AutomationsRoute,
        host: some DashboardAutomationsHost,
        blueprint: Blueprint
    ) -> AnyView {
        AnyView(AutomationsRouteView(
            route: route,
            host: host,
            initialConfig: ["use_blueprint": ["path": .string(blueprint.path)]]
        ))
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "")
            .modifier(DashboardAutomationCreation(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                kind: .automation,
                isPresented: .constant(true)
            ))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
