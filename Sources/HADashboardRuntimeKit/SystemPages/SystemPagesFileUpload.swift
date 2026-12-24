import Foundation

/// A file a REST call sends as the `file` part of a multipart form, instead of a JSON body.
public struct SystemPagesFileUpload: Equatable, Sendable {
    /// Where the file is on this device; the host reads it from there.
    public var file: URL
    public var fileName: String
    public var contentType: String

    public init(file: URL, fileName: String, contentType: String) {
        self.file = file
        self.fileName = fileName
        self.contentType = contentType
    }
}
