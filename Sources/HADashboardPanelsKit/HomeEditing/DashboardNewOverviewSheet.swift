import HADashboardUIKit
import SwiftUI

/// The notice about the new overview (`dialog-new-overview`) in a sheet: what changed, what is
/// new, and where the old dashboards went, with a link to the dashboards' settings. However it is
/// closed, it was read, and `onDismiss` is told.
public struct DashboardNewOverviewSheet: View {
    @Environment(\.homeEditingStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    private let onOpenDashboardSettings: () -> Void
    private let onDismiss: () -> Void

    /// - Parameters:
    ///   - onOpenDashboardSettings: The link to the dashboards' settings was tapped; the sheet has
    ///     closed itself.
    ///   - onDismiss: The notice was closed.
    public init(onOpenDashboardSettings: @escaping () -> Void = {}, onDismiss: @escaping () -> Void = {}) {
        self.onOpenDashboardSettings = onOpenDashboardSettings
        self.onDismiss = onDismiss
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    paragraph(strings.newOverviewDescription)
                    heading(strings.newOverviewWhatsNew)
                    bullet(
                        strings.newOverviewAutomaticOrganization,
                        strings.newOverviewAutomaticOrganizationDescription
                    )
                    bullet(strings.newOverviewFavorites, strings.newOverviewFavoritesDescription)
                    heading(strings.newOverviewExistingDashboards)
                    Button {
                        dismiss()
                        onOpenDashboardSettings()
                    } label: {
                        Text(existingDashboards)
                            .font(.system(size: 14))
                            .multilineTextAlignment(.leading)
                    }
                    .buttonStyle(.plain)
                }
                .padding(DesignSystem.Spaces.three)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Text(strings.newOverviewUnderstood)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .padding(DesignSystem.Spaces.two)
                .background(.bar)
            }
            .navigationTitle(strings.newOverviewTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        // `prevent-scrim-close`: it is closed with one of its buttons.
        .interactiveDismissDisabled()
        .onDisappear(perform: onDismiss)
    }

    /// `existing_dashboards_description`, the words of its link drawn as one.
    private var existingDashboards: AttributedString {
        var link = AttributedString(strings.newOverviewDashboardSettings)
        link.foregroundColor = Color.haPrimary
        link.underlineStyle = .single
        let marker = "\u{1}"
        let parts = strings.newOverviewExistingDashboardsDescription(marker).components(separatedBy: marker)
        var text = AttributedString(parts.first ?? "")
        text.foregroundColor = Color(uiColor: .secondaryLabel)
        if parts.count > 1 {
            var rest = AttributedString(parts.dropFirst().joined(separator: strings.newOverviewDashboardSettings))
            rest.foregroundColor = Color(uiColor: .secondaryLabel)
            text += link
            text += rest
        }
        return text
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14))
            .foregroundStyle(Color(uiColor: .secondaryLabel))
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 16, weight: .medium))
            .padding(.top, DesignSystem.Spaces.one)
            .accessibilityAddTraits(.isHeader)
    }

    private func bullet(_ title: String, _ description: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
            Text("•")
                .foregroundStyle(Color(uiColor: .secondaryLabel))
            Text("\(Text(title).fontWeight(.bold).foregroundColor(Color(uiColor: .label))) - \(description)")
                .font(.system(size: 14))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
        .padding(.leading, DesignSystem.Spaces.one)
    }
}

#Preview {
    DashboardNewOverviewSheet()
}
