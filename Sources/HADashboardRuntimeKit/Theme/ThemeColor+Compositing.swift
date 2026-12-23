import Foundation

extension ThemeColor {
    /// The same colour without letting anything through.
    var opaque: ThemeColor {
        ThemeColor(red: red, green: green, blue: blue)
    }

    /// What the eye sees of it over another colour.
    func composited(over background: ThemeColor) -> ThemeColor {
        func mix(_ front: Double, _ back: Double) -> Double {
            front * alpha + back * (1 - alpha)
        }
        return ThemeColor(
            red: mix(red, background.red),
            green: mix(green, background.green),
            blue: mix(blue, background.blue),
            alpha: alpha + background.alpha * (1 - alpha)
        )
    }
}
