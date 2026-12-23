import Foundation

/// What the dashboard editor says for a moment about what was just done.
public struct DashboardEditorToast: Equatable, Identifiable, Sendable {
    public let id = UUID()
    public let message: String
    /// Whether what was done can be undone from it.
    public let offersUndo: Bool

    /// How long it stays (`duration` of the frontend's toasts for what can be undone).
    public static let duration: TimeInterval = 8

    public init(message: String, offersUndo: Bool = false) {
        self.message = message
        self.offersUndo = offersUndo
    }
}
