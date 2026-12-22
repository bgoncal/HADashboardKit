import HADashboardUIKit
import SwiftUI

/// The Zeroconf browser (`zeroconf-config-panel`), drawn the way the app's settings are: the
/// services discovered over mDNS, by name, each with its type, addresses and port, narrowed by
/// the search. It follows the server for as long as it is shown. A service opens its discovery
/// information in a sheet.
public struct DashboardZeroconfBrowserPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var list = DiscoveryList<ZeroconfDiscovery>()
    @State private var search: String
    @State private var shown: ZeroconfDiscovery?

    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        self._search = State(initialValue: query["search"] ?? "")
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    public var body: some View {
        let services = list.items
            .filter { DiscoverySearch.matches(search, in: $0.searchText) }
            .sorted { $0.fullName < $1.fullName }
        List {
            Section {
                if services.isEmpty {
                    Text(strings.zeroconfNoDevices)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(services) { service in
                    Button {
                        shown = service
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(service.name)
                                .foregroundStyle(Color(uiColor: .label))
                            Text(service.type)
                                .font(.footnote.monospaced())
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                            HStack(alignment: .firstTextBaseline) {
                                Text(service.ipAddresses.joined(separator: ", "))
                                Spacer(minLength: 8)
                                if let port = service.port {
                                    Text(String(port))
                                }
                            }
                            .font(.footnote)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $search, prompt: Text(strings.search))
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .navigationTitle(strings.zeroconfTitle)
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $shown) { service in
            NavigationStack {
                DashboardZeroconfDiscoveryView(service: service)
            }
            .modifier(host.surroundings())
        }
        .task {
            for await message in host.systemPagesEvents(.zeroconfDiscovery) {
                list.apply(message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardZeroconfBrowserPage(host: DashboardSystemPagesPreviewHost())
    }
}
