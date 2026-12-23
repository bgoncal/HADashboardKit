import Foundation

/// What kinds of entities are called in a list of them (`computeEntityTypeNames`).
@MainActor
public struct DashboardEntityTypeNames {
    private let context: DashboardContext

    public init(context: DashboardContext) {
        self.context = context
    }

    /// The name of one kind by itself: its domain's, or its device class's.
    public func name(_ type: DashboardEntityType) -> String {
        let domain = Domain(rawValue: type.domain)
        guard let deviceClass = type.deviceClass else {
            let name = domain.map(context.presenter.domainName) ?? type.domain
            return name == type.domain ? context.presenter.integrationName(type.domain) : name
        }
        guard deviceClass != DashboardEntityType.noDeviceClass else {
            return context.strings.form.words.text("ui.components.filter-entity-types.no_device_class")
        }
        return domain.map { context.presenter.deviceClassName(deviceClass, domain: $0) } ?? deviceClass
    }

    /// The names of several, each saying its domain where another has the same name.
    public func names(_ types: [DashboardEntityType]) -> [DashboardEntityType: String] {
        let short = types.map(name)
        var names: [DashboardEntityType: String] = [:]
        for (type, name) in zip(types, short) {
            let isShared = short.filter { $0 == name }.count > 1
            let needsDomain = type.deviceClass != nil
                && (isShared || type.deviceClass == DashboardEntityType.noDeviceClass)
            names[type] = needsDomain ? "\(self.name(DashboardEntityType(domain: type.domain))) · \(name)" : name
        }
        return names
    }
}
