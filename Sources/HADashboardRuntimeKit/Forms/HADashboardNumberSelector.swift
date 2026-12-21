import Foundation

/// The options of a number selector: its range, its step, how it is asked for and its unit. The
/// frontend's `NumberSelector`.
public struct HADashboardNumberSelector: Equatable, Sendable {
    public let minimum: Double?
    public let maximum: Double?
    /// `nil` when any number will do (`"any"`).
    public let step: Double?
    /// `nil` when left out, which is a slider when both ends are known.
    public let mode: HADashboardNumberSelectorMode?
    public let unit: String?
    public let sliderTicks: Bool
    public let translationKey: String?

    public init(
        minimum: Double? = nil,
        maximum: Double? = nil,
        step: Double? = 1,
        mode: HADashboardNumberSelectorMode? = nil,
        unit: String? = nil,
        sliderTicks: Bool = false,
        translationKey: String? = nil
    ) {
        self.minimum = minimum
        self.maximum = maximum
        self.step = step
        self.mode = mode
        self.unit = unit
        self.sliderTicks = sliderTicks
        self.translationKey = translationKey
    }

    init(_ value: HADashboardValue) {
        let step: Double? = value["step"]?.stringValue == "any" ? nil : value["step"]?.doubleValue ?? 1
        self.init(
            minimum: value["min"]?.doubleValue,
            maximum: value["max"]?.doubleValue,
            step: step,
            mode: value["mode"]?.stringValue.map { HADashboardNumberSelectorMode(rawValue: $0) ?? .unknown },
            unit: value["unit_of_measurement"]?.stringValue,
            sliderTicks: value.flag("slider_ticks"),
            translationKey: value["translation_key"]?.stringValue
        )
    }

    /// Whether the number is typed rather than slid: the frontend's `isBox`.
    public var isBox: Bool {
        mode == .box || minimum == nil || maximum == nil
    }

    /// Whether the number is whole: a step of 1 or of a whole number.
    public var isWhole: Bool {
        guard let step else {
            return false
        }
        return step.rounded() == step
    }
}
