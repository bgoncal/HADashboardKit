import Foundation

/// A group of a blueprint's inputs under a title that folds away (`BlueprintInputSection`). The
/// values of its inputs are kept with the others', not under the section.
public struct BlueprintInputSection: Identifiable, Equatable, Sendable {
    public let key: String
    public let name: String?
    /// The section's icon by its Material Design name, `mdi:cog`.
    public let icon: String?
    public let description: String?
    /// Whether the section starts folded. One with an input that has to be filled in is open
    /// whatever this says.
    public let isCollapsed: Bool
    public let visible: HADashboardValue?
    public let inputs: [BlueprintInput]

    public var id: String {
        key
    }

    public init(
        key: String,
        name: String? = nil,
        icon: String? = nil,
        description: String? = nil,
        isCollapsed: Bool = false,
        visible: HADashboardValue? = nil,
        inputs: [BlueprintInput] = []
    ) {
        self.key = key
        self.name = name
        self.icon = icon
        self.description = description
        self.isCollapsed = isCollapsed
        self.visible = visible
        self.inputs = inputs
    }

    /// Reads a section as the server writes it, its inputs in the order of their keys.
    public init(key: String, value: HADashboardValue) {
        self.init(
            key: key,
            name: value["name"]?.stringValue,
            icon: value["icon"]?.stringValue,
            description: value["description"]?.stringValue,
            isCollapsed: value["collapsed"]?.boolValue ?? false,
            visible: value.objectValue?["visible"],
            inputs: Blueprint.sortedEntries(value.objectValue?["input"]).map { BlueprintInput(key: $0, value: $1) }
        )
    }

    /// What the section is called: its name, or its key when it has none.
    public var title: String {
        name.flatMap { $0.isEmpty ? nil : $0 } ?? key
    }

    /// Whether one of the section's inputs has to be filled in, which keeps it open.
    public var hasRequiredInput: Bool {
        inputs.contains { !$0.hasDefault }
    }
}
