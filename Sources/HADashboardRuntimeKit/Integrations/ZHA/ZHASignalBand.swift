import Foundation

/// How a device's link quality reads on the network health page (`BarBand`, `SignalBand`), from
/// the best to the worst. An offline device has a band of its own: its last link quality says
/// nothing of how it is doing now.
public enum ZHASignalBand: String, CaseIterable, Sendable {
    case strong
    case fair
    case weak
    case offline
    /// A device that reports no link quality.
    case unknown

    /// The bands of the distribution bar, in its order (`BAR_BANDS`).
    public static let barBands: [ZHASignalBand] = [.strong, .fair, .weak, .offline]
}
