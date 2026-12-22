import Foundation

public extension CloudStatus {
    /// The account's address with what is before the `@` hidden, as the account page shows it
    /// until asked (`cloud-account-overview._renderAccountCard`).
    var maskedEmail: String? {
        email.map { email in
            guard let at = email.firstIndex(of: "@"), at != email.startIndex else {
                return email
            }
            return String(repeating: "•", count: email.distance(from: email.startIndex, to: at))
                + String(email[at...])
        }
    }

    /// Where the server is reached through Cloud: `https://` and its Nabu Casa domain.
    var remoteURL: String? {
        remoteDomain.map { "https://\($0)" }
    }

    /// Whether remote access can be shown with its switch: its certificate is there and ready
    /// (`cloud-remote-pref`); until then the page only says where the certificate is.
    var isRemoteReady: Bool {
        remoteCertificate != nil && remoteCertificateStatus == .ready
    }

    /// Whether the part of Cloud that links voice assistants, remote access, backups and
    /// streaming was all introduced or put off (`cloud-account._onboarded`).
    var isOnboarded: Bool {
        isOnboardingCompleted || isOnboardingPostponed
    }
}
