import HADashboardUIKit
import SwiftUI

/// Asks before an item of the energy configuration is removed, as the frontend does (a source and
/// a device with "Are you sure you want to remove this source?", a fixed cost by its name), then
/// removes it, and says so when the server refused.
struct DashboardEnergyConfigRemoval<Host: DashboardDashboardsHost>: ViewModifier {
    @Environment(\.dashboardsStrings) private var allStrings
    @ObservedObject var model: DashboardEnergyConfigModel<Host>
    @Binding var removing: EnergyConfigItem?
    @Binding var notice: DashboardsNotice?
    /// What to do once the item is gone.
    var onRemoved: () -> Void = {}

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                title,
                isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                titleVisibility: .visible,
                presenting: removing
            ) { item in
                Button(allStrings.common.delete, role: .destructive) {
                    Task {
                        if let error = await model.remove(item) {
                            notice = DashboardsNotice(
                                title: strings.saveFailed(error.message ?? allStrings.common.unknownError),
                                text: ""
                            )
                        } else {
                            onRemoved()
                        }
                    }
                }
                Button(allStrings.common.cancel, role: .cancel) {}
            } message: { item in
                if item.group.kind == .fixedCost {
                    Text(strings.text("fixed_costs.delete_confirm_text", ["name": model.name(of: item)]))
                }
            }
            .alert(
                notice?.title ?? "",
                isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
                presenting: notice
            ) { _ in
                Button(allStrings.common.ok, role: .cancel) {}
            } message: { notice in
                Text(notice.text)
            }
    }

    private var title: String {
        removing?.group.kind == .fixedCost
            ? strings.text("fixed_costs.delete_confirm_title")
            : strings.text("delete_source")
    }
}
