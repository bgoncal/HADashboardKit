import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The button that creates a section. It asks which (`hui-dialog-create-section`) only when there is
/// something to choose: a section was copied. A card dropped on it gets a section of its own.
struct DashboardEditorCreateSection: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @State private var isAsking = false

    let viewIndex: Int

    var body: some View {
        HAAddCardButton(model.strings.createSection, icon: .viewGridPlusIcon, showsTitle: true) {
            if model.clipboard.section == nil {
                model.addSection(toView: viewIndex)
            } else {
                isAsking = true
            }
        }
        .confirmationDialog(model.strings.createSection, isPresented: $isAsking, titleVisibility: .visible) {
            Button(model.strings.manualSection) {
                model.addSection(toView: viewIndex)
            }
            Button(model.strings.pasteSection) {
                model.pasteSection(toView: viewIndex)
            }
            Button(model.strings.cancel, role: .cancel) {}
        }
        .dropDestination(for: String.self) { dropped, _ in
            model.drop(dropped, on: .newSection(view: .view(viewIndex)))
        }
    }
}

#Preview {
    DashboardEditorCreateSection(viewIndex: 0)
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .dashboardEditorPreview()
}
