import Foundation

/// The GitHub organizations many people of the community share, which say nothing about who made a
/// repository (`isCommunityOrganization`).
public enum MarketplaceCommunityOrganization: String, CaseIterable, Sendable {
    case customCards = "custom-cards"
    case customComponents = "custom-components"
    case communityThemes = "home-assistant-community-themes"
    /// Any other account.
    case unknown

    /// An account by its name on GitHub, where upper and lower case are the same.
    public init(account: String) {
        self = MarketplaceCommunityOrganization(rawValue: account.lowercased()) ?? .unknown
    }
}
