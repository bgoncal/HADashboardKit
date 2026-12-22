import Foundation

/// The device database's comments on a device, and whether its configuration file is the one
/// Z-Wave JS ships (`ZwaveJSNodeAlerts`).
public struct ZWaveJSNodeAlerts: Equatable, Sendable {
    public var comments: [ZWaveJSNodeComment]
    /// `false` for a device that uses a custom configuration file.
    public var isEmbedded: Bool?

    public init(comments: [ZWaveJSNodeComment] = [], isEmbedded: Bool? = nil) {
        self.comments = comments
        self.isEmbedded = isEmbedded
    }

    public init(value: HADashboardValue) {
        self.init(
            comments: (value["comments"]?.arrayValue ?? []).compactMap(ZWaveJSNodeComment.init(value:)),
            isEmbedded: value["is_embedded"]?.boolValue
        )
    }
}
