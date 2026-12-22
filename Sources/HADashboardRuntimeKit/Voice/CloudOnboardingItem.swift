import Foundation

/// A part of Home Assistant Cloud the server tracks the introduction of (`ONBOARDING_ITEMS`).
public enum CloudOnboardingItem: String, CaseIterable, Sendable {
    case remote
    case backup
    case voice
    case streaming
    case unknown
}
