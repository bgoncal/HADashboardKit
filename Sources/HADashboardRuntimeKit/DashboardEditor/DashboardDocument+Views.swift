import HADashboardKit

/// The edits of views and of the dashboard itself (`src/panels/lovelace/editor/config-util.ts`).
public extension DashboardDocument {
    var views: [HADashboardValue] {
        raw["views"]?.arrayValue ?? []
    }

    /// Whether a strategy makes the whole dashboard, which is then edited by taking control of it.
    var isMadeByStrategy: Bool {
        raw["strategy"] != nil
    }

    /// How a view lays out its content, `nil` when there is no such view.
    func viewType(at index: Int) -> HADashboardViewType? {
        views.indices.contains(index) ? HADashboardViewType(value: views[index]) : nil
    }

    /// The title above the views.
    var title: String? {
        raw["title"]?.stringValue
    }

    /// The title changed (`_editLovelace` of `hui-root`); an empty one is taken out.
    func settingTitle(_ title: String?) throws -> DashboardDocument {
        try updating(["title"]) { _ in title.flatMap { $0.isEmpty ? nil : .string($0) } }
    }

    /// `addView`.
    ///
    /// - Parameter tolerantPath: Gives the view another address when it has one that is taken,
    ///   instead of refusing it.
    func addingView(_ view: HADashboardValue, tolerantPath: Bool = false) throws -> DashboardDocument {
        guard let path = view["path"]?.stringValue, !path.isEmpty, isViewPathTaken(path) else {
            return try appending(view, to: ["views"])
        }
        guard tolerantPath, var object = view.objectValue else {
            throw DashboardConfigEditError.sameViewPath(path)
        }
        var number = 2
        while isViewPathTaken("\(path)-\(number)") {
            number += 1
        }
        object["path"] = .string("\(path)-\(number)")
        return try appending(.object(object), to: ["views"])
    }

    /// `replaceView`.
    func replacingView(at index: Int, with view: HADashboardValue) throws -> DashboardDocument {
        if let path = view["path"]?.stringValue, !path.isEmpty, isViewPathTaken(path, except: index) {
            throw DashboardConfigEditError.sameViewPath(path)
        }
        return try setting(view, at: .view(index))
    }

    /// `moveView`.
    func movingView(from: Int, to: Int) throws -> DashboardDocument {
        try moving(.view(from), to: .view(to))
    }

    /// `deleteView`.
    func deletingView(at index: Int) throws -> DashboardDocument {
        try deleting(.view(index))
    }

    /// `moveViewToDashboard`: this dashboard without the view, and the other with it.
    func movingView(
        at index: Int,
        toDashboard other: DashboardDocument
    ) throws -> (from: DashboardDocument, to: DashboardDocument) {
        guard let view = try value(at: .view(index)) else {
            throw DashboardConfigEditError.nothingToMove(.view(index))
        }
        return try (deletingView(at: index), other.addingView(view, tolerantPath: true))
    }

    /// Whether another view has the address.
    func isViewPathTaken(_ path: String, except index: Int? = nil) -> Bool {
        views.enumerated().contains { $0.offset != index && $0.element["path"]?.stringValue == path }
    }

    /// `indexAfterMove`: where something ends up when another thing of its list is moved.
    static func index(_ index: Int, afterMovingFrom from: Int, to: Int) -> Int {
        if index == from {
            return to
        }
        if from < index, index <= to {
            return index - 1
        }
        if to <= index, index < from {
            return index + 1
        }
        return index
    }
}
