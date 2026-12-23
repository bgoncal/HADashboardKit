import HADashboardKit

/// Something in one of a dashboard's lists, with where it is.
public struct DashboardDocumentItem: Identifiable, Equatable, Sendable {
    public let path: DashboardConfigPath
    public let value: HADashboardValue

    public init(path: DashboardConfigPath, value: HADashboardValue) {
        self.path = path
        self.value = value
    }

    public var id: DashboardConfigPath {
        path
    }
}

public extension DashboardDocument {
    /// What a list holds, where it is in it. A place that holds nothing is left out, as nothing can be
    /// drawn there, and stays in the configuration.
    func items(in list: DashboardConfigPath) -> [DashboardDocumentItem] {
        let values = (try? value(at: list))?.arrayValue ?? []
        return values.enumerated().filter { $0.element != .null }.map { index, value in
            DashboardDocumentItem(path: list.appending(.index(index)), value: value)
        }
    }
}
