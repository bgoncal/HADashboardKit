import Foundation

/// Hides an address until the user asks to see it, as the frontend's `obfuscateUrl` does: every
/// word that may be part of a host name or an IP address turns into dots.
public enum CloudObfuscation {
    /// What a Nabu Casa address is shown as, whatever its length.
    static let nabuCasa = "https://•••••••••••••••••.ui.nabu.casa"

    public static func obfuscate(_ url: String) -> String {
        if url.hasSuffix(".ui.nabu.casa") {
            return nabuCasa
        }
        // The words after `://` and after each dot.
        guard let pattern = try? NSRegularExpression(pattern: #"(?<=://)[\w-]+|(?<=\.)[\w-]+"#) else {
            return url
        }
        var result = url
        let matches = pattern.matches(in: url, range: NSRange(url.startIndex..., in: url))
        for match in matches.reversed() {
            guard let range = Range(match.range, in: result) else {
                continue
            }
            result.replaceSubrange(range, with: String(repeating: "•", count: result[range].count))
        }
        return result
    }
}
