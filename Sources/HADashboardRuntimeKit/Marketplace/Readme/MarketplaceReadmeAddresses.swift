import Foundation

/// Where the links and images of a repository's README point (`repositoryUrl` of `markdown.ts`).
///
/// The README is at the root of the repository, so relative addresses are too: documents open on
/// GitHub, everything else comes from its raw files.
public struct MarketplaceReadmeAddresses: Equatable, Sendable {
    public var fullName: String
    /// The version or the branch the README is of.
    public var reference: String

    public init(fullName: String, reference: String) {
        self.fullName = fullName
        self.reference = reference
    }

    public init(_ details: MarketplaceRepositoryDetails) {
        self.init(fullName: details.repository.fullName, reference: details.readmeReference)
    }

    private static let raw = "https://raw.githubusercontent.com"
    private static let gitHub = "https://github.com"
    /// A destination with a scheme of its own, like `https:` or `mailto:`, stays as it is.
    private static let scheme = MarketplaceReadmePattern("^[a-z][a-z0-9+.-]*:", options: .caseInsensitive)
    private static let gitHubFile = MarketplaceReadmePattern(
        "^https://github\\.com/([^/]+)/([^/]+)/blob/(.+)$"
    )

    public func resolved(_ address: String) -> String {
        let destination = Self.rawFile(address.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !destination.hasPrefix("#"), !destination.hasPrefix("//"),
              Self.scheme.first(in: destination) == nil else {
            return destination
        }
        // A leading slash is the root of the repository on GitHub, not of the server.
        let path = String(destination.drop { $0 == "/" })
        let base = Self.isDocument(path)
            ? "\(Self.gitHub)/\(fullName)/blob/\(reference)/"
            : "\(Self.raw)/\(fullName)/\(reference)/"
        guard let root = URL(string: base) else {
            return destination
        }
        let url = URL(string: path, relativeTo: root)
            ?? URL(string: path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? "", relativeTo: root)
        return url?.absoluteURL.standardized.absoluteString ?? destination
    }

    /// A file shown on GitHub, as the file itself. A document opens as GitHub shows it.
    private static func rawFile(_ address: String) -> String {
        guard !isDocument(address), let file = gitHubFile.first(in: address),
              let owner = file[1], let repository = file[2], let path = file[3] else {
            return address
        }
        return "\(raw)/\(owner)/\(repository)/\(path)"
    }

    private static func isDocument(_ address: String) -> Bool {
        let address = address.lowercased()
        return address.contains(".md") || address.contains(".markdown")
    }
}
