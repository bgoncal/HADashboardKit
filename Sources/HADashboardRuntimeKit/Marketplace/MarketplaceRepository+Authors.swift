import Foundation

public extension MarketplaceRepository {
    /// Who made it, without the `@` some write before an account; the owner on GitHub when it names
    /// nobody (`repositoryAuthors`).
    var authorNames: [String] {
        let names = authors.map { author in
            author.range(of: "@").map { author.replacingCharacters(in: $0, with: "") } ?? author
        }.filter { !$0.isEmpty }
        guard names.isEmpty else {
            return names
        }
        return fullName.split(separator: "/").first.map { [String($0)] } ?? []
    }

    /// The authors that are people, without the organizations the community shares.
    var personalAuthorNames: [String] {
        authorNames.filter { MarketplaceCommunityOrganization(account: $0) == .unknown }
    }

    /// The page of an account at GitHub.
    static func gitHubAddress(ofAccount account: String) -> URL? {
        account.addingPercentEncoding(withAllowedCharacters: .alphanumerics.union(CharacterSet(charactersIn: "-_.")))
            .flatMap { URL(string: "https://github.com/\($0)") }
    }
}
