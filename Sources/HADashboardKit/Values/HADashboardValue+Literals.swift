import Foundation

// Literals, so a strategy writes a card the way the frontend writes it in TypeScript.
//
// There is deliberately no `nil` literal. With one, `condition ? nil : [...]` assigned to an
// optional value reads as `.null` wrapped in an optional rather than as no value, and a section
// that was meant to be left out is generated empty instead. Null is always spelled `.null`.

extension HADashboardValue: ExpressibleByBooleanLiteral {
    public init(booleanLiteral value: Bool) {
        self = .bool(value)
    }
}

extension HADashboardValue: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: Int) {
        self = .number(Double(value))
    }
}

extension HADashboardValue: ExpressibleByFloatLiteral {
    public init(floatLiteral value: Double) {
        self = .number(value)
    }
}

extension HADashboardValue: ExpressibleByStringInterpolation {
    public init(stringLiteral value: String) {
        self = .string(value)
    }
}

extension HADashboardValue: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: HADashboardValue...) {
        self = .array(elements)
    }
}

extension HADashboardValue: ExpressibleByDictionaryLiteral {
    /// Null values are left out, as an `undefined` property is in the frontend. That lets a strategy
    /// write `"tap_action": isAdmin ? [...] : .null` and get no key at all for a non-admin.
    public init(dictionaryLiteral elements: (String, HADashboardValue)...) {
        var object: [String: HADashboardValue] = [:]
        for (key, value) in elements where !value.isNull {
            object[key] = value
        }
        self = .object(object)
    }
}

public extension HADashboardValue {
    /// A string, or null for `nil`.
    init(_ string: String?) {
        self = string.map(HADashboardValue.string) ?? .null
    }

    /// A list of strings.
    init(_ strings: [String]) {
        self = .array(strings.map(HADashboardValue.string))
    }
}
