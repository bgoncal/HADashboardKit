import Foundation

/// How a card shows a camera: a picture now and then, or the stream. `camera_view`.
public enum HADashboardCameraView: String, Equatable, Sendable, CaseIterable {
    /// A still picture, taken again every few seconds.
    case auto
    case live
    case unknown
}
