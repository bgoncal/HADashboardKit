import Foundation

extension HADashboardValue {
    /// One of a fixed list of words under `key`, as the machine's models read them: a word this
    /// version does not know reads as `unknown`, a missing one as `nil`.
    func machineWord<Word: RawRepresentable>(_ key: String, unknown: Word) -> Word? where Word.RawValue == String {
        self[key]?.stringValue.map { Word(rawValue: $0) ?? unknown }
    }
}
