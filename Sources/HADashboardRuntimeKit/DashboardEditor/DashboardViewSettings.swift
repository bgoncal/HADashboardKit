import Foundation
import HADashboardKit

/// What the dialog of a view knows beside its form (`hui-dialog-edit-view`, `hui-view-editor`).
public enum DashboardViewSettings {
    /// What is wrong with the address of a view (`_validatePath` of `hui-view-editor`).
    public enum PathProblem: String, CaseIterable, Sendable {
        case invalid
        case number
    }

    /// Why a view cannot be given the layout that was picked for it.
    public enum LayoutProblem: Equatable, Sendable {
        /// Its cards can be taken to a new view of sections (`card_to_section_convert`).
        case convertible
        /// A view of sections stays one (`section_to_card_not_supported`).
        case notSupported
    }

    /// What a new view starts as.
    public static let new: HADashboardValue = ["type": .string(HADashboardViewType.sections.rawValue)]

    /// How many sections a view puts beside each other, which the form of a section is told too.
    public static let maxColumnsKey = "max_columns"
    /// The keys that hold what is in a view.
    private static let sectionsKey = "sections"
    private static let cardsKey = "cards"

    /// The layout of a view by the name it has in the configuration, a custom one included.
    public static func typeName(of view: HADashboardValue) -> String {
        let type = HADashboardViewType(value: view)
        return type == .unknown ? view["type"]?.stringValue ?? "" : type.rawValue
    }

    /// The address of a view, checked. None at all is fine.
    public static func pathProblem(_ path: String?) -> PathProblem? {
        guard let path, !path.isEmpty else {
            return nil
        }
        let isAllowed = path.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
        guard isAllowed else {
            return .invalid
        }
        return Int(path) == nil ? nil : .number
    }

    /// The address a new view is given from its title (`slugify` in `hui-view-editor`).
    public static func path(forTitle title: String?) -> String {
        guard let title, !title.isEmpty else {
            return ""
        }
        let slug = DashboardSlug.slugify(title, delimiter: "-")
        return Int(slug) == nil ? slug : "view-\(slug)"
    }

    /// A new view whose address follows its title for as long as it is the one the title gave it.
    public static func suggestingPath(_ view: HADashboardValue, before: HADashboardValue) -> HADashboardValue {
        let title = view["title"]?.stringValue
        let old = before["title"]?.stringValue
        let path = view["path"]?.stringValue ?? ""
        guard title != old, path == before["path"]?.stringValue ?? "", path.isEmpty || path == self.path(forTitle: old)
        else {
            return view
        }
        let suggested = self.path(forTitle: title)
        var object = view.objectValue ?? [:]
        object["path"] = suggested.isEmpty ? nil : .string(suggested)
        return .object(object)
    }

    /// Whether what is in a view can be shown with the layout it was given.
    ///
    /// - Parameter original: the view as it is on the dashboard, `nil` for a new one.
    public static func layoutProblem(_ view: HADashboardValue, original: HADashboardValue?) -> LayoutProblem? {
        guard let original, original["strategy"] == nil else {
            return nil
        }
        let sections = HADashboardViewType.sections.rawValue
        switch (typeName(of: original) == sections, typeName(of: view) == sections) {
        case (false, true): return hasContent(original, cardsKey) ? .convertible : nil
        case (true, false): return hasContent(original, sectionsKey) ? .notSupported : nil
        default: return nil
        }
    }

    /// The new view of sections a view of cards is converted to: its cards are there to be moved into
    /// sections, and the view it came from stays (`_convertToSection`).
    public static func converted(_ view: HADashboardValue) -> HADashboardValue {
        var object = view.objectValue ?? [:]
        object["type"] = .string(HADashboardViewType.sections.rawValue)
        object[sectionsKey] = [DashboardDocument.defaultSection(heading: nil)]
        object["path"] = nil
        object["panel"] = nil
        return .object(object)
    }

    /// The view as it is saved. One that is new, or that got another layout, starts with the list its
    /// layout draws; any other is saved as it was written.
    public static func saved(_ view: HADashboardValue, original: HADashboardValue?) -> HADashboardValue {
        guard var object = view.objectValue, object["strategy"] == nil,
              original.map({ typeName(of: $0) != typeName(of: view) }) ?? true
        else {
            return view
        }
        let isSections = typeName(of: view) == HADashboardViewType.sections.rawValue
        if isSections, !hasContent(view, sectionsKey) {
            object[sectionsKey] = [DashboardDocument.defaultSection(heading: nil)]
        } else if !isSections, !hasContent(view, cardsKey) {
            object[cardsKey] = .array([])
        }
        let other = isSections ? cardsKey : sectionsKey
        if !hasContent(view, other) {
            object[other] = nil
        }
        return .object(object)
    }

    /// The background of a view as its form shows it (`hui-view-background-editor`): the address in a
    /// CSS `url()`, or an image with what is not said about it at the frontend's defaults.
    public static func background(_ value: HADashboardValue?) -> [String: HADashboardValue] {
        var background: [String: HADashboardValue] = ["alignment": "center", "size": "cover"]
        if let own = value?.objectValue {
            background["opacity"] = 100
            background["repeat"] = "no-repeat"
            background["attachment"] = "scroll"
            background.merge(own) { _, own in own }
            if let image = own["image"]?.stringValue {
                background["image"] = ["media_content_id": .string(image)]
            }
            return background
        }
        background["opacity"] = 33
        background["repeat"] = "repeat"
        background["attachment"] = "fixed"
        if let image = value?.stringValue.flatMap(address(inCSS:)) {
            background["image"] = ["media_content_id": .string(image)]
        }
        return background
    }

    /// Whether somebody sees a view in the navigation (`hui-view-visibility-editor`).
    public static func isVisible(_ view: HADashboardValue, to userId: String) -> Bool {
        guard let visible = view["visible"] else {
            return true
        }
        if let isVisible = visible.boolValue {
            return isVisible
        }
        return visible.arrayValue?.contains { $0["user"]?.stringValue == userId } ?? true
    }

    /// The view shown to somebody, or no longer: from then on it names everybody it is shown to.
    ///
    /// - Parameter users: everybody who can sign in; somebody who no longer can is not named any more.
    public static func setting(
        _ view: HADashboardValue,
        isVisible: Bool,
        to userId: String,
        users: [String]
    ) -> HADashboardValue {
        var shown = view["visible"]?.arrayValue ?? users
            .filter { self.isVisible(view, to: $0) }
            .map { ["user": .string($0)] }
        shown.removeAll { $0["user"]?.stringValue == userId }
        if isVisible {
            shown.append(["user": .string(userId)])
        }
        return view.setting("visible", to: .array(shown.filter { entry in
            entry["user"]?.stringValue.map(users.contains) ?? false
        }))
    }

    private static func address(inCSS css: String) -> String? {
        guard let start = css.range(of: "url("), let end = css[start.upperBound...].firstIndex(of: ")") else {
            return nil
        }
        let address = css[start.upperBound ..< end].trimmingCharacters(in: CharacterSet(charactersIn: "'\" "))
        return address.isEmpty ? nil : address
    }

    private static func hasContent(_ view: HADashboardValue, _ key: String) -> Bool {
        view[key]?.arrayValue?.isEmpty == false
    }
}
