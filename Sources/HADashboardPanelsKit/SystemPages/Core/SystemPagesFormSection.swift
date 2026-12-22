import HADashboardUIKit
import SwiftUI

/// A card of a settings form (`ha-card` with its header), drawn the way a grouped list's section
/// is: its title over a rounded box that holds the fields in a column.
struct SystemPagesFormSection<Content: View>: View {
    private let title: String?
    private let content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let title {
                Text(title)
                    .font(.headline)
                    .padding(.horizontal, DesignSystem.Spaces.one)
            }
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                content
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color(uiColor: .secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
        }
    }
}

#Preview {
    ScrollView {
        SystemPagesFormSection("Home name") {
            Text("Home")
        }
        .padding()
    }
    .background(Color(uiColor: .systemGroupedBackground))
}
