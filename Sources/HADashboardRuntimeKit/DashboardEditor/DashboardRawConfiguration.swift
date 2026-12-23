import Foundation
import HADashboardKit

/// The configuration of a whole dashboard as text (`hui-editor`), and whether it can be saved.
public enum DashboardRawConfiguration {
    /// What is wrong with a text.
    public enum Problem: Error, Equatable, Sendable {
        /// Nothing is left of it, which stands for forgetting the dashboard's configuration.
        case empty
        /// It is not YAML, and why.
        case yaml(String)
        /// It is no dashboard (`lovelaceStruct`, `strategyStruct`), and why.
        case invalid(String)
    }

    private static let viewsKey = "views"
    private static let strategyKey = "strategy"
    private static let resourcesKey = "resources"

    public static func text(of configuration: HADashboardValue) -> String {
        AutomationYAML.string(from: configuration)
    }

    public static func result(of text: String) -> Result<HADashboardValue, Problem> {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .failure(.empty)
        }
        do {
            let value = try HADashboardValue(preservingYAML: text)
            return problem(of: value).map { .failure(.invalid($0)) } ?? .success(value)
        } catch let HADashboardParserError.invalidYAML(message) {
            return .failure(.yaml(message))
        } catch {
            return .failure(.yaml(error.localizedDescription))
        }
    }

    /// Whether saving a text would lose the comments in it (`hasComments` of `ha-yaml-editor`).
    public static func hasComments(_ text: String) -> Bool {
        text.range(of: "(^|\\s)#", options: .regularExpression) != nil
    }

    /// Resources used to be part of a dashboard, and are ignored there.
    public static func namesResources(_ configuration: HADashboardValue) -> Bool {
        configuration[resourcesKey].map { !$0.isNull } ?? false
    }

    private static func problem(of value: HADashboardValue) -> String? {
        guard value.objectValue != nil else {
            return "Expected an object"
        }
        if let strategy = value[strategyKey] {
            return strategy["type"]?.stringValue == nil ? "At path: strategy.type -- Expected a string" : nil
        }
        guard let views = value[viewsKey]?.arrayValue else {
            return "At path: views -- Expected an array value"
        }
        return views.firstIndex { $0.objectValue == nil }.map {
            "At path: views.\($0) -- Expected an object"
        }
    }
}
