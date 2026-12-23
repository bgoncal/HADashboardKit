import Foundation

/// A login for a container registry, as it is added (`HassioDockerRegistryCredentials`).
///
/// It carries a password: whatever prints it, a log or a test's failure, says the registry and the
/// name only.
public struct ContainerRegistryLogin: Equatable, Sendable {
    public var host: String
    public var username: String
    public var password: String

    public init(host: String = "", username: String = "", password: String = "") {
        self.host = host
        self.username = username
        self.password = password
    }

    /// Whether every field is filled in, without which the frontend does not add it.
    public var isComplete: Bool {
        !host.isEmpty && !username.isEmpty && !password.isEmpty
    }

    /// The data of the request that adds it: the login under the registry's host.
    public var data: HADashboardValue {
        .object([host: .object(["username": .string(username), "password": .string(password)])])
    }
}

extension ContainerRegistryLogin: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public var description: String {
        "ContainerRegistryLogin(host: \(host), username: \(username), password: hidden)"
    }

    public var debugDescription: String { description }

    public var customMirror: Mirror {
        Mirror(self, children: ["host": host, "username": username, "password": "hidden"], displayStyle: .struct)
    }
}
