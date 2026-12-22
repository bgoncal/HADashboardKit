import Foundation

/// What was said in a pipeline's run, by the user or by the assistant.
public struct PipelineRunMessage: Equatable, Sendable {
    public var isFromUser: Bool
    public var text: String

    public init(isFromUser: Bool, text: String) {
        self.isFromUser = isFromUser
        self.text = text
    }
}
