import Foundation

/// The versions the about page lists: how Home Assistant was installed, its version, and on a server
/// that runs a Supervisor, the Supervisor's and the operating system's.
public struct AboutVersions: Equatable, Sendable {
    /// How it was installed (`installation_type` of the system's health), such as "Home Assistant OS".
    public var installationMethod: String?
    public var core: String?
    public var supervisor: String?
    public var operatingSystem: String?

    public init(
        installationMethod: String? = nil,
        core: String? = nil,
        supervisor: String? = nil,
        operatingSystem: String? = nil
    ) {
        self.installationMethod = installationMethod
        self.core = core
        self.supervisor = supervisor
        self.operatingSystem = operatingSystem
    }
}
