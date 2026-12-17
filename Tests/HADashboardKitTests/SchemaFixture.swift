import Foundation

/// Reads the fixtures and the package's own sources, which the schema tests check against each
/// other. Both are found from where this file is, so the tests need the checkout they run from.
enum SchemaFixture {
    private static let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    static let sources = tests.deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Sources/HADashboardKit")

    static func decode<Value: Decodable>(_ name: String) -> Value {
        let url = tests.appendingPathComponent("Fixtures").appendingPathComponent(name)
        do {
            return try JSONDecoder().decode(Value.self, from: Data(contentsOf: url))
        } catch {
            fatalError("\(name) cannot be read: \(error)")
        }
    }

    /// The text of a source file of the package, `nil` when there is no such file.
    static func source(_ path: String) -> String? {
        try? String(contentsOf: sources.appendingPathComponent(path), encoding: .utf8)
    }
}
