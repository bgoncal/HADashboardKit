import Foundation

/// The dashboard resource a card is loaded from (`generateFrontendResourceURL`).
public struct MarketplaceResource: Equatable, Sendable {
    public var address: String

    public init(_ repository: MarketplaceRepository, version: String) {
        // The folder it was installed in, which keeps its name when the repository is renamed.
        let folder = repository.localPath.split(separator: "/").last
            ?? repository.fullName.split(separator: "/").last ?? ""
        address = "/local/community/\(Self.encoded(String(folder)))/\(Self.encoded(repository.fileName))"
            + "?v=\(Self.encoded(version))"
    }

    /// What to write in the configuration.
    public var yaml: String {
        "url: \(address)\ntype: module"
    }

    /// `encodeURIComponent`.
    private static func encoded(_ text: String) -> String {
        text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text
    }

    private static let allowed = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.!~*'()"
    )
}
