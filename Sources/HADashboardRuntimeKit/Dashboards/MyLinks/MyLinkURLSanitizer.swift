import Foundation

/// Whether an address given to a My link is one the frontend takes: it takes a `url` parameter
/// only when cleaning it changes nothing (`value === sanitizeUrl(value)`, with `sanitizeUrl` of
/// `@braintree/sanitize-url` 7.1.2). This is that function, step for step, so that the same links
/// are taken and refused here.
///
/// One step is the browser's own: an `http` or `https` address is written again by the browser's
/// `URL`. That is done here for the addresses a link carries in practice (a lower-case host of
/// letters, digits, dots, dashes and underscores, after a plain user name or none); any other host is
/// refused, which the browser would mostly do too, since it would write it differently.
public enum MyLinkURLSanitizer {
    /// What the frontend's function hands back for anything it will not clean.
    public static let blank = "about:blank"

    public static func accepts(_ value: String) -> Bool {
        !value.isEmpty && sanitized(value) == value
    }

    // The function's own steps, in its order.
    // swiftlint:disable:next cyclomatic_complexity
    public static func sanitized(_ url: String) -> String {
        guard !url.isEmpty else {
            return blank
        }
        var decoded = decodeURI(trim(url))
        var needsAnotherPass: Bool
        repeat {
            decoded = decodeHTMLCharacters(decoded)
            decoded = replace(htmlControlEntity, in: decoded, with: "")
            decoded = replace(controlCharacters, in: decoded, with: "")
            decoded = replace(whitespaceEscapes, in: decoded, with: "")
            decoded = decodeURI(trim(decoded))
            needsAnotherPass = [controlCharacters, htmlEntities, htmlControlEntity, whitespaceEscapes]
                .contains { matches($0, in: decoded) }
        } while needsAnotherPass
        guard let first = decoded.first else {
            return blank
        }
        if first == "." || first == "/" {
            return decoded
        }
        let trimmed = trimStart(decoded)
        guard let schemeMatch = firstMatch(urlScheme, in: trimmed) else {
            return decoded
        }
        let scheme = trim(schemeMatch.lowercased())
        if matches(invalidProtocol, in: scheme) {
            return blank
        }
        let slashed = trimmed.replacingOccurrences(of: "\\", with: "/")
        if scheme == "mailto:" || scheme.contains("://") {
            return slashed
        }
        if scheme == "http:" || scheme == "https:" {
            return browserSerialization(ofWebAddress: slashed) ?? blank
        }
        return slashed
    }

    // MARK: - The library's patterns

    private static let invalidProtocol = pattern("^([^A-Za-z0-9_]*)(javascript|data|vbscript)", [
        .caseInsensitive, .anchorsMatchLines,
    ])
    private static let htmlEntities = pattern("&#([A-Za-z0-9_]+)(^[A-Za-z0-9_]|;)?", [])
    private static let htmlControlEntity = pattern("&(newline|tab);", [.caseInsensitive])
    private static let controlCharacters = pattern(
        "[\\u0000-\\u001F\\u007F-\\u009F\\u2000-\\u200D\\uFEFF]",
        [.caseInsensitive, .anchorsMatchLines]
    )
    private static let urlScheme = pattern("^.+(:|&colon;)", [.caseInsensitive, .anchorsMatchLines])
    private static let whitespaceEscapes = pattern("(\\\\|%5[cC])((%(6[eE]|72|74))|[nrt])", [])

    private static func pattern(_ pattern: String, _ options: NSRegularExpression.Options) -> NSRegularExpression? {
        try? NSRegularExpression(pattern: pattern, options: options)
    }

    private static func range(_ text: String) -> NSRange {
        NSRange(text.startIndex ..< text.endIndex, in: text)
    }

    private static func matches(_ expression: NSRegularExpression?, in text: String) -> Bool {
        expression?.firstMatch(in: text, range: range(text)) != nil
    }

    private static func firstMatch(_ expression: NSRegularExpression?, in text: String) -> String? {
        guard let match = expression?.firstMatch(in: text, range: range(text)),
              let found = Range(match.range, in: text) else {
            return nil
        }
        return String(text[found])
    }

    private static func replace(_ expression: NSRegularExpression?, in text: String, with replacement: String)
        -> String {
        expression?.stringByReplacingMatches(in: text, range: range(text), withTemplate: replacement) ?? text
    }

    // MARK: - The language's own functions

    /// What JavaScript's `trim` takes off both ends.
    private static let whitespace: Set<Unicode.Scalar> = {
        var scalars: Set<Unicode.Scalar> = [
            "\u{9}", "\u{A}", "\u{B}", "\u{C}", "\u{D}", " ", "\u{A0}", "\u{1680}", "\u{2028}", "\u{2029}",
            "\u{202F}", "\u{205F}", "\u{3000}", "\u{FEFF}",
        ]
        for value in 0x2000 ... 0x200A {
            if let scalar = Unicode.Scalar(value) {
                scalars.insert(scalar)
            }
        }
        return scalars
    }()

