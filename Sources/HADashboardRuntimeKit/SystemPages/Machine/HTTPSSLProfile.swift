import Foundation

/// The Mozilla server side TLS profiles the HTTP server can follow (`SSL_PROFILES`), named after
/// the guideline version, current ones first.
public enum HTTPSSLProfile: String, CaseIterable, Sendable {
    case modernV6 = "modern_v6"
    case intermediateV6 = "intermediate_v6"
    case modernV4 = "modern_v4"
    case intermediateV4 = "intermediate_v4"
    case unknown

    /// The profiles the form offers, in its order.
    public static let offered: [HTTPSSLProfile] = [.modernV6, .intermediateV6, .modernV4, .intermediateV4]
}
