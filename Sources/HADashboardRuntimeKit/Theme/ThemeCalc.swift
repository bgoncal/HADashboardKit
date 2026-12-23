import Foundation

/// The arithmetic of a CSS `calc()`: numbers and lengths with `+ - * /` and parentheses, which is
/// what the frontend's type scale and themes write. A percentage, a unit of the window or another
/// function inside it makes the whole unreadable, as only what draws it could count that.
struct ThemeCalc {
    /// What an expression comes to: points when `isLength`, else a plain number.
    struct Value: Equatable {
        var amount: Double
        var isLength: Bool
    }

    /// Themes come from anywhere, and each parenthesis is a call: deeper than this is refused.
    private static let depthLimit = 32

    private let characters: [Character]
    private var position = 0
    private var depth = 0

    private init(_ text: String) {
        characters = Array(text)
    }

    /// Reads `calc(…)`. `nil` when it is not one, or not one that can be counted here.
    static func value(css: String) -> Value? {
        let text = css.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let expression = ThemeCSSList.arguments(of: "calc", in: text) else {
            return nil
        }
        var calc = ThemeCalc(expression)
        guard let value = calc.sum(), calc.next == nil, value.amount.isFinite else {
            return nil
        }
        return value
    }

    /// The next character that is not white space, without taking it.
    private var next: Character? {
        characters[position...].first { !$0.isWhitespace }
    }

    private mutating func skipSpace() {
        while position < characters.count, characters[position].isWhitespace {
            position += 1
        }
    }

    private mutating func sum() -> Value? {
        guard var total = product() else {
            return nil
        }
        while let sign = next, sign == "+" || sign == "-" {
            let before = position
            skipSpace()
            // CSS wants white space on both sides, or the sign is the number's.
            guard position > before, position + 1 < characters.count, characters[position + 1].isWhitespace else {
                return nil
            }
            position += 1
            guard let term = product(), term.isLength == total.isLength else {
                return nil
            }
            total.amount += sign == "+" ? term.amount : -term.amount
        }
        return total
    }

    private mutating func product() -> Value? {
        guard var total = term() else {
            return nil
        }
        while let sign = next, sign == "*" || sign == "/" {
            skipSpace()
            position += 1
            guard let factor = term() else {
                return nil
            }
            if sign == "*" {
                guard !(total.isLength && factor.isLength) else {
                    return nil
                }
                total = Value(amount: total.amount * factor.amount, isLength: total.isLength || factor.isLength)
            } else {
                guard !factor.isLength, factor.amount != 0 else {
                    return nil
                }
                total.amount /= factor.amount
            }
        }
        return total
    }

    /// A number, a length, or an expression in parentheses with or without `calc` before them.
    private mutating func term() -> Value? {
        skipSpace()
        if characters[position...].starts(with: "calc(") {
            position += 4
        }
        guard position < characters.count, characters[position] == "(" else {
            return literal()
        }
        guard depth < Self.depthLimit else {
            return nil
        }
        depth += 1
        position += 1
        guard let value = sum(), next == ")" else {
            return nil
        }
        skipSpace()
        position += 1
        depth -= 1
        return value
    }

    private mutating func literal() -> Value? {
        var text = ""
        while position < characters.count {
            let character = characters[position]
            let isSign = text.isEmpty && (character == "-" || character == "+")
            guard isSign || character.isLetter || character.isNumber || character == "." else {
                break
            }
            text.append(character)
            position += 1
        }
        // A percentage stops at its sign, which nothing here expects.
        if let number = ThemeLength.number(text) {
            return Value(amount: number, isLength: false)
        }
        return ThemeLength.single(text).map { Value(amount: $0, isLength: true) }
    }
}
