import Foundation

/// The `gauge` card: a number on a dial. `GaugeCardConfig` in the frontend.
public struct HADashboardGaugeCard: Equatable, Sendable {
    public let entity: String
    /// The attribute shown in place of the state.
    public let attribute: String?
    public let name: HADashboardEntityContent?
    public let unit: String?
    public let min: Double
    public let max: Double
    /// Whether the dial is bands of colour under a needle, rather than an arc filled up to the
    /// value in the colour of the band the value is in.
    public let hasNeedle: Bool
    /// The colours of the dial, by where each starts. `severity` is read into the same form, with
    /// the frontend's names for its three colours.
    public let segments: [HADashboardGaugeSegment]
    public let tapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.attribute = value["attribute"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.unit = value["unit"]?.stringValue
        self.min = value["min"]?.doubleValue ?? 0
        self.max = value["max"]?.doubleValue ?? 100
        self.hasNeedle = value["needle"]?.boolValue ?? false
        let segments = (value["segments"]?.arrayValue ?? []).compactMap { segment -> HADashboardGaugeSegment? in
            guard let from = segment["from"]?.doubleValue, let color = segment["color"]?.stringValue else {
                return nil
            }
            return HADashboardGaugeSegment(from: from, color: color)
        }
        if segments.isEmpty, let severity = value["severity"] {
            self.segments = [("green", "success"), ("yellow", "warning"), ("red", "error")].compactMap { key, color in
                severity[key]?.doubleValue.map { HADashboardGaugeSegment(from: $0, color: color) }
            }
            .sorted { $0.from < $1.from }
        } else {
            self.segments = segments.sorted { $0.from < $1.from }
        }
        self.tapAction = HADashboardAction(value: value["tap_action"])
    }
}
