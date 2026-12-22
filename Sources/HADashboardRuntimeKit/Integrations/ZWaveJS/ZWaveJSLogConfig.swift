import Foundation

/// How the driver logs (`ZWaveJSLogConfig`).
public struct ZWaveJSLogConfig: Equatable, Sendable {
    /// The level as the server names it; one of ``ZWaveJSLogLevel`` when the page can select it.
    public var level: String?
    public var isEnabled: Bool?
    public var filename: String?
    public var logsToFile: Bool?
    public var forcesConsole: Bool?

    public init(
        level: String? = nil,
        isEnabled: Bool? = nil,
        filename: String? = nil,
        logsToFile: Bool? = nil,
        forcesConsole: Bool? = nil
    ) {
        self.level = level
        self.isEnabled = isEnabled
        self.filename = filename
        self.logsToFile = logsToFile
        self.forcesConsole = forcesConsole
    }

    public init(value: HADashboardValue) {
        self.init(
            level: value["level"]?.stringValue,
            isEnabled: value["enabled"]?.boolValue,
            filename: value["filename"]?.stringValue,
            logsToFile: value["log_to_file"]?.boolValue,
            forcesConsole: value["force_console"]?.boolValue
        )
    }
}
