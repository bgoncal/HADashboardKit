import Foundation

/// How serious a comment of the device database is (`ZWaveJSNodeComment.level`).
public enum ZWaveJSCommentLevel: String, CaseIterable, Sendable {
    case info
    case warning
    case error
    /// A value this version does not know.
    case unknown

    /// The case a name the server sent stands for; ``unknown`` for one that stands for none.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
