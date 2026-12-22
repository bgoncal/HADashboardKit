import Foundation

/// What an integration hands out diagnostics for (`DiagnosticInfo` of `diagnostics/list` and
/// `diagnostics/get`).
public struct RegistriesDiagnosticsHandler: Identifiable, Equatable, Sendable {
    public let domain: String
    /// Whether it hands them out for one of its entries.
    public let handlesConfigEntry: Bool
    /// Whether it hands them out for one of its devices.
    public let handlesDevice: Bool

    public var id: String {
        domain
    }

    public init(domain: String, handlesConfigEntry: Bool = false, handlesDevice: Bool = false) {
        self.domain = domain
        self.handlesConfigEntry = handlesConfigEntry
        self.handlesDevice = handlesDevice
    }

    public init?(value: HADashboardValue) {
        guard let domain = value["domain"]?.stringValue else {
            return nil
        }
        self.init(
            domain: domain,
            handlesConfigEntry: value["handlers"]?["config_entry"]?.boolValue ?? false,
            handlesDevice: value["handlers"]?["device"]?.boolValue ?? false
        )
    }

    /// Reads the reply to `diagnostics/list`.
    public static func list(from value: HADashboardValue) -> [RegistriesDiagnosticsHandler] {
        (value.arrayValue ?? []).compactMap(RegistriesDiagnosticsHandler.init(value:))
    }

    /// The path a signed address answered `auth/sign_path` with.
    public static func signedPath(from answer: HADashboardValue) -> String? {
        answer["path"]?.stringValue
    }
}
