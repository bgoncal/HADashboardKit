import SwiftUI

/// Shows the editor of the block in focus in the system's inspector: a column beside the automation
/// where there is room for one, a sheet over it where there is not. Before iOS 17 there is no
/// inspector, and the rows push the editor instead.
struct DashboardAutomationInspectorModifier<Editor: View>: ViewModifier {
    @Binding var focus: DashboardAutomationFocus
    @ViewBuilder let editor: (DashboardAutomationFocus.Block) -> Editor

    func body(content: Content) -> some View {
        if #available(iOS 17, *) {
            content
                .inspector(isPresented: Binding(
                    get: { focus.isShown },
                    set: { isShown in
                        if !isShown {
                            focus.close()
                        }
                    }
                )) {
                    // A stack of its own: a block with blocks inside pushes their editors here.
                    NavigationStack {
                        if let block = focus.block {
                            editor(block)
                        }
                    }
                    .id(focus.block?.id)
                    .inspectorColumnWidth(min: 320, ideal: 400, max: 520)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationContentInteraction(.scrolls)
                }
        } else {
            content
        }
    }

    /// Whether the system has an inspector to show a block in.
    static var isAvailable: Bool {
        if #available(iOS 17, *) {
            true
        } else {
            false
        }
    }
}

#Preview {
    Text(verbatim: "Automation")
        .modifier(DashboardAutomationInspectorModifier(focus: .constant({
            var focus = DashboardAutomationFocus()
            focus.open(0, in: "triggers")
            return focus
        }())) { block in
            Text(verbatim: "\(block.list) \(block.index)")
        })
}
