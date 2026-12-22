import Foundation

/// The query of a frontend address (`?search=zha&level=error&level=warning`), as the pages read
/// it with `URLSearchParams`: names with their values in the order they were written, a name
/// possibly more than once.
public struct SystemPagesQuery: Equatable, Sendable {
    public struct Item: Equatable, Sendable {
        public var name: String
        public var value: String

        public init(name: String, value: String) {
            self.name = name
            self.value = value
        }
    }

    public var items: [Item]

    public init(items: [Item] = []) {
        self.items = items
    }

    /// Reads what follows an address's `?`, percent-decoded, `+` read as a space.
    public init(_ query: String) {
        self.items = query.split(separator: "&").compactMap { pair in
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard let name = parts.first.flatMap({ Self.decode(String($0)) }), !name.isEmpty else {
                return nil
            }
            let value = parts.count > 1 ? Self.decode(String(parts[1])) ?? "" : ""
            return Item(name: name, value: value)
        }
    }

    public var isEmpty: Bool {
        items.isEmpty
    }

    /// The first value under a name, as `URLSearchParams.get`.
    public subscript(name: String) -> String? {
        items.first { $0.name == name }?.value
    }

    /// Every value under a name, as `URLSearchParams.getAll`.
    public func all(_ name: String) -> [String] {
        items.filter { $0.name == name }.map(\.value)
    }

    /// Adds a value under a name, unless it is `nil` or empty.
    public mutating func append(_ name: String, _ value: String?) {
        guard let value, !value.isEmpty else {
            return
        }
        items.append(Item(name: name, value: value))
    }

    /// The query written back, without its `?`; empty when there is nothing to write.
    public var string: String {
        items.map { "\(Self.encode($0.name))=\(Self.encode($0.value))" }.joined(separator: "&")
    }

    /// An address with the query after it.
    public func address(_ path: String) -> String {
        isEmpty ? path : "\(path)?\(string)"
    }

    /// Splits an address into its path, without a trailing slash, and its query.
    public static func split(_ address: String) -> (path: String, query: SystemPagesQuery) {
        let withoutFragment = address.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first
            .map(String.init) ?? address
        let parts = withoutFragment.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        var path = parts.first.map(String.init) ?? ""
        while path.count > 1, path.hasSuffix("/") {
            path.removeLast()
        }
        return (path, parts.count > 1 ? SystemPagesQuery(String(parts[1])) : SystemPagesQuery())
    }

    private static func decode(_ text: String) -> String? {
        text.replacingOccurrences(of: "+", with: " ").removingPercentEncoding
    }

    private static let allowed: CharacterSet = {
        var set = CharacterSet.alphanumerics
        set.insert(charactersIn: "-._~")
        return set
    }()

    private static func encode(_ text: String) -> String {
        text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text
    }
}
