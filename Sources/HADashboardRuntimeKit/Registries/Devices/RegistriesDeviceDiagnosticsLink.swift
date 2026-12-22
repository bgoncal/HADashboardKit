import Foundation

/// A download of diagnostics the device page offers: the integration that hands them out and the
/// path to sign and open.
public struct RegistriesDeviceDiagnosticsLink: Identifiable, Equatable, Sendable {
    public let entryId: String
    public let domain: String
    /// The path of the device's own diagnostics when the integration hands those out, else of its
    /// entry's.
    public let path: String

    public var id: String {
        entryId
    }

    public init(entryId: String, domain: String, path: String) {
        self.entryId = entryId
        self.domain = domain
        self.path = path
    }
}
