import HADashboardUIKit
import SwiftUI

/// The SSDP browser (`ssdp-config-panel`), drawn the way the app's settings are: the devices
/// discovered over SSDP/UPnP, by search target, each with its name and the address of its
/// description, narrowed by the search. It follows the server for as long as it is shown. A
/// device opens its discovery information in a sheet.
public struct DashboardSSDPBrowserPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var list = DiscoveryList<SSDPDiscovery>()
    @State private var search: String
    @State private var shown: SSDPDiscovery?

    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        self._search = State(initialValue: query["search"] ?? "")
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    public var body: some View {
        let devices = list.items
            .filter { DiscoverySearch.matches(search, in: $0.searchText) }
            .sorted { ($0.searchTarget, $0.name) < ($1.searchTarget, $1.name) }
        List {
            Section {
                if devices.isEmpty {
                    Text(strings.ssdpNoDevices)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(devices) { device in
                    Button {
                        shown = device
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(device.name)
                                .foregroundStyle(Color(uiColor: .label))
                            Text(device.searchTarget)
                                .font(.footnote.monospaced())
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                            if let location = device.location {
                                Text(location)
                                    .font(.footnote)
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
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
        .navigationTitle(strings.ssdpTitle)
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $shown) { device in
            NavigationStack {
                DashboardSSDPDiscoveryView(device: device)
            }
            .modifier(host.surroundings())
        }
        .task {
            for await message in host.systemPagesEvents(.ssdpDiscovery) {
                list.apply(message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSSDPBrowserPage(host: DashboardSystemPagesPreviewHost())
    }
}
