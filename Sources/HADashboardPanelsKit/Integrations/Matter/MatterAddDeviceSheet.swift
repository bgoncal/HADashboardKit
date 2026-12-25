import HADashboardUIKit
import SwiftUI

/// The dialog that adds a Matter device (`dialog-matter-add-device` with its steps in
/// `matter-add-device/`), in a sheet with a navigation stack of its own or pushed on one: whether the
/// device is new or already in another controller; for one in another controller, which (Google Home, Apple
/// Home, another), how to share it from there, and the setup code that controller gives, with
/// which the device is commissioned on the network; then that it is being added.
///
/// A new device is commissioned by the phone itself (the system's Matter set-up, which the app
/// starts): that hand-over is the app's, and the step says the page has no native version of it.
/// So is Google Home's direct link to the app. Once the server has commissioned a device the
/// frontend waits for it in the registry and offers to name it; here the sheet says it was added
/// and the device is found on the devices' page.
public struct MatterAddDeviceSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var step = MatterAddDeviceStep.main
    @State private var code = ""
    @State private var error: String?
    private let isPushed: Bool

    /// - Parameter isPushed: Whether the page is pushed on a stack, whose back button then leaves
    ///   it.
    public init(host: Host, isPushed: Bool = false) {
        self.host = host
        self.isPushed = isPushed
    }

    public var body: some View {
        IntegrationPageScroll {
            content
        }
        .dashboardBottomButtons {
            if step.takesCode {
                bar(FrontendStrings.uiDialogsMatterAddDeviceAddDevice, isDisabled: code.isEmpty) {
                    Task {
                        await commission()
                    }
                }
            } else if step == .new {
                bar(FrontendStrings.uiDialogsMatterAddDeviceAddDevice, isDisabled: false) {
                    host.presentUnavailable(FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNew)
                }
            } else if step == .deviceAdded {
                bar(FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedFinish, isDisabled: false) {
                    dismiss()
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        // Between the steps the page has its own way back.
        .navigationBarBackButtonHidden(isPushed && step.back != nil)
        .toolbar {
            if let back = step.back {
                ToolbarItem(placement: .cancellationAction) {
                    Button(FrontendStrings.uiCommonBack) {
                        code = ""
                        step = back
                    }
                }
            } else if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .interactiveDismissDisabled(step == .commissioning)
        .integrationError($error)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .main:
            Text(FrontendStrings.uiDialogsMatterAddDeviceMainQuestion)
            HAGroupedList {
                HAListItemButton(
                    headline: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNew,
                    supportingText: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNewDescription
                ) {
                    step = .new
                }
                HAListItemButton(
                    headline: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerExisting,
                    supportingText: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerExistingDescription
                ) {
                    step = .existing
                }
            }
        case .new:
            Text(FrontendStrings.uiDialogsMatterAddDeviceNewNote)
        case .existing:
            Text(FrontendStrings.uiDialogsMatterAddDeviceExistingQuestion)
            HAGroupedList {
                HAListItemButton(headline: FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerGoogleHome) {
                    step = .googleHome
                }
                HAListItemButton(headline: FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerAppleHome) {
                    step = .appleHome
                }
                HAListItemButton(headline: FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerGeneric) {
                    step = .generic
                }
            }
        case .googleHome:
            steps([
                FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep1,
                FrontendStrings
                    .uiDialogsMatterAddDeviceGoogleHomeStep2(
                        linkedMatterAppsServices: FrontendStrings
                            .uiDialogsMatterAddDeviceGoogleHomeLinkedMatterAppsServices
                    ),
                FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep3(
                    linkAppsServices: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeLinkAppsServices,
                    homeAssistant: "Home Assistant"
                ),
            ])
            Text(FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeRedirect)
                .foregroundStyle(.secondary)
            Button(FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeNoHomeAssistant) {
                step = .googleHomeFallback
            }
            .buttonStyle(.haCompact(appearance: .plain))
        case .googleHomeFallback:
            steps([
                FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep1,
                FrontendStrings
                    .uiDialogsMatterAddDeviceGoogleHomeStep2(
                        linkedMatterAppsServices: FrontendStrings
                            .uiDialogsMatterAddDeviceGoogleHomeLinkedMatterAppsServices
                    ),
                FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackStep3(
                    linkAppsServices: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeLinkAppsServices,
                    usePairingCode: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackUsePairingCode
                ),
            ])
            Text(FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackCodeInstructions)
            HAInput(
                label: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackPairingCode,
                text: $code,
                keepsCase: true
            )
        case .appleHome:
            steps([
                FrontendStrings
                    .uiDialogsMatterAddDeviceAppleHomeStep1(
                        accessorySettings: FrontendStrings
                            .uiDialogsMatterAddDeviceAppleHomeAccessorySettings
                    ),
                FrontendStrings
                    .uiDialogsMatterAddDeviceAppleHomeStep2(
                        turnOnPairingMode: FrontendStrings
                            .uiDialogsMatterAddDeviceAppleHomeTurnOnPairingMode
                    ),
                FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep3,
            ])
            Text(FrontendStrings.uiDialogsMatterAddDeviceAppleHomeCodeInstructions)
            HAInput(label: FrontendStrings.uiDialogsMatterAddDeviceAppleHomeSetupCode, text: $code, keepsCase: true)
        case .generic:
            Text(FrontendStrings.uiDialogsMatterAddDeviceGenericCodeInstructions)
            HAInput(label: FrontendStrings.uiDialogsMatterAddDeviceGenericSetupCode, text: $code, keepsCase: true)
        case .commissioning:
            HAProgressBar(label: FrontendStrings.uiDialogsMatterAddDeviceCommissioningNote)
            Text(FrontendStrings.uiDialogsMatterAddDeviceCommissioningNote)
                .frame(maxWidth: .infinity)
        case .deviceAdded:
            HAAlertView(FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedHeader, alertType: .success)
        }
    }

    private func steps(_ texts: [String]) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            ForEach(Array(texts.enumerated()), id: \.offset) { index, text in
                HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
                    Text("\(index + 1).")
                        .foregroundStyle(.secondary)
                    Text(text)
                }
            }
        }
    }

    private var title: String {
        switch step {
        case .main: FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        case .new: FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        case .existing: FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        case .googleHome: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeHeader
        case .googleHomeFallback: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackHeader
        case .appleHome: FrontendStrings.uiDialogsMatterAddDeviceAppleHomeHeader
        case .generic: FrontendStrings.uiDialogsMatterAddDeviceGenericHeader
        case .commissioning: FrontendStrings.uiDialogsMatterAddDeviceCommissioningHeader
        case .deviceAdded: FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedHeader
        }
    }

    private func bar(_ title: String, isDisabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.primaryButton)
        .disabled(isDisabled)
    }

    /// As the frontend: the device is commissioned on the network only (it is already on one),
    /// and a failure goes back to the step with its code.
    private func commission() async {
        let saved = step
        step = .commissioning
        switch await host.integrations(.matter(.commission(code: code, networkOnly: true))) {
        case .success:
            step = .deviceAdded
        case .failure:
            step = saved
            error = FrontendStrings.uiDialogsMatterAddDeviceAddDeviceFailed
        }
    }
}

#Preview {
    NavigationStack {
        MatterAddDeviceSheet(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
