import Foundation

/// A message of the log subscription (`ZWaveJSLogUpdate`): lines the driver logged, or its
/// logging configuration after it changed.
public enum ZWaveJSLogUpdate: Equatable, Sendable {
    case lines([String])
    case config(ZWaveJSLogConfig)

    public init?(value: HADashboardValue) {
        switch value["type"]?.stringValue {
        case "log_message":
            // One string, or one per line.
            let message = value["log_message"]?["message"]
            self = .lines(message?.stringArrayValue ?? [])
        case "log_config":
            guard let config = value["log_config"] else {
                return nil
            }
            self = .config(ZWaveJSLogConfig(value: config))
        default:
            return nil
        }
    }
}