    private static func trimStart(_ text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.drop { whitespace.contains($0) }))
    }

    private static func trim(_ text: String) -> String {
        var scalars = Array(text.unicodeScalars.drop { whitespace.contains($0) })
        while let last = scalars.last, whitespace.contains(last) {
            scalars.removeLast()
        }
        return String(String.UnicodeScalarView(scalars))
    }

    /// `decodeURIComponent`, which the library falls back from to the text itself when it holds a
    /// `%` that is no escape.
    private static func decodeURI(_ text: String) -> String {
        text.removingPercentEncoding ?? text
    }

    /// The control characters go, and `&#65;` becomes the character of that number
    /// (`String.fromCharCode`, for which what is no number is 0).
    private static func decodeHTMLCharacters(_ text: String) -> String {
        let cleaned = replace(controlCharacters, in: text, with: "")
        guard let htmlEntities else {
            return cleaned
        }
        var result = ""
        var position = cleaned.startIndex
        for match in htmlEntities.matches(in: cleaned, range: range(cleaned)) {
            guard let whole = Range(match.range, in: cleaned), let digits = Range(match.range(at: 1), in: cleaned)
            else {
                continue
            }
            result += cleaned[position ..< whole.lowerBound]
            result.unicodeScalars.append(character(ofCode: String(cleaned[digits])))
            position = whole.upperBound
        }
        result += cleaned[position...]
        return result
    }

    private static func character(ofCode text: String) -> Unicode.Scalar {
        let number: Double
        if text.lowercased().hasPrefix("0x"), let hex = UInt64(text.dropFirst(2), radix: 16) {
            number = Double(hex)
        } else if isDigits(text), let decimal = Double(text) {
            number = decimal
        } else {
            number = 0
        }
        let code = number.isFinite ? UInt32(number.truncatingRemainder(dividingBy: 65536)) : 0
        return Unicode.Scalar(code) ?? "\u{FFFD}"
    }

    // MARK: - The browser's URL

    /// How the browser's `URL` writes an `http` or `https` address back. `nil` for one it would
    /// refuse, and for those this does not undertake to write as it would.
    private static func browserSerialization(ofWebAddress address: String) -> String? {
        let scalars = Array(address.unicodeScalars)
        let lowered = address.lowercased()
        guard let schemeEnd = ["https://", "http://"].first(where: { lowered.hasPrefix($0) })?.unicodeScalars.count
        else {
            return nil
        }
        let scheme = String(String.UnicodeScalarView(scalars[..<schemeEnd])).lowercased()
        let rest = scalars[schemeEnd...]
        let hostEnd = rest.firstIndex { $0 == "/" || $0 == "?" || $0 == "#" } ?? rest.endIndex
        let authority = String(String.UnicodeScalarView(rest[..<hostEnd]))
        var user = ""
        var host = authority.lowercased()
        if let at = authority.lastIndex(of: "@") {
            // A user name of plain characters is written back as it is; an empty one is dropped.
            user = String(authority[...at])
            host = String(authority[authority.index(after: at)...]).lowercased()
            let plain = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
            guard user.count > 1, user.dropLast().allSatisfy(plain.contains) else {
                return nil
            }
        }
        guard isPlainHost(host) else {
            return nil
        }
        var remainder = rest[hostEnd...]
        var fragment: ArraySlice<Unicode.Scalar>?
        if let hash = remainder.firstIndex(of: "#") {
            fragment = remainder[(hash + 1)...]
            remainder = remainder[..<hash]
        }
        var query: ArraySlice<Unicode.Scalar>?
        if let mark = remainder.firstIndex(of: "?") {
            query = remainder[(mark + 1)...]
            remainder = remainder[..<mark]
        }
        var result = scheme + user + host + path(remainder)
        if let query {
            result += "?" + escape(query, set: querySet)
        }
        if let fragment {
            result += "#" + escape(fragment, set: fragmentSet)
        }
        return result
    }

    /// A host the browser writes back as it is: lower-case names, or four plain numbers.
    private static func isPlainHost(_ host: String) -> Bool {
        let allowed = Set("abcdefghijklmnopqrstuvwxyz0123456789.-_")
        guard !host.isEmpty, host.allSatisfy(allowed.contains), !host.hasPrefix("."), !host.contains("..") else {
            return false
        }
        let labels = host.split(separator: ".", omittingEmptySubsequences: true)
        guard let last = labels.last else {
            return false
        }
        // A host that ends in a number is an IPv4 address, which the browser writes in full.
        if isDigits(last) || last.hasPrefix("0x") {
            return labels.count == 4 && !host.hasSuffix(".") && labels.allSatisfy { label in
                isDigits(label) && (label == "0" || !label.hasPrefix("0")) && (Int(label) ?? 256) < 256
            }
        }
        return true
    }

    private static func isDigits(_ text: some StringProtocol) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
    }

    /// The path with its `.` and `..` parts worked out, and `/` when there is none.
    private static func path(_ scalars: ArraySlice<Unicode.Scalar>) -> String {
        guard !scalars.isEmpty else {
            return "/"
        }
        var segments: [String] = []
        let parts = scalars.dropFirst().split(separator: "/", omittingEmptySubsequences: false)
        for (index, part) in parts.enumerated() {
            let segment = escape(part, set: pathSet)
            let isLast = index == parts.count - 1
            switch segment.lowercased() {
            case "..", ".%2e", "%2e.", "%2e%2e":
                if !segments.isEmpty {
                    segments.removeLast()
                }
                if isLast {
                    segments.append("")
                }
            case ".", "%2e":
                if isLast {
                    segments.append("")
                }
            default:
                segments.append(segment)
            }
        }
        return "/" + segments.joined(separator: "/")
    }

    private static let querySet: Set<Unicode.Scalar> = [" ", "\"", "#", "<", ">", "'"]
    private static let fragmentSet: Set<Unicode.Scalar> = [" ", "\"", "<", ">", "`"]
    private static let pathSet: Set<Unicode.Scalar> = [" ", "\"", "#", "<", ">", "?", "^", "`", "{", "}"]

    private static func escape(_ scalars: ArraySlice<Unicode.Scalar>, set: Set<Unicode.Scalar>) -> String {
        var result = ""
        for scalar in scalars {
            if scalar.value < 0x20 || scalar.value > 0x7E || set.contains(scalar) {
                for byte in String(scalar).utf8 {
                    result += String(format: "%%%02X", byte)
                }
            } else {
                result.unicodeScalars.append(scalar)
            }
        }
        return result
    }
}
