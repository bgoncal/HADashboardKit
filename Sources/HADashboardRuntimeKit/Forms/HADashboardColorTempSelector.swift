import Foundation

/// The options of a colour temperature selector: its unit and range. The frontend's
/// `ColorTempSelector`, whose range is in mireds unless the unit is kelvin.
public struct HADashboardColorTempSelector: Equatable, Sendable {
    public let unit: HADashboardColorTempUnit
    public let minimum: Double
    public let maximum: Double

    public init(unit: HADashboardColorTempUnit, minimum: Double, maximum: Double) {
        self.unit = unit
        self.minimum = minimum
        self.maximum = maximum
    }

    /// The frontend's defaults: 2000 K to 6500 K, or 153 to 500 mireds.
    init(_ value: HADashboardValue) {
        let unit = value["unit"]?.stringValue.map { HADashboardColorTempUnit(rawValue: $0) ?? .unknown } ?? .mired
        if unit == .kelvin {
            self.init(
                unit: .kelvin,
                minimum: value["min"]?.doubleValue ?? 2000,
                maximum: value["max"]?.doubleValue ?? 6500
            )
        } else {
            self.init(
                unit: unit,
                minimum: value["min"]?.doubleValue ?? value["min_mireds"]?.doubleValue ?? 153,
                maximum: value["max"]?.doubleValue ?? value["max_mireds"]?.doubleValue ?? 500
            )
        }
    }
}
