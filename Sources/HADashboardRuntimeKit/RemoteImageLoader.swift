import Foundation

/// Fetches pictures that are not the server's: a theme's background on a public host, say. It
/// sends no cookies, no credentials and no token, and remembers nothing on disk.
public final class RemoteImageLoader: Sendable {
    public static let shared = RemoteImageLoader()

    /// More than this is not a picture for a screen.
    static let maximumSize = 20 * 1024 * 1024
    private static let timeout: TimeInterval = 20

    private let session: URLSession

    public convenience init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.httpCookieAcceptPolicy = .never
        configuration.urlCredentialStorage = nil
        configuration.timeoutIntervalForRequest = Self.timeout
        configuration.timeoutIntervalForResource = Self.timeout * 2
        self.init(session: URLSession(configuration: configuration))
    }

    init(session: URLSession) {
        self.session = session
    }

    /// The bytes of a picture, `nil` when they cannot be had: no answer, an answer that is not a
    /// success, or more than is reasonable.
    public func data(from url: URL) async -> Data? {
        guard ["http", "https"].contains(url.scheme?.lowercased()) else {
            return nil
        }
        // To a file first: how much there is is known before any of it is in memory.
        guard let (file, response) = try? await session.download(from: url) else {
            return nil
        }
        defer {
            try? FileManager.default.removeItem(at: file)
        }
        guard let response = response as? HTTPURLResponse, (200 ..< 300).contains(response.statusCode),
              let size = try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize,
              (1 ... Self.maximumSize).contains(size) else {
            return nil
        }
        return try? Data(contentsOf: file)
    }
}
