import Foundation

/// A parameter a My link's redirect reads from the link, and hands to the page it leads to.
public struct MyLinkParameter: Equatable, Sendable {
    public let name: String
    public let type: MyLinkParameterType

    public init(_ name: String, _ type: MyLinkParameterType) {
        self.name = name
        self.type = type
    }

    /// Parameters a link may leave out, as the frontend's tables read them.
    public static func optional(_ names: String...) -> [MyLinkParameter] {
        names.map { MyLinkParameter($0, .optionalString) }
    }
}
