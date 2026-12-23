import Foundation

/// What of the crop's selection is dragged: one of its corners or edges.
public enum RegistriesPictureHandle: String, CaseIterable, Sendable {
    case topLeading = "nw-resize"
    case top = "n-resize"
    case topTrailing = "ne-resize"
    case trailing = "e-resize"
    case bottomTrailing = "se-resize"
    case bottom = "s-resize"
    case bottomLeading = "sw-resize"
    case leading = "w-resize"

    /// Which side of the selection it moves: -1 for the left one, 1 for the right one, 0 for neither.
    public var horizontal: Double {
        switch self {
        case .topLeading, .leading, .bottomLeading: -1
        case .top, .bottom: 0
        case .topTrailing, .trailing, .bottomTrailing: 1
        }
    }

    /// Which side of the selection it moves: -1 for the top one, 1 for the bottom one, 0 for neither.
    public var vertical: Double {
        switch self {
        case .topLeading, .top, .topTrailing: -1
        case .leading, .trailing: 0
        case .bottomLeading, .bottom, .bottomTrailing: 1
        }
    }

    public var isCorner: Bool {
        horizontal != 0 && vertical != 0
    }
}
