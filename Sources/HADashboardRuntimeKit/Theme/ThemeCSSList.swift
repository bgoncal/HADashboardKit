import Foundation

/// Takes a CSS value apart at its separators.
enum ThemeCSSList {
    /// Splits at a separator outside parentheses and quotes, so that `rgba(0, 0, 0, 0.2)` and
    /// `url('a picture.jpg')` stay whole. A space stands for any white space.
    static func split(_ text: String, at separator: Character) -> [String] {
        var parts: [String] = []
        var current = ""
        var depth = 0
        var quote: Character?
        for character in text {
            if let open = quote {
                if character == open {
                    quote = nil
                }
            } else {
                switch character {
                case "\"", "'": quote = character
                case "(": depth += 1
                case ")": depth -= 1
                default: break
                }
            }
            let isSeparator = character == separator || (separator == " " && character.isWhitespace)
            if depth == 0, quote == nil, isSeparator {
                parts.append(current)
                current = ""
            } else {
                current.append(character)
            }
        }
        parts.append(current)
        return parts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// What a function is given: `a, b` of `name(a, b)`. `nil` when the value is not that function.
    static func arguments(of name: String, in text: String) -> String? {
        guard text.lowercased().hasPrefix(name + "("), text.hasSuffix(")") else {
            return nil
        }
        return String(text.dropFirst(name.count + 1).dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
