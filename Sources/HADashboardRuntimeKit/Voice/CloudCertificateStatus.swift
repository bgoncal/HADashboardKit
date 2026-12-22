import Foundation

/// Where the certificate of remote access is (`RemoteCertificateStatus`).
public enum CloudCertificateStatus: String, CaseIterable, Sendable {
    case error
    case generating
    case loading
    case loaded
    case ready
    case unknown
}
