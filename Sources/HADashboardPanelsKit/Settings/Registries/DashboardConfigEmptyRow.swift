import SwiftUI

/// What a section of the registries' pages says when it has nothing to list.
struct DashboardConfigEmptyRow: View {
    let text: String

    var body: some View {
        Text(text)
            .foregroundStyle(Color(uiColor: .secondaryLabel))
    }
}

#Preview {
    List {
        DashboardConfigEmptyRow(text: "No devices")
    }
}
