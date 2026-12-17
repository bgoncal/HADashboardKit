import Foundation

/// Where a colour of a gauge starts. `GaugeSegment` in the frontend.
public struct HADashboardGaugeSegment: Equatable, Sendable {
    public let from: Double
    public let color: String
    /// What the segment is called, shown in place of the value while the value is in it.
    public let label: String?

    public init(from: Double, color: String, label: String? = nil) {
        self.from = from
        self.color = color
        self.label = label
    }

    /// The colours of a dial or a bar, by where each starts: its `segments`, or else its
    /// `severity` read into the same form with the frontend's names for its three colours.
    static func list(segments: HADashboardValue?, severity: HADashboardValue?) -> [HADashboardGaugeSegment] {
        let written = (segments?.arrayValue ?? []).compactMap { segment -> HADashboardGaugeSegment? in
            guard let from = segment["from"]?.doubleValue, let color = segment["color"]?.stringValue else {
                return nil
            }
            return HADashboardGaugeSegment(from: from, color: color, label: segment["label"]?.stringValue)
        }
        if written.isEmpty, let severity {
            return [("green", "success"), ("yellow", "warning"), ("red", "error")].compactMap { key, color in
                severity[key]?.doubleValue.map { HADashboardGaugeSegment(from: $0, color: color) }
            }
            .sorted { $0.from < $1.from }
        }
        return written.sorted { $0.from < $1.from }
    }
}
