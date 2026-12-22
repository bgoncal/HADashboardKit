import Foundation

/// The discovery browsers' search: an item is kept when every word typed is found in one of its
/// columns, whatever the case.
public enum DiscoverySearch {
    public static func matches(_ search: String, in columns: [String]) -> Bool {
        let words = search.lowercased().split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else {
            return true
        }
        let columns = columns.map { $0.lowercased() }
        return words.allSatisfy { word in columns.contains { $0.contains(word) } }
    }
}
