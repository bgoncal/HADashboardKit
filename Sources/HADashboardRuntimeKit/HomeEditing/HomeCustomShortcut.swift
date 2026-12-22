import Foundation

/// A link the user added to the home overview's row of shortcuts (`CustomShortcutItem`).
public struct HomeCustomShortcut: Equatable, Sendable {
    /// Where it leads, as an address of the frontend's.
    public var path: String
    public var label: String?
    /// The icon by its Material Design name, `mdi:link`.
    public var icon: String?
    /// The name of a theme colour, or a colour written as CSS writes one.
    public var color: String?

    public init(path: String, label: String? = nil, icon: String? = nil, color: String? = nil) {
        self.path = path
        self.label = label
        self.icon = icon
        self.color = color
    }

    /// The shortcut a saved item is: `nil` for one that is not a link, or has no address.
    public init?(_ value: HADashboardValue) {
        guard value["type"]?.stringValue == "custom", let path = value["path"]?.stringValue else {
            return nil
        }
        self.init(
            path: path,
            label: value["label"]?.stringValue,
            icon: value["icon"]?.stringValue,
            color: value["color"]?.stringValue
        )
    }

    /// The item as the shortcut's editor saves it (`dialog-edit-shortcut`'s `_save`): a label, an
    /// icon or a colour left empty is not written at all.
    public var value: HADashboardValue {
        var fields: [String: HADashboardValue] = ["type": "custom", "path": .string(path)]
        fields["label"] = label.flatMap { $0.isEmpty ? nil : .string($0) }
        fields["icon"] = icon.flatMap { $0.isEmpty ? nil : .string($0) }
        fields["color"] = color.flatMap { $0.isEmpty ? nil : .string($0) }
        return .object(fields)
    }
}
