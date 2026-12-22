import Foundation

/// What became of a parameter that was set (`ZWaveJSSetConfigParamStatus`).
public enum ZWaveJSSetConfigParameterStatus: String, CaseIterable, Sendable {
    case accepted
    case queued
    /// A value this version does not know.
    case unknown

    /// The case a name the server sent stands for; ``unknown`` for one that stands for none.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
