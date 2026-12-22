import Foundation

extension HAThemeMetrics {
    /// What a resolved theme sets that is not a colour: every variable of its rules that comes to
    /// a single length, and every `…shadow` variable that comes to a `box-shadow` (many variables
    /// say `none`, and only for a shadow does that mean "no shadow").
    ///
    /// Only the theme's rules are read, not the frontend's light defaults under them: the design
    /// system already draws those, and a default must not pass for a theme's choice.
    init(_ theme: ResolvedTheme) {
        var lengths: [String: Double] = [:]
        var shadows: [String: [HAThemeShadow]] = [:]
        for name in theme.rules.keys {
            guard let value = theme.value(of: name) else {
                continue
            }
            if let length = ThemeLength.points(css: value) {
                lengths[name] = length
            } else if name.contains("shadow"), let list = ThemeShadow.list(css: value) {
                shadows[name] = list.map(HAThemeShadow.init)
            }
        }
        self.init(lengths: lengths, shadows: shadows)
    }
}
