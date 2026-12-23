import Foundation
import HADashboardKit

/// A dashboard's configuration while it is edited: the value the server answered `lovelace/config`
/// with, kept whole. An edit changes what it is about and nothing else, so a key, a card or an option
/// this package knows nothing of is written back as it was read.
///
/// The rules of `src/panels/lovelace/editor/lovelace-path.ts`; `config-util.ts` is in the extensions
/// beside it.
public struct DashboardDocument: Equatable, Sendable {
    public let raw: HADashboardValue

    /// - Parameter raw: The server's answer. Read it with `HADashboardValue(preserving:)`, which keeps
    ///   the options that are null.
    public init(raw: HADashboardValue) {
        self.raw = raw
    }

    // MARK: Reading

    /// `getAtPath`: what is there, or `nil` when nothing is.
    public func value(at path: DashboardConfigPath) throws -> HADashboardValue? {
        var current = raw
        for (depth, segment) in path.segments.enumerated() {
            guard !Self.isStrategy(current) else {
                throw DashboardConfigEditError.insideStrategy(DashboardConfigPath(Array(path.segments.prefix(depth))))
            }
            guard let next = Self.child(segment, of: current) else {
                return nil
            }
            current = next
        }
        return current
    }

    /// How many things the list there holds.
    public func count(at path: DashboardConfigPath) throws -> Int {
        try value(at: path)?.arrayValue?.count ?? 0
    }

    // MARK: Writing

    /// `updateAtPath`: what is there replaced by what the closure makes of it, `nil` to take a key
    /// out of the object it is in. An object missing on the way is made; an item missing from a list
    /// is not.
    public func updating(
        _ path: DashboardConfigPath,
        _ update: (HADashboardValue?) throws -> HADashboardValue?
    ) throws -> DashboardDocument {
        let updated = try Self.update(raw, path: path, depth: 0, update)
        return DashboardDocument(raw: updated ?? .object([:]))
    }

    /// `setAtPath`.
    public func setting(_ value: HADashboardValue, at path: DashboardConfigPath) throws -> DashboardDocument {
        try updating(path) { _ in value }
    }

    /// `insertAtPath`: in a list before what is at the place, which is held within the list.
    /// Anywhere else it takes the place of what was there.
    public func inserting(_ value: HADashboardValue, at path: DashboardConfigPath) throws -> DashboardDocument {
        guard let index = path.index else {
            return try setting(value, at: path)
        }
        return try updating(path.parent) { list in
            var items = list?.arrayValue ?? []
            items.insert(value, at: min(max(index, 0), items.count))
            return .array(items)
        }
    }

    /// `appendAtPath`: at the end of the list there.
    public func appending(_ value: HADashboardValue, to path: DashboardConfigPath) throws -> DashboardDocument {
        try updating(path) { .array(($0?.arrayValue ?? []) + [value]) }
    }

    /// `deleteAtPath`: an emptied list stays. Nothing changes when nothing is there.
    public func deleting(_ path: DashboardConfigPath) throws -> DashboardDocument {
        guard let last = path.segments.last, try value(at: path) != nil else {
            return self
        }
        return try updating(path.parent) { parent in
            switch (last, parent) {
            case let (.index(index), .array(items)?):
                var items = items
                items.remove(at: index)
                return .array(items)
            case let (.key(key), .object(object)?):
                var object = object
                object[key] = nil
                return .object(object)
            default:
                return parent
            }
        }
    }

    /// `moveAtPath`: taken out of one place and put in the other, whose address is read before
    /// anything moved.
    public func moving(
        _ from: DashboardConfigPath,
        to: DashboardConfigPath
    ) throws -> DashboardDocument {
        guard from != to else {
            return self
        }
        guard !from.isAncestor(of: to) else {
            throw DashboardConfigEditError.moveIntoItself(from: from, to: to)
        }
        guard let value = try value(at: from) else {
            throw DashboardConfigEditError.nothingToMove(from)
        }
        return try deleting(from).inserting(value, at: Self.shifted(to, afterRemoving: from))
    }

    /// Where `path` leads once `removed` is gone. Inside the list something is moved within, the
    /// place is where it ends up, so only an address that goes through a later sibling shifts.
    static func shifted(
        _ path: DashboardConfigPath,
        afterRemoving removed: DashboardConfigPath
    ) -> DashboardConfigPath {
        let depth = removed.segments.count - 1
        guard let index = removed.index, path.segments.count > removed.segments.count,
              removed.parent.isAncestor(of: path), case let .index(sibling) = path.segments[depth], sibling > index
        else {
            return path
        }
        var segments = path.segments
        segments[depth] = .index(sibling - 1)
        return DashboardConfigPath(segments)
    }

    // MARK: Steps

    /// `isStrategyNode`.
    private static func isStrategy(_ value: HADashboardValue?) -> Bool {
        value?.objectValue?["strategy"] != nil
    }

    private static func child(
        _ segment: DashboardConfigPath.Segment,
        of value: HADashboardValue
    ) -> HADashboardValue? {
        switch (segment, value) {
        case let (.key(key), .object(object)):
            object[key]
        case let (.index(index), .array(items)):
            items.indices.contains(index) ? items[index] : nil
        default:
            nil
        }
    }

    private static func update(
        _ value: HADashboardValue?,
        path: DashboardConfigPath,
        depth: Int,
        _ update: (HADashboardValue?) throws -> HADashboardValue?
    ) throws -> HADashboardValue? {
        guard depth < path.segments.count else {
            return try update(value)
        }
        guard !isStrategy(value) else {
            throw DashboardConfigEditError.insideStrategy(DashboardConfigPath(Array(path.segments.prefix(depth))))
        }
        switch path.segments[depth] {
        case let .index(index):
            guard case var .array(items)? = value, items.indices.contains(index) else {
                throw DashboardConfigEditError.missingItem(DashboardConfigPath(Array(path.segments.prefix(depth + 1))))
            }
            items[index] = try Self.update(items[index], path: path, depth: depth + 1, update) ?? .null
            return .array(items)
        case let .key(key):
            var object = value?.objectValue ?? [:]
            object[key] = try Self.update(object[key], path: path, depth: depth + 1, update)
            return .object(object)
        }
    }
}
