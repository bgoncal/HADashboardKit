import Foundation
import HADashboardKit

/// The settings of a view as its form edits them (`hui-dialog-edit-view`, `hui-view-editor`). Whatever
/// else the view has is kept as it was.
public struct DashboardViewDraft: Equatable, Sendable {
    /// What is wrong with the address of a view (`_validatePath` of `hui-view-editor`).
    public enum PathProblem: String, CaseIterable, Sendable {
        case invalid
        case number
    }

    public var title: String
    public var icon: String?
    public var path: String
    public var theme: String?
    public var type: HADashboardViewType
    public var showsIconAndTitle: Bool
    public var isSubview: Bool
    public var maxColumns: Int
    public var isDense: Bool
    public var hasTopMargin: Bool

    private let raw: HADashboardValue
    private let isNew: Bool
    private let originalType: HADashboardViewType

    /// - Parameter view: the view as it is configured, `nil` for a new one, which is one of sections.
    public init(view: HADashboardValue? = nil) {
        let raw = view ?? ["type": "sections"]
        self.raw = raw
        isNew = view == nil
        title = raw["title"]?.stringValue ?? ""
        icon = raw["icon"]?.stringValue
        path = raw["path"]?.stringValue ?? ""
        theme = raw["theme"]?.stringValue
        originalType = HADashboardViewType(value: raw)
        type = originalType
        showsIconAndTitle = raw["show_icon_and_title"]?.boolValue ?? false
        isSubview = raw["subview"]?.boolValue ?? false
        maxColumns = raw["max_columns"]?.intValue ?? HADashboardView.defaultMaxColumns
        isDense = raw["dense_section_placement"]?.boolValue ?? false
        hasTopMargin = raw["top_margin"]?.boolValue ?? false
    }

    /// The layouts the view can be given. A view of sections cannot become one of cards, nor the other
    /// way around: that is a view of its own (`section_to_card_not_supported`).
    public var typeChoices: [HADashboardViewType] {
        let cards: [HADashboardViewType] = [.masonry, .sidebar, .panel]
        if isNew {
            return [.sections] + cards
        }
        switch originalType {
        case .sections: return hasContent("sections") ? [.sections] : [.sections] + cards
        case .unknown: return []
        default: return hasContent("cards") ? cards : [.sections] + cards
        }
    }

    public var pathProblem: PathProblem? {
        guard !path.isEmpty else {
            return nil
        }
        let isAllowed = path.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
        guard isAllowed else {
            return .invalid
        }
        return Int(path) == nil ? nil : .number
    }

    /// The address a new view is given from its title (`slugify` in `hui-view-editor`).
    public static func path(forTitle title: String) -> String {
        guard !title.isEmpty else {
            return ""
        }
        let slug = DashboardSlug.slugify(title, delimiter: "-")
        return Int(slug) == nil ? slug : "view-\(slug)"
    }

    /// The view as it is saved. Only what the form changed is written, so an option the view did not
    /// have is not added at its default.
    public var value: HADashboardValue {
        let before = DashboardViewDraft(view: raw)
        var object = raw.objectValue ?? [:]
        func set(_ key: String, _ value: HADashboardValue?, changed: Bool) {
            if changed {
                object[key] = value
            }
        }
        set("title", title.isEmpty ? nil : .string(title), changed: title != before.title)
        set("icon", icon.flatMap { $0.isEmpty ? nil : .string($0) }, changed: icon != before.icon)
        set("path", path.isEmpty ? nil : .string(path), changed: path != before.path)
        set("theme", theme.flatMap { $0.isEmpty ? nil : .string($0) }, changed: theme != before.theme)
        set(
            "show_icon_and_title",
            showsIconAndTitle ? .bool(true) : nil,
            changed: showsIconAndTitle != before.showsIconAndTitle
        )
        set("subview", isSubview ? .bool(true) : nil, changed: isSubview != before.isSubview)
        if type != before.type {
            object["type"] = .string(type.rawValue)
            // The old spelling of a panel view, which would still make it one.
            object["panel"] = nil
        }
        if type == .sections {
            set("max_columns", .number(Double(maxColumns)), changed: maxColumns != before.maxColumns)
            set("dense_section_placement", isDense ? .bool(true) : nil, changed: isDense != before.isDense)
            set("top_margin", hasTopMargin ? .bool(true) : nil, changed: hasTopMargin != before.hasTopMargin)
        } else if type != before.type {
            for key in ["max_columns", "dense_section_placement", "top_margin"] {
                object[key] = nil
            }
        }
        if object["strategy"] == nil, isNew || type != before.type {
            if type == .sections, !hasContent("sections") {
                object["sections"] = [DashboardDocument.defaultSection(heading: nil)]
            } else if type != .sections, !hasContent("cards") {
                object["cards"] = .array([])
            }
            object[type == .sections ? "cards" : "sections"] = nil
        }
        return .object(object)
    }

    private func hasContent(_ key: String) -> Bool {
        raw[key]?.arrayValue?.isEmpty == false
    }
}
