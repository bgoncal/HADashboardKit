import Foundation

extension HAThemeMetrics {
    /// What a resolved theme sets that is not a colour: every variable of its rules that comes to
    /// a single length, every `…shadow` variable that comes to a `box-shadow` and every
    /// `…backdrop-filter` that comes to one (many variables say `none`, and only for a shadow does
    /// that mean "no shadow").
    ///
    /// Only the theme's rules are read, not the frontend's light defaults under them: the design
    /// system already draws those, and a default must not pass for a theme's choice.
    init(_ theme: ResolvedTheme) {
        var lengths: [String: Double] = [:]
        var shadows: [String: [HAThemeShadow]] = [:]
        var filters: [String: HABackdropFilter] = [:]
        for name in theme.rules.keys {
            guard let value = theme.value(of: name) else {
                continue
            }
            if let length = ThemeLength.points(css: value) {
                lengths[name] = length
            } else if name.contains("shadow"), let list = ThemeShadow.list(css: value) {
                shadows[name] = list.map(HAThemeShadow.init)
            } else if name.hasSuffix("backdrop-filter"), let filter = ThemeBackdropFilter(css: value) {
                filters[name] = HABackdropFilter(filter)
            }
        }
        self.init(lengths: lengths, shadows: shadows, filters: filters)
    }
}
