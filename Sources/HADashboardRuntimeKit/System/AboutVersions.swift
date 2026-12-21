import Foundation

/// The versions the about page lists: Home Assistant's, and on a server that runs a Supervisor,
/// the Supervisor's and the operating system's.
public struct AboutVersions: Equatable, Sendable {
    public var core: String?
    public var supervisor: String?
    public var operatingSystem: String?

    public init(core: String? = nil, supervisor: String? = nil, operatingSystem: String? = nil) {
        self.core = core
        self.supervisor = supervisor
        self.operatingSystem = operatingSystem
    }
}
