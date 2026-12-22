import Foundation

/// A comment of the device database on a device (`ZWaveJSNodeComment`).
public struct ZWaveJSNodeComment: Equatable, Sendable {
    public var level: ZWaveJSCommentLevel
    public var text: String

    public init(level: ZWaveJSCommentLevel, text: String) {
        self.level = level
        self.text = text
    }

    public init?(value: HADashboardValue) {
        guard let text = value["text"]?.stringValue else {
            return nil
        }
        self.init(level: ZWaveJSCommentLevel(name: value["level"]?.stringValue), text: text)
    }
}
