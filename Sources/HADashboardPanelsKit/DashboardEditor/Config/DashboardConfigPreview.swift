import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The card or badge being edited, as the dashboard will draw it; a card of a section at its size in
/// the section's grid. A configuration that says no type yet shows nothing.
struct DashboardConfigPreview: View {
    @EnvironmentObject private var editing: DashboardConfigEditing

    let value: HADashboardValue
    let kind: DashboardConfigFormKind
    var grid: DashboardConfigGridPlace?

    var body: some View {
        if value["type"]?.stringValue?.isEmpty == false || kind == .badge && value != .object([:]) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(editing.strings.preview)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
                drawn
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var drawn: some View {
        if kind == .badge {
            DashboardBadgePreview(badge: HADashboardParser.badge(from: value))
        } else {
            let card = HADashboardParser.card(from: value)
            if let grid {
                HADashboardGrid(columns: HADashboardGrid.sectionColumns * grid.sectionSpan) {
                    DashboardCardPreview(card: card)
                        .dashboardGridCell(for: card)
                }
            } else {
                DashboardCardPreview(card: card)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

#Preview {
    DashboardConfigPreview(
        value: DashboardConfigPreviewCards.tile,
        kind: .card,
        grid: DashboardConfigGridPlace(sectionSpan: 1)
    )
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
