import Foundation

/// The Supervisor's word on an app's saved options, asked before it is started
/// (`validateHassioAddonOption`).
public struct AppOptionsValidation: Equatable, Sendable {
    public var isValid: Bool
    public var message: String

    public init(value: HADashboardValue) {
        self.isValid = value["valid"]?.boolValue ?? false
        self.message = value["message"]?.stringValue ?? ""
    }

    /// What the page says of options that are not valid: the message up to what the Supervisor
    /// got (`validate.message.split(" Got ")[0]`).
    public var summary: String {
        message.components(separatedBy: " Got ").first ?? message
    }
}
