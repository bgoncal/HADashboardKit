import Foundation

/// How severe an entry of the system log is (`SystemLogLevel`), most severe first.
public enum SystemLogLevel: String, CaseIterable, Sendable {
    case critical
    case error
    case warning
    case info
    case debug
    /// A level this version does not know.
    case unknown

    /// The level a log entry names, in any case.
    public init(name: String?) {
        self = name.flatMap { Self(rawValue: $0.lowercased()) } ?? .unknown
    }
}
