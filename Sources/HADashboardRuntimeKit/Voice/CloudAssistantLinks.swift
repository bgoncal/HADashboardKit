import Foundation

/// Which of Amazon Alexa and Google Home the account is linked to, as the account page says it
/// (`cloud-account-overview._alexaGoogleStatus`).
public enum CloudAssistantLinks: String, CaseIterable, Sendable {
    case both
    case alexa
    case google
    case none

    public init(of status: CloudStatus) {
        switch (status.isAlexaRegistered, status.isGoogleRegistered) {
        case (true, true): self = .both
        case (true, false): self = .alexa
        case (false, true): self = .google
        case (false, false): self = .none
        }
    }
}
