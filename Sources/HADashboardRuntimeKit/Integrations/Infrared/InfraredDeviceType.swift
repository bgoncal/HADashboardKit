import Foundation

/// What an infrared device does (`InfraredDeviceType`): it sends, it receives, or both.
public enum InfraredDeviceType: String, CaseIterable, Sendable {
    case emitter
    case receiver
    case both
}
