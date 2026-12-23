import HADashboardUIKit
import SwiftUI

/// The editor of an area that exists, in a sheet: what an area's page opens, and what the home
/// dashboard's "Edit area" opens over the area's view.
public struct RegistriesAreaEditorSheet<Host: DashboardRegistriesHost>: View {
    @ObservedObject private var host: Host
    private let areaId: String
    private let onDone: () -> Void
    private let onDeleted: () -> Void

    /// - Parameters:
    ///   - onDone: The server took the change.
    ///   - onDeleted: The area is gone, for what is behind the sheet to leave.
    public init(
        host: Host,
        areaId: String,
        onDone: @escaping () -> Void = {},
        onDeleted: @escaping () -> Void = {}
    ) {
        self.host = host
        self.areaId = areaId
        self.onDone = onDone
        self.onDeleted = onDeleted
    }

    public var body: some View {
        NavigationStack {
            RegistriesAreaEditorPage(host: host, areaId: areaId, onDone: onDone, onDeleted: onDeleted)
        }
        .modifier(host.surroundings())
    }
}

#Preview {
    RegistriesAreaEditorSheet(host: DashboardRegistriesPreviewHost(), areaId: "living_room")
        .environmentObject(DashboardConfigPreviewFixtures.context)
}
