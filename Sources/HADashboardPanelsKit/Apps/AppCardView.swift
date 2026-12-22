import HADashboardUIKit
import SwiftUI

/// An installed app in the list: its icon, name and description, and under them what it is doing
/// and what there is to know of it (`supervisor-apps-card-content`).
struct AppCardView<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @ObservedObject var host: Host
    let app: SupervisorApp
    var operation: AppOperation?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                HStack(alignment: .top, spacing: DesignSystem.Spaces.two) {
                    AppIconView(host: host, app: app)
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        Text(app.displayName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color(uiColor: .label))
                        Text(app.summary + (app.isAvailable ? "" : " (\(strings.stateNotAvailable))"))
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: .zero)
                }
                HStack(spacing: DesignSystem.Spaces.one) {
                    AppStateLabel(state: app.state, operation: operation)
                    Spacer(minLength: DesignSystem.Spaces.one)
                    if app.isUpdateAvailable {
                        AppTagLabel(
                            label: strings.stateUpdateAvailable,
                            icon: .arrowUpBoldCircleOutlineIcon,
                            variant: .brand
                        )
                    }
                    if app.stage == .experimental {
                        AppTagLabel(
                            label: strings.dashboardCapabilityStagesExperimental,
                            icon: .flaskIcon,
                            variant: .warning
                        )
                    } else if app.stage == .deprecated {
                        AppTagLabel(
                            label: strings.dashboardCapabilityStagesDeprecated,
                            icon: .alertDecagramOutlineIcon,
                            variant: .danger
                        )
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color.haCardBackground,
                in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
                    .strokeBorder(Color(uiColor: .separator), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    VStack {
        AppCardView(
            host: DashboardAppsPreviewFixtures.host(),
            app: DashboardAppsPreviewServer.app("core_mosquitto")
        ) {}
    }
    .padding()
}
