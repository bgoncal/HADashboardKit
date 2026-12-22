import Foundation

/// The keys the frontend keeps for everyone under (`FrontendSystemData`) that the editors of the
/// home dashboard and of its summaries read and save.
public enum HomeEditingSystemDataKey: String, CaseIterable, Sendable {
    /// The home dashboard: its favourites, its shortcuts and what it hides (`HomeFrontendSystemData`).
    case home
    /// The security summary: its alerts, its favourites and what it hides.
    case security
    /// What onboarding left, which says whether the home dashboard is new to the server.
    case core
}
