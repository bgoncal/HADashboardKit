import Foundation

/// The frontend's `slugify` (`src/common/string/slugify.ts`): what a title becomes in an address.
public enum DashboardSlug {
    // Split by code point, as the frontend's `a.split("")` splits by code unit.
    static let from = (
        "àáâäæãåāăąабçćčđďдèéêëēėęěеёэфğǵгґḧîïíīįìıİиіїйкłл"
        + "ḿмñńǹňнôöòóœøōõőоṕпŕřрßśšşșсťțтûüùúūǘůűųувẃẍÿýыžźż"
        + "з·"
    ).unicodeScalars.map(Character.init)
    static let to = (
        "aaaaaaaaaaabcccdddeeeeeeeeeeefgggghiiiiiiiiiiijkll"
        + "mmnnnnnoooooooooopprrrsssssstttuuuuuuuuuuvwxyyyzzz"
        + "z"
    ).unicodeScalars.map(Character.init)
    private static let complexCyrillic: [Character: String] = [
        "ж": "zh", "х": "kh", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "shch", "ю": "iu", "я": "ia", "є": "ie",
    ]

    public static func slugify(_ value: String, delimiter: Character = "_") -> String {
        guard !value.isEmpty else {
            return ""
        }
        // Lower case, with the special characters replaced one for one.
        var replaced: [Character] = []
        for character in value.lowercased().unicodeScalars.map(Character.init) {
            if let index = from.firstIndex(of: character) {
                replaced.append(index < to.count ? to[index] : delimiter)
            } else if let complex = complexCyrillic[character] {
                replaced.append(contentsOf: complex)
            } else if ("а" ... "я").contains(character) {
                continue
            } else {
                replaced.append(character)
            }
        }
        // Commas between digits go; any run of other characters is one delimiter.
        var result = ""
        var index = 0
        while index < replaced.count {
            let character = replaced[index]
            if character == ",", index > 0, index + 1 < replaced.count, isDigit(replaced[index - 1]),
               isDigit(replaced[index + 1]) {
                index += 1
                continue
            }
            if isDigit(character) || isLowercaseLetter(character) {
                result.append(character)
            } else if result.last != delimiter {
                result.append(delimiter)
            }
            index += 1
        }
        let trimmed = result.trimmingCharacters(in: CharacterSet(charactersIn: String(delimiter)))
        return trimmed.isEmpty ? "unknown" : trimmed
    }

    private static func isDigit(_ character: Character) -> Bool {
        character.isASCII && character.isNumber
    }

    private static func isLowercaseLetter(_ character: Character) -> Bool {
        character.isASCII && character.isLetter && character.isLowercase
    }

    /// The address a new dashboard is given from its title (`_fillUrlPath`): the slug, which has
    /// to hold a dash, and a number after it when the address is taken
    /// (`pickAvailableDashboardUrlPath`).
    public static func urlPath(forTitle title: String, taken: Set<String>?) -> String {
        let slug = slugify(title, delimiter: "-")
        let base = slug.contains("-") ? slug : "dashboard-\(slug)"
        guard let taken, taken.contains(base) else {
            return base
        }
        var number = 2
        while taken.contains("\(base)-\(number)") {
            number += 1
        }
        return "\(base)-\(number)"
    }

    /// Whether an address is one a dashboard may have: letters, digits, `_` and `-`, with a dash
    /// inside, and not the old overview's.
    public static func isValidURLPath(_ urlPath: String) -> Bool {
        guard !urlPath.isEmpty, urlPath != "lovelace" else {
            return false
        }
        let allowed = { (character: Character) in
            character.isASCII && (character.isLetter || character.isNumber || character == "_" || character == "-")
        }
        guard urlPath.allSatisfy(allowed) else {
            return false
        }
        // `^[a-zA-Z0-9_-]+-[a-zA-Z0-9_-]+$`: a dash with something on both sides of it.
        return urlPath.dropFirst().dropLast().contains("-")
    }
}
