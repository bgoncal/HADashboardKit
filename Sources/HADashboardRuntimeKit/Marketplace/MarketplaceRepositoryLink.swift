import Foundation

/// The repository in what someone pasted: a page on GitHub, or `owner/name`.
///
/// The frontend leaves reading it to the server; this only tells early that something is missing,
/// and the server still gets the text as it was pasted.
public struct MarketplaceRepositoryLink: Equatable, Sendable {
    /// What was pasted, without the spaces around it.
    public let address: String
    /// `owner/name`, `nil` for an address that names no repository on GitHub.
    public let fullName: String?

    /// `nil` when nothing was pasted.
    public init?(_ text: String) {
        let address = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else {
            return nil
        }
        self.address = address
        fullName = Self.fullName(in: address)
    }

    private static let host = "github.com"

    private static func fullName(in address: String) -> String? {
        var path = Substring(address)
        if let scheme = path.range(of: "://") {
            path = path[scheme.upperBound...]
        } else if path.hasPrefix("git@\(host):") {
            path = "\(host)/" + path.dropFirst("git@\(host):".count)
        }
        path = path.prefix { $0 != "?" && $0 != "#" }
        var parts = path.split(separator: "/").map(String.init)
        if let first = parts.first?.lowercased(), first == host || first == "www.\(host)" {
            parts.removeFirst()
        } else if address.contains("://") || parts.count != 2 {
            return nil
        }
        guard parts.count >= 2 else {
            return nil
        }
        let name = parts[1].hasSuffix(".git") ? String(parts[1].dropLast(".git".count)) : parts[1]
        guard !name.isEmpty, isName(parts[0]), isName(name) else {
            return nil
        }
        return "\(parts[0])/\(name)"
    }

    private static func isName(_ text: String) -> Bool {
        text.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" || $0 == ".") }
    }
}
