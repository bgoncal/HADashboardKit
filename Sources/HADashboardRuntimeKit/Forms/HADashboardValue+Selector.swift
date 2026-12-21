import Foundation

extension HADashboardValue {
    /// What a selector option holds that may be written as one value or as a list of them: always
    /// a list, empty when there is nothing.
    func oneOrMany(_ key: String) -> [HADashboardValue] {
        guard let value = self[key] else {
            return []
        }
        return value.arrayValue ?? [value]
    }

    /// A flag of a selector's options, off when it was left out.
    func flag(_ key: String) -> Bool {
        self[key]?.boolValue ?? false
    }
}
