import Foundation

extension HADashboardValue {
    /// One of a fixed list of words an option can be, under `key`. A word this version of the
    /// package does not know reads as `unknown`, so that one new word in a configuration is not
    /// mistaken for the option having been left out.
    func word<Word: RawRepresentable>(_ key: String, unknown: Word) -> Word? where Word.RawValue == String {
        self[key]?.stringValue.map { Word(rawValue: $0) ?? unknown }
    }

    /// A list of such words under `key`, where one word alone is a list of one.
    func words<Word: RawRepresentable>(_ key: String, unknown: Word) -> [Word]? where Word.RawValue == String {
        self[key]?.stringArrayValue?.map { Word(rawValue: $0) ?? unknown }
    }
}
