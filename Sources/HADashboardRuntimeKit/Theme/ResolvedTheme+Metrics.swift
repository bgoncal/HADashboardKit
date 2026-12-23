import Foundation

public extension ResolvedTheme {
    /// The length a variable resolves to, in points. `nil` when it is not a single length.
    func length(of variable: String) -> Double? {
        value(of: variable).flatMap(ThemeLength.points(css:))
    }

    /// The number without a unit a variable resolves to. `nil` when it is not one.
    func number(of variable: String) -> Double? {
        value(of: variable).flatMap(ThemeLength.unitless(css:))
    }

    /// The shadows a `box-shadow` variable resolves to: none for `none`, `nil` when it is not
    /// declared or cannot be read.
    func shadows(of variable: String) -> [ThemeShadow]? {
        value(of: variable).flatMap(ThemeShadow.list(css:))
    }
}
