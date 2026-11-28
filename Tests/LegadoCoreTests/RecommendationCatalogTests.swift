import Foundation
import Testing
@testable import LegadoCore

struct RecommendationCatalogTests {
    private var resourcesURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("App/Resources", isDirectory: true)
    }

    @Test func taxonomyClassifiesMutualExclusionAndExcludesNoise() {
        #expect(RecommendationTaxonomy.allCategoriesCountForTest == 15)
        #expect(RecommendationTaxonomy.classify(rawTitle: "古代耽美")?.category == .danmei)
        #expect(RecommendationTaxonomy.classify(rawTitle: "现代耽美")?.category == .danmei)
        #expect(RecommendationTaxonomy.classify(rawTitle: "耽美·纯爱")?.category == .danmei)
        #expect(RecommendationTaxonomy.classify(rawTitle: "百合小说")?.category == .baihe)
        #expect(RecommendationTaxonomy.classify(rawTitle: "GL百合")?.category == .baihe)
        #expect(RecommendationTaxonomy.classify(rawTitle: "都市言情")?.category == .modernRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "现代言情")?.category == .modernRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "都市")?.category == .urban)
        #expect(RecommendationTaxonomy.classify(rawTitle: "古代言情")?.category == .ancientRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "历史军事")?.category == .history)
        #expect(RecommendationTaxonomy.classify(rawTitle: "历史穿越")?.category == .history)
        #expect(RecommendationTaxonomy.classify(rawTitle: "浪漫青春")?.category == .youthRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "快穿")?.category == .youthRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "武侠仙侠")?.category == .xianxia)
        #expect(RecommendationTaxonomy.classify(rawTitle: "玄幻奇幻")?.category == .xuanhuan)
        #expect(RecommendationTaxonomy.classify(rawTitle: "周点击榜")?.category == .rankings)
        #expect(RecommendationTaxonomy.classify(rawTitle: "完本")?.category == .completed)

        for excluded in ["首页", "高辣", "情欲小说", "字数", "最近更新", "最新入库"] {
            #expect(RecommendationTaxonomy.classify(rawTitle: excluded) == nil)
        }
    }

    @Test func bundledSourcesCoverAllFifteenCategoriesWithAtMostOneEntryPerSource() throws {
        let data = try Data(contentsOf: resourcesURL.appendingPathComponent("bookSources.json"))
        let imported = try BookSourceImporter().inspect(data)
        let counts = RecommendationTaxonomy.sourceCounts(from: imported.sources)
        for category in RecommendationCategory.allCategories {
            let entries = RecommendationTaxonomy.matchedEntries(for: category, from: imported.sources)
            #expect(entries.count == counts[category.id])
            #expect(entries.count >= 25, "Expected at least 25 sources for \(category.title), got \(entries.count)")
            let uniqueSources = Set(entries.map(\.source.bookSourceUrl))
            #expect(uniqueSources.count == entries.count)
        }
    }

    @Test func aggregatorDeduplicatesRanksMergesMetadataAndFoldsEmptyAuthor() {
        var s1 = BookSource(bookSourceUrl: "https://s1.example", bookSourceName: "源1")
        s1.customOrder = 1
        var s2 = BookSource(bookSourceUrl: "https://s2.example", bookSourceName: "源2")
        s2.customOrder = 2
        var s3 = BookSource(bookSourceUrl: "https://s3.example", bookSourceName: "源3")
        s3.customOrder = 3

        let kind = ExploreKind(title: "仙侠", url: "/xianxia")
        let e1 = RecommendationSourceEntry(source: s1, kind: kind, specificity: 3)
        let e2 = RecommendationSourceEntry(source: s2, kind: kind, specificity: 3)
        let e3 = RecommendationSourceEntry(source: s3, kind: kind, specificity: 3)

        var b1 = SearchBook(bookURL: "https://s1.example/b/1", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "《凡人修仙传》", author: "作者：忘语")
        b1.intro = "短简介"
        var b2 = SearchBook(bookURL: "https://s2.example/b/9", origin: s2.bookSourceUrl, originName: s2.bookSourceName, type: 0, name: "凡人修仙传", author: "忘语")
        b2.coverURL = "https://cdn.example/fanren.jpg"
        b2.intro = "一个普通山村穷小子，偶然之下跨入到江湖小门派，虽然资质平庸，但依靠自身努力修炼成仙。"
        let b3 = SearchBook(bookURL: "https://s3.example/b/8", origin: s3.bookSourceUrl, originName: s3.bookSourceName, type: 0, name: "凡人修仙传", author: "")
        let single = SearchBook(bookURL: "https://s1.example/b/2", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "独孤求败", author: "甲")
        let fake = SearchBook(bookURL: "https://s1.example/search", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "搜索结果（共0条记录）", author: "")

        let aggregated = RecommendationAggregator.aggregate(collected: [
            (e1, [b1, single, fake]),
            (e2, [b2]),
            (e3, [b3])
        ])

        #expect(aggregated.count == 2)
        #expect(aggregated[0].name == "凡人修仙传")
        #expect(aggregated[0].author == "忘语")
        #expect(aggregated[0].recommendCount == 3)
        #expect(aggregated[0].coverURL == "https://cdn.example/fanren.jpg")
        #expect(aggregated[0].intro?.contains("普通山村穷小子") == true)
        #expect(aggregated[0].primaryOrigin.sourceURL == s1.bookSourceUrl)
        #expect(aggregated[1].name == "独孤求败")
        #expect(aggregated[1].recommendCount == 1)
    }

    @Test func aggregatorExtractsSerialStatusAndWordCountAcrossSources() throws {
        var s1 = BookSource(bookSourceUrl: "https://w1.example", bookSourceName: "源1")
        s1.customOrder = 1
        var s2 = BookSource(bookSourceUrl: "https://w2.example", bookSourceName: "源2")
        s2.customOrder = 2

        let kind = ExploreKind(title: "仙侠", url: "/xianxia")
        let e1 = RecommendationSourceEntry(source: s1, kind: kind, specificity: 3)
        let e2 = RecommendationSourceEntry(source: s2, kind: kind, specificity: 3)

        var ongoingA = SearchBook(bookURL: "https://w1.example/b/1", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "长生仙途", author: "甲")
        ongoingA.kind = "仙侠,连载"
        var ongoingB = SearchBook(bookURL: "https://w2.example/b/1", origin: s2.bookSourceUrl, originName: s2.bookSourceName, type: 0, name: "长生仙途", author: "甲")
        ongoingB.wordCount = "362500"

        var doneBook = SearchBook(bookURL: "https://w1.example/b/2", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "旧世仙录", author: "乙")
        doneBook.kind = "完结,128.5万字"

        var moneyIntroBook = SearchBook(bookURL: "https://w1.example/b/3", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "都市首富", author: "丙")
        moneyIntroBook.intro = "主角开局负债500万，觉醒投资系统走上人生巅峰。"

        let aggregated = RecommendationAggregator.aggregate(collected: [
            (e1, [ongoingA, doneBook, moneyIntroBook]),
            (e2, [ongoingB])
        ])

        #expect(aggregated.count == 3)
        #expect(aggregated[0].name == "长生仙途")
        #expect(aggregated[0].serialStatus == .serializing)
        #expect(aggregated[0].wordCount == "36.3万字")
        let done = try #require(aggregated.first { $0.name == "旧世仙录" })
        #expect(done.serialStatus == .completed)
        #expect(done.wordCount == "128.5万字")
        let money = try #require(aggregated.first { $0.name == "都市首富" })
        #expect(money.wordCount == nil)
    }

    @Test func snapshotStorePersistsAndReloadsAtomically() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecStoreTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        #expect(store.loadIndex().categories.isEmpty)
        #expect(store.loadSnapshot(categoryID: RecommendationCategory.danmei.id) == nil)

        let origin = RecommendationOrigin(sourceURL: "https://a.example", sourceName: "源A", bookURL: "https://a.example/1", kindTitle: "纯爱")
        let book = RecommendedBook(id: "test|author", name: "测试纯爱", author: "作者", primaryOrigin: origin, candidateOrigins: [origin])
        let snap = RecommendationCategorySnapshot(
            categoryID: RecommendationCategory.danmei.id,
            updatedAt: Date(timeIntervalSince1970: 1_700_000_000),
            books: [book],
            attemptedSourceCount: 10,
            succeededSourceCount: 8
        )
        let savedIndex = try store.saveSnapshot(snap)
        #expect(savedIndex.totalCachedBooks == 1)
        #expect(savedIndex.categories[RecommendationCategory.danmei.id]?.previewTitles == ["测试纯爱"])

        let reloadedIndex = store.loadIndex()
        #expect(reloadedIndex == savedIndex)
        let reloadedSnap = store.loadSnapshot(categoryID: RecommendationCategory.danmei.id)
        #expect(reloadedSnap == snap)
    }
}

private extension RecommendationTaxonomy {
    static var allCategoriesCountForTest: Int {
        RecommendationCategory.allCategories.count
    }
}
