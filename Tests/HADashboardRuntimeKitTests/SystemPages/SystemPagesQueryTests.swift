import HADashboardRuntimeKit
import Testing

@Suite
struct SystemPagesQueryTests {
    @Test
    func readsNamesAndValuesInOrder() {
        let query = SystemPagesQuery("search=zha+radio&level=error&level=warning&raw=1&name=K%C3%BCche")
        #expect(query["search"] == "zha radio")
        #expect(query.all("level") == ["error", "warning"])
        #expect(query["raw"] == "1")
        #expect(query["name"] == "Küche")
        #expect(query["missing"] == nil)
    }

    @Test
    func aNameWithoutAValueIsEmpty() {
        let query = SystemPagesQuery("raw&search=")
        #expect(query["raw"] == "")
        #expect(query["search"] == "")
        #expect(SystemPagesQuery("").isEmpty)
    }

    @Test
    func writesBackEncoded() {
        var query = SystemPagesQuery()
        query.append("search", "zha radio")
        query.append("provider", nil)
        query.append("empty", "")
        query.append("name", "a&b=c")
        #expect(query.string == "search=zha%20radio&name=a%26b%3Dc")
        #expect(query.address("/config/logs") == "/config/logs?search=zha%20radio&name=a%26b%3Dc")
        #expect(SystemPagesQuery().address("/config/logs") == "/config/logs")
    }

    @Test
    func splitsAnAddress() {
        let (path, query) = SystemPagesQuery.split("/config/logs/?provider=supervisor#top")
        #expect(path == "/config/logs")
        #expect(query["provider"] == "supervisor")
        #expect(SystemPagesQuery.split("/config/logs").query.isEmpty)
    }
}
