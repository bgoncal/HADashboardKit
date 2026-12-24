import Foundation

/// A time of day as an automation writes it: "08:00:00", or the entity whose state is one.
enum AutomationTime {
    /// Whether what is written names an entity (`input_datetime.wake_up`) rather than a time or a
    /// template.
    static func isEntity(_ written: String) -> Bool {
        written.contains(".") && !written.contains(":") && !written.contains("{")
    }

    /// The seconds since midnight of a time written in figures (`literalTimeToSeconds`).
    static func seconds(_ written: String) -> Int? {
        let written = written.split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
        let parts = written.compactMap { $0 }
        guard (2...3).contains(written.count), parts.count == written.count else {
            return nil
        }
        return parts[0] * 3600 + parts[1] * 60 + (parts.count == 3 ? parts[2] : 0)
    }
}
