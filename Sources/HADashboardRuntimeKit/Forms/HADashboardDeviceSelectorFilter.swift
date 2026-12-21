import Foundation

/// Which devices a selector offers: those of an integration, a manufacturer, a model. The
/// frontend's `DeviceSelectorFilter`.
public struct HADashboardDeviceSelectorFilter: Equatable, Sendable {
    public let integration: String?
    public let manufacturer: String?
    public let model: String?
    public let modelId: String?

    public init(integration: String? = nil, manufacturer: String? = nil, model: String? = nil, modelId: String? = nil) {
        self.integration = integration
        self.manufacturer = manufacturer
        self.model = model
        self.modelId = modelId
    }

    init(_ value: HADashboardValue) {
        self.init(
            integration: value["integration"]?.stringValue,
            manufacturer: value["manufacturer"]?.stringValue,
            model: value["model"]?.stringValue,
            modelId: value["model_id"]?.stringValue
        )
    }

    /// Whether a device is one the filter lets through, from what is known of it. What is not known
    /// is not held against it.
    public func matches(integrations: [String]?, manufacturer: String?, model: String?) -> Bool {
        if let integration, let integrations, !integrations.contains(integration) {
            return false
        }
        if let wanted = self.manufacturer, let manufacturer, wanted != manufacturer {
            return false
        }
        if let wanted = self.model, let model, wanted != model {
            return false
        }
        return true
    }
}
