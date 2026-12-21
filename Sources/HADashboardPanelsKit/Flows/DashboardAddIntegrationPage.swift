import HADashboardUIKit
import SwiftUI

/// "Add integration" (`dialog-add-integration`): every integration and brand the server knows,
/// searched by name, under the system's bar. A brand pushes its integrations; an integration set
/// up with a flow pushes the flow; one set up in YAML or by another integration says so.
///
/// It is shown in a navigation stack of its own, in a sheet. `onFinish` is told how the flow it
/// started ended.
public struct DashboardAddIntegrationPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model = DashboardIntegrationPickerModel()
    @State private var query = ""
    @State private var flow: DataEntryFlowStart?
    @State private var note: String?
    /// A brand's integrations, when the page is pushed for one.
    private let brand: IntegrationDescription?
    private let onFinish: (DataEntryFlowStep?) -> Void

    public init(host: Host, onFinish: @escaping (DataEntryFlowStep?) -> Void = { _ in }) {
        self.init(host: host, brand: nil, onFinish: onFinish)
    }

    private init(host: Host, brand: IntegrationDescription?, onFinish: @escaping (DataEntryFlowStep?) -> Void) {
        self.host = host
        self.brand = brand
        self.onFinish = onFinish
    }

    public var body: some View {
        let flowStrings = strings.flow
        Group {
            if let brand {
                list(brand.integrations)
            } else if let descriptions = model.descriptions {
                list(descriptions.integrations.filter { $0.matches(query) })
                    .searchable(text: $query, prompt: flowStrings.searchIntegrations)
            } else if model.hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: flowStrings.failed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(brand?.name ?? flowStrings.addIntegration)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if brand == nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button(flowStrings.cancel) {
                        dismiss()
                    }
                }
            }
        }
        .navigationDestination(isPresented: Binding(get: { flow != nil }, set: { if !$0 { flow = nil } })) {
            if let flow {
                DashboardDataEntryFlowPage(host: host, start: flow) { ended in
                    onFinish(ended)
                }
                .modifier(host.surroundings())
            }
        }
        .alert(
            note ?? "",
            isPresented: Binding(get: { note != nil }, set: { if !$0 { note = nil } })
        ) {
            Button(strings.okLabel, role: .cancel) {}
        }
        .task {
            if brand == nil, model.descriptions == nil {
                await model.load(.integration) { await host.dataEntryFlow($0) }
            }
        }
    }

    private func list(_ integrations: [IntegrationDescription]) -> some View {
        List {
            if integrations.isEmpty {
                DashboardConfigEmptyRow(text: strings.flow.noResults)
            }
            ForEach(integrations) { integration in
                if integration.isBrand {
                    NavigationLink {
                        DashboardAddIntegrationPage(host: host, brand: integration, onFinish: onFinish)
                            .modifier(host.surroundings())
                    } label: {
                        row(integration)
                    }
                } else {
                    Button {
                        pick(integration)
                    } label: {
                        row(integration)
                    }
                    .foregroundStyle(Color(uiColor: .label))
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func row(_ integration: IntegrationDescription) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            DashboardIntegrationIcon(domain: integration.domain)
            VStack(alignment: .leading, spacing: 2) {
                Text(integration.name)
                if integration.isCustom {
                    Text(strings.flow.custom)
                        .font(.subheadline)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            Spacer(minLength: .zero)
        }
    }

    /// What picking an integration does, as the frontend's `_handleIntegrationPicked`.
    private func pick(_ integration: IntegrationDescription) {
        if let supporter = integration.supportedBy {
            let supporterName = model.descriptions?.integrations.first { $0.domain == supporter }?.name ?? supporter
            note = strings.flow.supportedBy(integration.name, supporterName)
        } else if model.hasFlow(integration) || brand != nil && integration.hasConfigFlow {
            flow = .config(handler: integration.domain)
        } else {
            note = strings.flow.yamlOnly(integration.name)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAddIntegrationPage(host: DashboardPanelsPreviewHost())
    }
}
