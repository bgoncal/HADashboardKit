import SwiftUI

/// Where a row of the settings that leads to another of their pages goes, by the page's address
/// on the server (`/config/logs`). The host knows which pages it draws: those it hands back are
/// pushed; for any other, the row says the page has no native version yet.
public struct DashboardConfigDestination {
    private let destination: @MainActor (String) -> AnyView?

    public init(_ destination: @escaping @MainActor (_ path: String) -> AnyView?) {
        self.destination = destination
    }

    /// The page at an address, when the host draws it.
    @MainActor
    public func callAsFunction(_ path: String) -> AnyView? {
        destination(path)
    }

    /// No page anywhere: what previews and tests are given.
    public static let none = DashboardConfigDestination { _ in nil }
}
