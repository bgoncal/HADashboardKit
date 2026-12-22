import Foundation

/// A level of the driver's log, as the logs page offers them, least talkative first.
public enum ZWaveJSLogLevel: String, CaseIterable, Sendable {
    case error
    case warn
    case info
    case verbose
    case debug
    case silly
}
