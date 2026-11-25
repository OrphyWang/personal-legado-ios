import Foundation
import Testing
@testable import LegadoCore

struct BundledConfigVerificationTests {
    private var resourcesURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("App/Resources", isDirectory: true)
    }

    @Test func bundledBookSourcesDecodeCleanlyThroughImporter() throws {
        let data = try Data(contentsOf: resourcesURL.appendingPathComponent("bookSources.json"))
        let result = try BookSourceImporter().inspect(data)
        #expect(result.sources.count == 285)
        #expect(result.rejected.isEmpty)
        for source in result.sources {
            #expect(source.bookSourceType == 0)
            #expect(source.searchUrl?.isEmpty == false)
            #expect(!source.bookSourceName.contains("百度"))
            #expect(!source.bookSourceName.contains("词典"))
            #expect(!source.bookSourceName.contains("海词"))
            #expect(!source.bookSourceName.contains("第一版主"))
        }
    }

    @Test func bundledAuxiliaryConfigsDecodeCleanly() throws {
        let replaceData = try Data(contentsOf: resourcesURL.appendingPathComponent("replaceRules.json"))
        let replaceRules = try ReplaceRuleImporter().decode(replaceData)
        #expect(replaceRules.count == 42)

        let rssData = try Data(contentsOf: resourcesURL.appendingPathComponent("rssSources.json"))
        let rssPayload = try RSSSourceImporter().decode(rssData)
        #expect(rssPayload.sources.count == 6)

        let ttsData = try Data(contentsOf: resourcesURL.appendingPathComponent("httpTTS.json"))
        let ttsList = try JSONDecoder().decode([HttpTTS].self, from: ttsData)
        #expect(ttsList.count == 40)

        let tocData = try Data(contentsOf: resourcesURL.appendingPathComponent("txtTocRule.json"))
        let tocList = try JSONDecoder().decode([TxtTocRule].self, from: tocData)
        #expect(tocList.count == 36)
    }

    @Test func localBookstoreCatalogLoadsAllThirtySixCategories() async throws {
        let catalog = LocalBookstoreCatalog.createBookSource()
        let report = await BookExploreService().kinds(for: catalog)
        #expect(report.diagnostics.isEmpty)
        #expect(report.kinds.count == 36)

        let tempBundleURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("LocalBookstoreTestBundle-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempBundleURL, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempBundleURL) }

        try FileManager.default.copyItem(
            at: resourcesURL.appendingPathComponent("extraData.json"),
            to: tempBundleURL.appendingPathComponent("extraData.json")
        )
        let bundle = try #require(Bundle(url: tempBundleURL))

        for kind in report.kinds {
            let navURL = try #require(kind.navigableURL)
            let page1 = LocalBookstoreCatalog.loadCategory(url: navURL, page: 1, source: catalog, bundle: bundle)
            #expect(!page1.isEmpty)
            #expect(Set(page1.map { $0.id }).count == page1.count)

            let page2 = LocalBookstoreCatalog.loadCategory(url: navURL, page: 2, source: catalog, bundle: bundle)
            #expect(page2.isEmpty)
        }
    }
}
