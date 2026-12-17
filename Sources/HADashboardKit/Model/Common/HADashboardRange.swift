import Foundation

/// The lowest and the highest value of a scale, either of which a configuration may leave out:
/// a graph's `limits`.
public struct HADashboardRange: Equatable, Sendable {
    public let min: Double?
    public let max: Double?

    public init(min: Double? = nil, max: Double? = nil) {
        self.min = min
        self.max = max
    }

    init?(value: HADashboardValue?) {
        guard let value, value.objectValue != nil else {
            return nil
        }
        self.init(min: value["min"]?.doubleValue, max: value["max"]?.doubleValue)
    }
}
