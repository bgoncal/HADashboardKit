import HADashboardUIKit
import SwiftUI

/// The page of one of the registries' slice's addresses: all the app needs to draw what a
/// ``RegistriesRoute`` reads from an address. It is pushed, or put in a sheet's stack, under the
/// system's bar.
public struct RegistriesRouteView<Host: DashboardRegistriesHost>: View {
    @ObservedObject private var host: Host
    private let route: RegistriesRoute

    public init(route: RegistriesRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        // Each page erased: one switch over this many generic pages is slow to type-check and
        // deep on the stack.
        page
    }

    private var page: AnyView {
        switch route {
        case .areas:
            AnyView(RegistriesAreasPage(host: host))
        case let .area(areaId):
            AnyView(RegistriesAreaPage(host: host, areaId: areaId))
        case .labels:
            AnyView(RegistriesLabelsPage(host: host))
        case let .categories(scope):
            AnyView(RegistriesCategoriesPage(host: host, scope: scope))
        case .tags:
            AnyView(RegistriesTagsPage(host: host))
        case .people:
            AnyView(RegistriesPeoplePage(host: host))
        case let .person(personId):
            AnyView(RegistriesPeoplePage(host: host, personId: personId))
        case .zones:
            AnyView(RegistriesZonesPage(host: host))
        case .newZone:
            AnyView(RegistriesZonesPage(host: host, opening: .new))
        case let .zone(entityId):
            AnyView(RegistriesZonesPage(host: host, opening: .zone(entityId: entityId)))
        case .users:
            AnyView(RegistriesUsersPage(host: host))
        case let .device(deviceId):
            AnyView(RegistriesDevicePage(host: host, deviceId: deviceId))
        case let .integration(domain):
            AnyView(RegistriesIntegrationPage(host: host, domain: domain))
        case let .addIntegration(domain, _):
            if let domain {
                AnyView(DashboardDataEntryFlowPage(host: host, start: .config(handler: domain)))
            } else {
                AnyView(DashboardAddIntegrationPage(host: host))
            }
        case .applicationCredentials:
            AnyView(RegistriesApplicationCredentialsPage(host: host))
        case let .addHelper(domain):
            AnyView(RegistriesHelpersAddPage(host: host, domain: domain))
        case let .entitySettings(entityId):
            AnyView(RegistriesEntitySettingsPage(host: host, entityId: entityId))
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesRouteView(route: .labels, host: DashboardRegistriesPreviewHost())
    }
}
