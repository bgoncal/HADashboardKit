import Foundation

/// The address of something in a dashboard's configuration (`ConfigPath`,
/// `src/common/util/config-path.ts` and `src/panels/lovelace/editor/lovelace-path.ts`), written
/// `views/0/sections/1/cards/2`. A step is the key of an object or the place in a list.
public struct DashboardConfigPath: Hashable, Sendable {
    public enum Segment: Hashable, Sendable {
        case key(String)
        case index(Int)
    }

    public var segments: [Segment]

    public init(_ segments: [Segment] = []) {
        self.segments = segments
    }

    /// `parsePath`: a step written with digits only is a place in a list.
    public init(string: String) {
        segments = string.isEmpty ? [] : string.split(separator: "/", omittingEmptySubsequences: false).map { part in
            guard !part.isEmpty, part.allSatisfy({ $0.isASCII && $0.isNumber }), let index = Int(part) else {
                return .key(String(part))
            }
            return .index(index)
        }
    }

    /// The configuration itself.
    public static let root = DashboardConfigPath()

    public static func view(_ index: Int) -> DashboardConfigPath {
        ["views", .index(index)]
    }

    public static func section(_ index: Int, inView view: Int) -> DashboardConfigPath {
        ["views", .index(view), "sections", .index(index)]
    }

    /// `getParentPath`.
    public var parent: DashboardConfigPath {
        DashboardConfigPath(Array(segments.dropLast()))
    }

    /// `getViewPath`: the view the thing is on.
    public var view: DashboardConfigPath {
        DashboardConfigPath(Array(segments.prefix(2)))
    }

    /// The place of the view the thing is on.
    public var viewIndex: Int? {
        guard segments.count >= 2, segments[0] == .key("views"), case let .index(index) = segments[1] else {
            return nil
        }
        return index
    }

    /// The place in the list the thing is in, when it is in one.
    public var index: Int? {
        guard case let .index(index)? = segments.last else {
            return nil
        }
        return index
    }

    public func appending(_ segment: Segment) -> DashboardConfigPath {
        DashboardConfigPath(segments + [segment])
    }

    public func appending(_ path: DashboardConfigPath) -> DashboardConfigPath {
        DashboardConfigPath(segments + path.segments)
    }

    /// `pathStartsWith`: this is the path or something in it.
    public func starts(with other: DashboardConfigPath) -> Bool {
        segments.starts(with: other.segments)
    }

    /// `isAncestorPath`: the other one is in this, and is not this.
    public func isAncestor(of other: DashboardConfigPath) -> Bool {
        segments.count < other.segments.count && other.starts(with: self)
    }

    /// `getPathTarget`.
    public var target: DashboardPathTarget {
        switch segments.last {
        case .index:
            .item
        case let .key(key) where DashboardItemKind(list: key) != nil:
            .list
        case let .key(key) where DashboardItemKind(slot: key) != nil:
            .slot
        default:
            .node
        }
    }

    /// `getItemKind`: what kind of thing is there, by the last key on the way.
    public var itemKind: DashboardItemKind? {
        for segment in segments.reversed() {
            if case let .key(key) = segment {
                return DashboardItemKind(list: key) ?? DashboardItemKind(slot: key)
            }
        }
        return nil
    }

    /// The thing of a kind the address leads to or into, such as the section a card is in.
    public func closest(_ kind: DashboardItemKind) -> DashboardConfigPath? {
        var path = self
        while !path.segments.isEmpty {
            if path.index != nil, path.itemKind == kind {
                return path
            }
            path = path.parent
        }
        return nil
    }
}

extension DashboardConfigPath: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: Segment...) {
        self.init(elements)
    }
}

/// `stringifyPath`.
extension DashboardConfigPath: CustomStringConvertible {
    public var description: String {
        segments.map(\.description).joined(separator: "/")
    }
}

extension DashboardConfigPath.Segment: ExpressibleByStringLiteral, ExpressibleByIntegerLiteral,
    CustomStringConvertible
{
    public init(stringLiteral value: String) {
        self = .key(value)
    }

    public init(integerLiteral value: Int) {
        self = .index(value)
    }

    public var description: String {
        switch self {
        case let .key(key): key
        case let .index(index): String(index)
        }
    }
}
