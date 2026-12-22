import Foundation

/// `use_blueprint` of an automation or script made from a blueprint: which one, and what was
/// answered for its inputs.
public struct AutomationBlueprintUse: Equatable, Sendable {
    public var path: String
    public var input: [String: HADashboardValue]

    public init(path: String, input: [String: HADashboardValue] = [:]) {
        self.path = path
        self.input = input
    }

    public init?(_ value: HADashboardValue?) {
        guard let value, value.objectValue != nil else {
            return nil
        }
        self.init(path: value["path"]?.stringValue ?? "", input: value["input"]?.objectValue ?? [:])
    }

    /// As it is written: `input` left out when nothing was answered.
    public var value: HADashboardValue {
        input.isEmpty ? ["path": .string(path)] : ["path": .string(path), "input": .object(input)]
    }
}
