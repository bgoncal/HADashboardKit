import Foundation

/// The keys backups are encrypted with (`generateEncryptionKey`): seven groups of four capital
/// letters and digits, joined by dashes.
public enum BackupEncryptionKey {
    static let characters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
    static let groupLength = 4
    static let groupCount = 7

    /// A new key. The system's generator is cryptographically secure, which a key has to be.
    public static func generate() -> String {
        var generator = SystemRandomNumberGenerator()
        return generate(using: &generator)
    }

    /// A new key drawn from `generator`.
    static func generate(using generator: inout some RandomNumberGenerator) -> String {
        (0 ..< groupCount).map { _ in
            String((0 ..< groupLength).map { _ in
                characters[Int.random(in: 0 ..< characters.count, using: &generator)]
            })
        }
        .joined(separator: "-")
    }
}
