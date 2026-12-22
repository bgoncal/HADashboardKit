import Foundation

/// What a blueprint's `input` holds under one key: an input, or a section of them.
public enum BlueprintInputEntry: Identifiable, Equatable, Sendable {
    case input(BlueprintInput)
    case section(BlueprintInputSection)

    public var id: String {
        switch self {
        case let .input(input): input.key
        case let .section(section): section.key
        }
    }

    /// The inputs the entry asks for: itself, or its section's.
    public var inputs: [BlueprintInput] {
        switch self {
        case let .input(input): [input]
        case let .section(section): section.inputs
        }
    }
}
