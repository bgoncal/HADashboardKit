import HADashboardUIKit
import SwiftUI

/// The home information page of Home Assistant's settings (`ha-config-section-general`), drawn the
/// way the app's settings are: the home's name, its location and its regional settings. It only
/// shows them: they are changed on the server.
public struct DashboardGeneralPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<CoreConfiguration>.loading

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(configuration):
                list(configuration)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.generalTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await load()
        }
    }

    private func list(_ configuration: CoreConfiguration) -> some View {
        List {
            Section(strings.generalHomeName) {
                row(strings.generalName, configuration.locationName)
            }
            Section {
                row(strings.generalLatitude, configuration.latitude.map { $0.formatted(.number.locale(locale)) })
                row(strings.generalLongitude, configuration.longitude.map { $0.formatted(.number.locale(locale)) })
            } header: {
                Text(strings.generalLocation)
            } footer: {
                Text(strings.generalEditLocationDescription)
            }
            Section {
                row(strings.generalTimeZone, configuration.timeZone)
                row(strings.generalElevation, configuration.elevation.map {
                    "\($0.formatted(.number.locale(locale))) \(strings.generalElevationMeters)"
                })
                LabeledContent {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(
                            configuration.isMetric ? strings.generalUnitSystemMetric : strings
                                .generalUnitSystemUSCustomary
                        )
                        Text(configuration.isMetric ? strings.generalMetricExample : strings.generalUSCustomaryExample)
                            .font(.footnote)
                    }
                } label: {
                    Text(strings.generalUnitSystem)
                }
                row(strings.generalCurrency, configuration.currency.map(currencyName))
                row(strings.generalCountry, configuration.country.map {
                    locale.localizedString(forRegionCode: $0) ?? $0
                })
                row(strings.generalLanguage, configuration.language.map {
                    locale.localizedString(forIdentifier: $0) ?? $0
                })
            } header: {
                Text(strings.generalRegion)
            } footer: {
                if configuration.isConfiguredInYAML {
                    Text(strings.generalEditRequiresStorage)
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await load()
        }
    }

    /// "Euro (EUR)", as the frontend's currency picker names one.
    private func currencyName(_ code: String) -> String {
        guard let name = locale.localizedString(forCurrencyCode: code) else {
            return code
        }
        return "\(name) (\(code))"
    }

    private func row(_ title: String, _ value: String?) -> some View {
        LabeledContent(title, value: value ?? "—")
    }

    private func load() async {
        switch await host.system(.coreConfiguration) {
        case let .success(value):
            state = .loaded(CoreConfiguration(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardGeneralPage(host: DashboardPanelsPreviewHost())
    }
}
