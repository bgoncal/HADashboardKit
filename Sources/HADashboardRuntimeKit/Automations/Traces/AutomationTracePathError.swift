import Foundation

/// A trace's path that does not lead anywhere in the configuration it was traced on: what the
/// frontend's `getDataFromPath` throws.
public struct AutomationTracePathError: Error, Equatable, Sendable {
    public let path: String

    public init(path: String) {
        self.path = path
    }
}
