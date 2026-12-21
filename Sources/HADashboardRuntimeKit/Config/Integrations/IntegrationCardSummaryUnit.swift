import Foundation

/// What an integration's card counts (`IntegrationCardSummaryUnit`).
public enum IntegrationCardSummaryUnit: String, CaseIterable, Sendable {
    case devices
    case services
    case entities
    case entries
}
