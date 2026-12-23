import HADashboardKit

/// The visual editor of one configuration: the fields it asks for, what they start with, and how an
/// answer is written back.
///
/// A form knows some of a configuration's keys, never all of them. Only the keys a field changed are
/// written, onto the configuration as it was read, so what no field shows (a key nobody here knows, a
/// null, a feature of a custom card) stays as it was; and a form nobody touched gives back the very
/// configuration it was made from.
public struct DashboardConfigForm: Sendable {
    /// Where the frontend keeps the words of the fields: `card.tile`, `features.types.toggle`.
    public let wordBase: String
    public let tabs: [DashboardConfigFormTab]
    /// What the fields show: the configuration's values, with the defaults it leaves out.
    public let data: [String: HADashboardValue]

    private let original: [String: HADashboardValue]
    private let base: [String: HADashboardValue]
    private let finish: Finish?

    /// Puts what the fields say into the words of the configuration, after the changed keys were
    /// written under their own names.
    typealias Finish = @Sendable (
        _ config: inout [String: HADashboardValue],
        _ data: [String: HADashboardValue],
        _ changed: Set<String>
    ) -> Void

    /// - Parameters:
    ///   - base: The configuration with its old keys under their new names: what a change is written
    ///     onto. The configuration itself when it has none.
    ///   - defaults: What a field shows when the configuration says nothing.
    ///   - show: What a field shows in place of what the configuration says; `null` shows nothing.
    @MainActor
    init(
        _ source: DashboardConfigFormSource,
        words: String,
        base: [String: HADashboardValue]? = nil,
        defaults: [String: HADashboardValue] = [:],
        show: [String: HADashboardValue] = [:],
        tabs: [DashboardConfigFormTab],
        finish: Finish? = nil
    ) {
        let base = base ?? source.config
        var data = base
        for (key, value) in defaults where data[key] == nil {
            data[key] = value
        }
        for (key, value) in show {
            data[key] = value.isNull ? nil : value
        }
        self.wordBase = words
        self.tabs = tabs
        self.data = data
        self.original = source.config
        self.base = base
        self.finish = finish
    }

    /// The configuration once the fields say something else.
    public func applying(_ new: [String: HADashboardValue]) -> [String: HADashboardValue] {
        let changed = Set(new.keys).union(data.keys).filter { new[$0] != data[$0] }
        guard !changed.isEmpty else {
            return original
        }
        var config = base
        for key in changed {
            config[key] = new[key]
        }
        finish?(&config, new, changed)
        return config
    }

    public func tab(_ kind: DashboardConfigFormTabKind) -> DashboardConfigFormTab? {
        tabs.first { $0.kind == kind }
    }

    /// The first value a field of the form cannot show, `nil` when all can be.
    public var problem: DashboardConfigFormProblem? {
        for tab in tabs {
            if let problem = Self.problem(tab.fields, in: data) {
                return problem
            }
        }
        return nil
    }

    private static func problem(
        _ fields: [HADashboardFormField],
        in data: [String: HADashboardValue]
    ) -> DashboardConfigFormProblem? {
        for field in fields {
            guard field.children.isEmpty || !field.isFlattened else {
                if let problem = problem(field.children, in: data) {
                    return problem
                }
                continue
            }
            guard let value = data[field.name], !value.isNull else {
                continue
            }
            if !field.children.isEmpty {
                guard let object = value.objectValue else {
                    return DashboardConfigFormProblem(.wrongType(key: field.name, expected: .object, value: value))
                }
                if let problem = problem(field.children, in: object) {
                    return problem
                }
            } else if case let .selector(selector) = field.kind,
                      let expected = selector.mismatch(of: value) {
                return DashboardConfigFormProblem(.wrongType(key: field.name, expected: expected, value: value))
            }
        }
        return nil
    }
}
