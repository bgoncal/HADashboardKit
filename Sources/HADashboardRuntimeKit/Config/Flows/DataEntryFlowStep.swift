import Foundation

/// A step of a data entry flow, as the server answers each one: the frontend's
/// `DataEntryFlowStep`, whichever its type, with what that type carries.
public struct DataEntryFlowStep: Equatable, Sendable {
    public let type: DataEntryFlowStepType
    public let flowId: String
    /// The integration the flow is for.
    public let handler: String
    public let stepId: String?
    /// The integration whose words the step is said in, when it is not the handler's.
    public let translationDomain: String?
    public let descriptionPlaceholders: [String: String]
    /// `form`: the fields.
    public let dataSchema: [HADashboardFormField]
    /// `form`: what was wrong with what was sent, by field, `base` for the form as a whole.
    public let errors: [String: String]
    /// `form`: whether this is the last step: `false` says the button goes on rather than submits.
    public let lastStep: Bool?
    /// `form`: the integration whose preview the step shows.
    public let preview: String?
    /// `menu`: the options' keys, in order.
    public let menuOptions: [String]
    /// `menu`: what the options are called when the server names them itself.
    public let menuOptionLabels: [String: String]
    public let sortsMenu: Bool
    /// `progress`: what the server is doing.
    public let progressAction: String?
    /// `external`: the website to finish on.
    public let url: URL?
    /// `abort`: why the flow stopped.
    public let reason: String?
    /// `create_entry`: what was made.
    public let title: String?
    /// `create_entry`: the key of what to say about it.
    public let createEntryDescription: String?
    /// `create_entry`: what was made, as the server describes it (an entry, a repaired issue).
    public let result: HADashboardValue?
    /// `create_entry` and `abort`: the flow that follows this one.
    public let nextFlow: (type: DataEntryFlowType, flowId: String)?
    /// The step as it was answered.
    public let raw: HADashboardValue

    /// Reads a step as the server answers it. `nil` when it is not a mapping.
    public init?(_ value: HADashboardValue) {
        guard value.objectValue != nil else {
            return nil
        }
        self.type = value["type"]?.stringValue.map { DataEntryFlowStepType(rawValue: $0) ?? .unknown } ?? .unknown
        self.flowId = value["flow_id"]?.stringValue ?? ""
        self.handler = value["handler"]?.stringValue ?? ""
        self.stepId = value["step_id"]?.stringValue
        self.translationDomain = value["translation_domain"]?.stringValue
        self.descriptionPlaceholders = value["description_placeholders"]?.objectValue?
            .compactMapValues(\.stringValue) ?? [:]
        self.dataSchema = HADashboardFormField.fields(value["data_schema"])
        self.errors = value["errors"]?.objectValue?.compactMapValues(\.stringValue) ?? [:]
        self.lastStep = value["last_step"]?.boolValue
        self.preview = value["preview"]?.stringValue
        if let mapping = value["menu_options"]?.objectValue {
            // A mapping's order is not kept; its keys are sorted to be the same every time.
            self.menuOptions = mapping.keys.sorted()
            self.menuOptionLabels = mapping.compactMapValues(\.stringValue)
        } else {
            self.menuOptions = value["menu_options"]?.stringArrayValue ?? []
            self.menuOptionLabels = [:]
        }
        self.sortsMenu = value["sort"]?.boolValue ?? false
        self.progressAction = value["progress_action"]?.stringValue
        self.url = value["url"]?.stringValue.flatMap(URL.init(string:))
        self.reason = value["reason"]?.stringValue
        self.title = value["title"]?.stringValue
        self.createEntryDescription = value["description"]?.stringValue
        self.result = value["result"]
        if let next = value["next_flow"]?.arrayValue, next.count == 2, let type = next[0].stringValue,
           let flowId = next[1].stringValue {
            self.nextFlow = (DataEntryFlowType(rawValue: type) ?? .unknown, flowId)
        } else {
            self.nextFlow = nil
        }
        self.raw = value
    }

    /// The integration whose words the step is said in.
    public var wordsDomain: String {
        translationDomain ?? handler
    }

    public static func == (lhs: DataEntryFlowStep, rhs: DataEntryFlowStep) -> Bool {
        lhs.raw == rhs.raw
    }
}
