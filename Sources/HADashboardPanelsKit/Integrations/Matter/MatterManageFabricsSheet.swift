import HADashboardUIKit
import SwiftUI

/// The dialog that manages the fabrics of a Matter device (`dialog-matter-manage-fabrics`): the
/// controllers the device is joined to, each by its vendor's name, its label or its vendor's id,
/// and for every one but this server's own the button that removes the device from it, after
/// asking in the frontend's words. Removing a fabric cannot be taken back: the device has to be
/// commissioned again to rejoin that controller.
public struct MatterManageFabricsSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var state = DashboardSystemLoadState<MatterNodeDiagnostics>.loading
    @State private var confirmation: IntegrationConfirmation?
    @State private var notice: (title: String, text: String)?

    public init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    public var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(diagnostics):
                IntegrationPageScroll {
                    HAGroupedList(header: FrontendStrings.uiPanelConfigMatterManageFabricsFabrics) {
                        ForEach(diagnostics.activeFabrics) { fabric in
                            if fabric.fabricIndex != diagnostics.activeFabricIndex {
                                HAListItemButton(headline: fabric.name, endIcon: .deleteIcon) {
                                    ask(fabric)
                                }
                                .accessibilityHint(FrontendStrings.uiCommonRemove)
                            } else {
                                HAListItemValue(label: fabric.name, value: "")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigMatterManageFabricsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .integrationConfirmation($confirmation)
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: {
            if !$0 {
                notice = nil
            }
        })) {
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: {
            Text(notice?.text ?? "")
        }
        .task {
            await load()
        }
    }

    private func ask(_ fabric: MatterFabric) {
        confirmation = IntegrationConfirmation(
            title: FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricConfirmHeader(fabric: fabric.name),
            text: FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricConfirmText(fabric: fabric.name),
            confirm: FrontendStrings.uiCommonRemove
        ) {
            let request = MatterServerRequest.removeFabric(deviceId: deviceId, fabricIndex: fabric.fabricIndex)
            if case .failure = await host.integrations(.matter(request)) {
                notice = (
                    FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricFailedHeader(fabric: fabric.name),
                    FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricFailedText
                )
            }
            await load()
        }
    }

    private func load() async {
        switch await host.integrations(.matter(.nodeDiagnostics(deviceId: deviceId))) {
        case let .success(value):
            state = .loaded(MatterNodeDiagnostics(value: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        MatterManageFabricsSheet(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "matter-1")
    }
}
