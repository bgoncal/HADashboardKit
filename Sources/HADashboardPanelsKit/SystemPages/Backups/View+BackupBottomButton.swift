import HADashboardUIKit
import SwiftUI

extension View {
    /// The button a sheet of the backups goes on with, across its bottom.
    func backupBottomButton(
        _ title: String,
        isDisabled: Bool = false,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        safeAreaInset(edge: .bottom) {
            Group {
                if isDestructive {
                    Button(action: action) {
                        Text(title).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton(fill: .haErrorColor))
                } else {
                    Button(action: action) {
                        Text(title).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)
                }
            }
            .disabled(isDisabled)
            .padding(DesignSystem.Spaces.two)
            .background(.bar)
        }
    }
}

#Preview {
    Color.clear
        .backupBottomButton("Next") {}
}
