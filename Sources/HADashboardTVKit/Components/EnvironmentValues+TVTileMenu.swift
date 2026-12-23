#if os(tvOS)
import SwiftUI

public extension EnvironmentValues {
    /// Called when something is picked from the menu of a held tile: whoever shows the dashboard knows
    /// from then on that the user found it.
    @Entry var tvTileMenuWasUsed: () -> Void = {}
}
#endif
