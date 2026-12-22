import Foundation

/// The certificate remote access is served with (`CertificateInformation`).
public struct CloudCertificate: Equatable, Sendable {
    public var commonName: String
    public var expireDate: Date?
    public var fingerprint: String
    public var alternativeNames: [String]

    public init(
        commonName: String,
        expireDate: Date? = nil,
        fingerprint: String = "",
        alternativeNames: [String] = []
    ) {
        self.commonName = commonName
        self.expireDate = expireDate
        self.fingerprint = fingerprint
        self.alternativeNames = alternativeNames
    }

    public init?(value: HADashboardValue) {
        guard let commonName = value["common_name"]?.stringValue else {
            return nil
        }
        self.init(
            commonName: commonName,
            expireDate: ServerDate.date(value["expire_date"]),
            fingerprint: value["fingerprint"]?.stringValue ?? "",
            alternativeNames: (value["alternative_names"]?.arrayValue ?? []).compactMap(\.stringValue)
        )
    }
}
