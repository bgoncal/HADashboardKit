@testable import HADashboardUIKit
import Testing
import UIKit

/// Where the picture behind a page is fetched from: the server for its own, the host it names for
/// any other, which gets nothing of the server's.
@MainActor
struct DashboardPagePicturesTests {
    /// What was asked for, and of whom.
    private final class Requests {
        var server: [DashboardImageSource] = []
        var remote: [String] = []
    }

    private static let picture: Data = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2), format: format).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        }
    }()

    private static func context(answering data: Data? = picture) -> (DashboardContext, Requests) {
        let context = DashboardContext()
        let requests = Requests()
        context.loadImageData = { source in
            requests.server.append(source)
            return data
        }
        context.loadRemoteImageData = { url in
            requests.remote.append(url.absoluteString)
            return data
        }
        return (context, requests)
    }

    @Test(arguments: ["/local/wall.jpg", "local/wall.jpg"])
    func aPathIsTheServers(address: String) async {
        let (context, requests) = Self.context()

        #expect(await DashboardPagePictures.data(at: address, context: context) != nil)
        #expect(requests.server == [.serverPath("/local/wall.jpg")])
        #expect(requests.remote.isEmpty)
    }

    @Test(arguments: [
        ("https://cdn.example.com/a.jpg", "https://cdn.example.com/a.jpg"),
        ("//cdn.example.com/a.jpg", "https://cdn.example.com/a.jpg"),
    ])
    func anotherHostsIsNotAskedOfTheServer(address: String, asked: String) async {
        let (context, requests) = Self.context()

        #expect(await DashboardPagePictures.data(at: address, context: context) != nil)
        #expect(requests.remote == [asked])
        #expect(requests.server.isEmpty)
    }

    @Test(arguments: ["file:///etc/hosts", "javascript:alert(1)", "data:image/png;base64,AAAA"])
    func anythingElseIsNotFetched(address: String) async {
        let (context, requests) = Self.context()

        #expect(await DashboardPagePictures.data(at: address, context: context) == nil)
        #expect(requests.remote.isEmpty)
        #expect(requests.server.isEmpty)
    }

    @Test func mediaIsFetchedFromWhereTheServerSaysItIs() async {
        let (context, requests) = Self.context()
        context.resolveMediaAddress = { $0 == "media-source://image_upload/1" ? "/api/image/serve/1/original" : nil }

        #expect(await DashboardPagePictures.data(at: "media-source://image_upload/1", context: context) != nil)
        #expect(await DashboardPagePictures.data(at: "media-source://image_upload/2", context: context) == nil)
        #expect(requests.server == [.serverPath("/api/image/serve/1/original")])
    }

    @Test func aPictureIsFetchedOnce() async {
        let (context, requests) = Self.context()
        let pictures = DashboardPagePictures.pictures(for: context)

        #expect(await pictures.load("/a.png", context: context)?.size == CGSize(width: 4, height: 2))
        #expect(await pictures.load("/a.png", context: context) != nil)
        #expect(pictures.picture(at: "/a.png") != nil)
        #expect(requests.server.count == 1)
        #expect(DashboardPagePictures.pictures(for: DashboardContext()).picture(at: "/a.png") == nil)
    }

    @Test func whatIsNoPictureIsNotKept() async {
        let (context, _) = Self.context(answering: Data("<html>".utf8))
        let pictures = DashboardPagePictures()

        #expect(await pictures.load("/a.png", context: context) == nil)
        #expect(pictures.picture(at: "/a.png") == nil)
    }
}
