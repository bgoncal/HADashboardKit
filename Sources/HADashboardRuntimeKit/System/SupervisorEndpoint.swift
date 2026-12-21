import Foundation

/// The parts of the Supervisor's API the system's pages read, on a server that runs one: what the
/// frontend's storage, hardware and about pages ask it for.
public enum SupervisorEndpoint: String, CaseIterable, Sendable {
    /// The host: its disk, its name, the system it runs (`/host/info`).
    case host = "/host/info"
    /// Home Assistant OS: its version and the board it runs on (`/os/info`).
    case operatingSystem = "/os/info"
    /// The devices the Supervisor sees attached (`/hardware/info`).
    case hardware = "/hardware/info"
    /// The Supervisor itself: its version and channel (`/supervisor/info`).
    case supervisor = "/supervisor/info"
    /// What the Supervisor knows of the installation (`/info`).
    case info = "/info"
}
