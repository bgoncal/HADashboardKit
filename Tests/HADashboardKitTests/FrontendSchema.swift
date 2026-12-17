import Foundation

/// What `Scripts/frontend_schema.py` read out of the frontend: the types it can build and the
/// options each of its configuration interfaces declares.
struct FrontendSchema: Decodable {
    struct Interface: Decodable {
        let extends: [String]
        let fields: [String: Field]
    }

    struct Field: Decodable {
        /// The options of an object written in place, where the option holds one.
        let fields: [String: Field]?
    }

    /// The frontend release the schema was read from.
    let frontend: String
    /// The types the frontend can build, by what they are a type of: `card`, `badge`, `row`…
    let types: [String: [String]]
    let interfaces: [String: Interface]
    /// The lists of words an option can be one of, by the name the frontend gives the list.
    let unions: [String: [String]]

    static let current: FrontendSchema = SchemaFixture.decode("frontend-schema.json")

    /// The options of an interface that it declares itself, with those of the objects written in
    /// place inside them.
    func ownOptions(of name: String) -> Set<String> {
        Self.names(in: interfaces[name]?.fields ?? [:])
    }

    /// Every option a configuration of this interface can carry: its own and those of what it
    /// extends.
    func options(of name: String) -> Set<String> {
        var seen = Set<String>()
        return options(of: name, seen: &seen)
    }

    private func options(of name: String, seen: inout Set<String>) -> Set<String> {
        guard seen.insert(name).inserted, let interface = interfaces[name] else {
            return []
        }
        var result = Self.names(in: interface.fields)
        for parent in interface.extends {
            // `Omit<Base, "key">` and the like extend what they are written around.
            let base = parent.split(separator: "<").first.map(String.init) ?? parent
            result.formUnion(options(of: base, seen: &seen))
        }
        return result
    }

    private static func names(in fields: [String: Field]) -> Set<String> {
        fields.reduce(into: Set<String>()) { result, field in
            result.insert(field.key)
            result.formUnion(names(in: field.value.fields ?? [:]))
        }
    }
}
