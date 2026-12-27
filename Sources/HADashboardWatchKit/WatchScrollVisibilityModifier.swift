#if os(watchOS)
import SwiftUI

/// Tells whether a view is scrolled into view, on the systems that can say.
struct WatchScrollVisibilityModifier: ViewModifier {
    @Binding var isInView: Bool

    func body(content: Content) -> some View {
        if #available(watchOS 11.0, *) {
            content
                .onScrollVisibilityChange(threshold: 0.01) { isVisible in
                    isInView = isVisible
                }
        } else {
            content
        }
    }
}
#endif
