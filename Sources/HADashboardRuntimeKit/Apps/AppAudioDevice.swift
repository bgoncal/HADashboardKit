import Foundation

/// A device an app can hear or play through (`HassioHardwareAudioDevice`).
public struct AppAudioDevice: Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String

    /// What stands for the system's default device among the choices, and is saved as `null`.
    public static let defaultId = "default"

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    /// The devices of one direction (`input` or `output`) in an answer to `/hardware/audio`, by
    /// name.
    public static func list(_ direction: String, from value: HADashboardValue) -> [AppAudioDevice] {
        (value["audio"]?[direction]?.objectValue ?? [:])
            .compactMap { id, name in name.stringValue.map { AppAudioDevice(id: id, name: $0) } }
            .sorted { $0.id < $1.id }
    }

    /// What is saved for a choice: nothing for the default device.
    public static func saved(_ id: String) -> String? {
        id == defaultId ? nil : id
    }
}
