import HADashboardUIKit
import SwiftUI

/// A row of a grouped list that says what something is and ends in the button that does it
/// (`ha-list-item-base` with an `ha-button` in its `end` slot).
struct ZWaveJSActionRow: View {
    let headline: String
    var supportingText: String?
    /// The word on the button.
    let action: String
    var isDisabled = false
    var isDestructive = false
    let perform: () -> Void

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            VStack(alignment: .leading, spacing: .zero) {
                Text(headline)
                    .foregroundStyle(Color(uiColor: .label))
                if let supportingText, !supportingText.isEmpty {
                    Text(supportingText)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action, action: perform)
                .buttonStyle(.haCompact(isDestructive ? .danger : .brand, appearance: .plain))
                .disabled(isDisabled)
        }
        .font(.system(size: 14))
        .padding(DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, minHeight: 48)
        .haThemedText()
        .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList {
        ZWaveJSActionRow(headline: "Remove a device", supportingText: "Remove a device from the network", action: "Remove") {}
    }
    .padding()
}
