#if os(tvOS)
import SwiftUI

/// What the renderer reads of a theme, as colours it can draw with.
extension ResolvedTheme {
    /// The colour of a theme variable, by the name the frontend gives it.
    func color(_ variable: ThemeVariable) -> Color {
        color(of: variable.rawValue).map(Color.init) ?? .clear
    }

    /// The colour an entity is drawn in: the terms the runtime gives, read top to bottom as
    /// ``DashboardEntityColor`` says, stopping at the first thing this theme has.
    func color(_ entity: DashboardEntityColor) -> Color {
        let fallback = color(of: entity.fallback.rawValue).map(Color.init) ?? .gray
        if let named = color(named: entity.configuredName) {
            return entity.isActive ? named : fallback
        }
        if let rgb = entity.lightRGB, rgb.count == 3 {
            return Color(ThemeColor(red: rgb[0], green: rgb[1], blue: rgb[2]))
        }
        return entity.themeVariables.lazy.compactMap { color(of: $0) }.first.map(Color.init) ?? fallback
    }

    /// The colour a dashboard's configuration names (`red`, `deep-orange`, `primary`, `#ff0000`):
    /// the frontend's `computeCssColor`. `nil` when it names none.
    func color(named name: String?) -> Color? {
        guard let name, !name.isEmpty, name != "state", name != "none" else {
            return nil
        }
        return (color(of: "\(name)-color") ?? color(css: name)).map(Color.init)
    }

    /// What the remote is on, which has to be told from across the room: as far from the page and its cards
    /// as there is, white on a dark theme and nearly black on a light one, whose cards are white already.
    var focusFill: Color {
        isDark ? .white : Color(white: 0.11)
    }

    /// Text and icons on what the remote is on.
    var focusText: Color {
        isDark ? .black : .white
    }

    /// The colour of a graph's lines and bars by their place, the frontend's `--color-1` and on.
    func graphColor(_ index: Int) -> Color {
        color(of: "color-\(index % Self.graphColorCount + 1)").map(Color.init) ?? .blue
    }

    private static let graphColorCount = 54
}
#endif
