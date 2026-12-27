#if os(watchOS)
import SwiftUI

/// Marks a state that may no longer be how things are: the server hasn't been heard in a while.
struct WatchStaleBadge: View {
    var size: CGFloat = 12

    var body: some View {
        Image(systemName: "exclamationmark.circle.fill")
            .symbolRenderingMode(.palette)
            .foregroundStyle(.black, .orange)
            .font(.system(size: size))
            .accessibilityHidden(true)
    }
}

#Preview {
    WatchStaleBadge()
}
#endif
