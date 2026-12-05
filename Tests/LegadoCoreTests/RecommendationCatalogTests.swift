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
        #expect(RecommendationTaxonomy.classify(rawTitle: "彩虹 都市")?.category == .danmei)
        // Baihe / GL must be excluded everywhere
        #expect(RecommendationTaxonomy.classify(rawTitle: "百合小说") == nil)
        #expect(RecommendationTaxonomy.classify(rawTitle: "GL百合") == nil)
        #expect(RecommendationTaxonomy.classify(rawTitle: "双女主") == nil)
        #expect(RecommendationTaxonomy.classify(rawTitle: "都市言情")?.category == .modernRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "都市情缘")?.category == .modernRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "职场丽人")?.category == .modernRomance)
        #expect(RecommendationTaxonomy.classify(rawTitle: "言情 都市")?.category == .modernRomance)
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

        for excluded in ["首页", "高辣", "情欲小说", "字数", "最近更新", "最新入库", "百合", "海棠耽美"] {
            #expect(RecommendationTaxonomy.classify(rawTitle: excluded) == nil)
        }
    }

    @Test func bundledSourcesCoverAllFifteenCategoriesWithAtMostOneEntryPerSource() throws {
        let data = try Data(contentsOf: resourcesURL.appendingPathComponent("bookSources.json"))
        let imported = try BookSourceImporter().inspect(data)
        let counts = RecommendationTaxonomy.sourceCounts(from: imported.sources)
        for category in RecommendationCategory.allCategories {
            if category.id == RecommendationCategory.poGB.id {
                let poSources = POGBRankingProvider.selectSources(from: imported.sources, limit: 14)
                #expect(poSources.count >= 10, "Expected at least 10 PO/GB search sources, got \(poSources.count)")
                continue
            }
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

        let state = RecommendationUserState(
            dismissedBooks: [DismissedBookRecord(book: book, dismissedAt: Date(timeIntervalSince1970: 1_700_000_000))],
            seenBookIDs: [book.id],
            hideShelfBooks: false
        )
        try store.saveUserState(state)
        #expect(store.loadUserState() == state)
    }

    @Test func mergeSnapshotsTracksNewlyDiscoveredPageBooksAndDeduplicatesOrigins() throws {
        let origin1 = RecommendationOrigin(sourceURL: "https://a.example", sourceName: "源A", bookURL: "https://a.example/1", kindTitle: "仙侠")
        let origin2 = RecommendationOrigin(sourceURL: "https://b.example", sourceName: "源B", bookURL: "https://b.example/1", kindTitle: "仙侠")
        let keyA = RecommendationAggregator.canonicalBookKey(name: "凡人修仙传", author: "忘语")
        let keyB = RecommendationAggregator.canonicalBookKey(name: "剑来", author: "烽火戏诸侯")

        let page1 = RecommendationCategorySnapshot(
            categoryID: RecommendationCategory.xianxia.id,
            updatedAt: Date(timeIntervalSince1970: 1_700_000_000),
            books: [
                RecommendedBook(id: keyA, name: "凡人修仙传", author: "忘语", primaryOrigin: origin1, candidateOrigins: [origin1])
            ],
            attemptedSourceCount: 10,
            succeededSourceCount: 8,
            currentPage: 1
        )
        let page2 = RecommendationCategorySnapshot(
            categoryID: RecommendationCategory.xianxia.id,
            updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
            books: [
                RecommendedBook(id: keyA, name: "凡人修仙传", author: "忘语", wordCount: "770万字", serialStatus: .completed, primaryOrigin: origin2, candidateOrigins: [origin2]),
                RecommendedBook(id: keyB, name: "剑来", author: "烽火戏诸侯", wordCount: "1200万字", serialStatus: .serializing, primaryOrigin: origin2, candidateOrigins: [origin2])
            ],
            attemptedSourceCount: 9,
            succeededSourceCount: 7,
            currentPage: 2
        )

        let (merged, newIDs) = RecommendationAggregator.mergeSnapshots(existing: page1, incoming: page2)
        #expect(merged.currentPage == 2)
        #expect(merged.books.count == 2)
        #expect(newIDs == [keyB])
        #expect(merged.latestBatchBookIDs == [keyB])
        let fanren = try #require(merged.books.first { $0.id == keyA })
        #expect(fanren.recommendCount == 2)
        #expect(fanren.wordCount == "770万字")
        #expect(fanren.serialStatus == .completed)
    }

    @Test func feedEngineAppliesDismissalShelfHidingSortingAndAffinityScoring() throws {
        func makeOrigins(_ count: Int, prefix: String) -> [RecommendationOrigin] {
            (1...count).map { idx in
                RecommendationOrigin(sourceURL: "https://\(prefix)\(idx).example", sourceName: "源\(idx)", bookURL: "https://\(prefix)\(idx).example/b", kindTitle: "仙侠")
            }
        }

        let shelfBook = Book(bookUrl: "https://shelf.example/1", name: "凡人修仙传", author: "忘语", origin: "https://a.example")
        var taggedShelf = Book(bookUrl: "https://shelf.example/2", name: "诡秘之主", author: "爱潜水的乌贼", origin: "https://a.example")
        taggedShelf.kind = "克苏鲁,蒸汽朋克,完结"
        let profile = RecommendationAffinityProfile.build(from: [shelfBook, taggedShelf])

        let onShelfRec = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "《凡人修仙传》", author: "忘语"),
            name: "凡人修仙传", author: "忘语", wordCount: "770万字", serialStatus: .completed,
            primaryOrigin: makeOrigins(1, prefix: "s")[0], candidateOrigins: makeOrigins(20, prefix: "s")
        )
        let dismissedRec = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "套路爽文", author: "路人"),
            name: "套路爽文", author: "路人", wordCount: "80万字", serialStatus: .serializing,
            primaryOrigin: makeOrigins(1, prefix: "d")[0], candidateOrigins: makeOrigins(18, prefix: "d")
        )
        let sameAuthorRec = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "魔天记", author: "忘语"),
            name: "魔天记", author: "忘语", intro: "一名在无数凶徒中长大的亡命少年，踏上修仙路途。",
            kind: "仙侠,完结", wordCount: "360万字", serialStatus: .completed,
            primaryOrigin: makeOrigins(1, prefix: "m")[0], candidateOrigins: makeOrigins(4, prefix: "m")
        )
        let megaClassic = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "斗破苍穹", author: "天蚕土豆"),
            name: "斗破苍穹", author: "天蚕土豆", kind: "玄幻,完结", wordCount: "530万字", serialStatus: .completed,
            primaryOrigin: makeOrigins(1, prefix: "c")[0], candidateOrigins: makeOrigins(25, prefix: "c")
        )
        let gemBook = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "蒸汽神探", author: "新锐作家"),
            name: "蒸汽神探", author: "新锐作家", intro: "这是一个充满迷雾与齿轮的世界，主角以精密推理揭开古老秘密。",
            kind: "蒸汽朋克,悬疑,连载", wordCount: "120万字", serialStatus: .serializing,
            primaryOrigin: makeOrigins(1, prefix: "g")[0], candidateOrigins: makeOrigins(5, prefix: "g")
        )

        let all = [onShelfRec, dismissedRec, sameAuthorRec, megaClassic, gemBook]
        let userState = RecommendationUserState(
            dismissedBooks: [DismissedBookRecord(book: dismissedRec)],
            seenBookIDs: [megaClassic.id],
            hideShelfBooks: true
        )

        // Affinity mode: hides shelf & dismissed, boosts 同作者 first, then 合你口味, sinks seen megaClassic
        let affinityResult = RecommendationFeedEngine.evaluate(
            books: all,
            newlyDiscoveredIDs: [gemBook.id],
            userState: userState,
            affinity: profile,
            sortMode: .affinity
        )
        #expect(affinityResult.hiddenShelfCount == 1)
        #expect(affinityResult.hiddenDismissedCount == 1)
        #expect(affinityResult.items.map(\.book.name) == ["魔天记", "蒸汽神探", "斗破苍穹"])
        #expect(affinityResult.items[0].affinity.badgeTitle == "同作者")
        #expect(affinityResult.items[1].affinity.badgeTitle == "合你口味")
        #expect(affinityResult.items[1].isNewBatch == true)
        #expect(affinityResult.items[2].isSeen == true)

        // Hidden gems mode: prefers mid-tier 2..6 source books over 25-source classic
        let gemsResult = RecommendationFeedEngine.evaluate(
            books: all,
            userState: RecommendationUserState(dismissedBooks: [DismissedBookRecord(book: dismissedRec)], hideShelfBooks: true),
            affinity: profile,
            sortMode: .hiddenGems
        )
        #expect(gemsResult.items.last?.book.name == "斗破苍穹")

        // Word count filter + desc sort
        let longResult = RecommendationFeedEngine.evaluate(
            books: all,
            userState: RecommendationUserState(dismissedBooks: [DismissedBookRecord(book: dismissedRec)], hideShelfBooks: true),
            affinity: profile,
            wordCountFilter: .over1m,
            sortMode: .wordCountDesc
        )
        #expect(longResult.items.map(\.book.name) == ["斗破苍穹", "魔天记", "蒸汽神探"])

        // Deterministic shuffle keeps unseen before seen and changes with seed
        let shuf1 = RecommendationFeedEngine.evaluate(books: all, userState: userState, affinity: profile, sortMode: .shuffle, shuffleSeed: 1)
        let shuf1Repeat = RecommendationFeedEngine.evaluate(books: all, userState: userState, affinity: profile, sortMode: .shuffle, shuffleSeed: 1)
        #expect(shuf1.items.map(\.id) == shuf1Repeat.items.map(\.id))
        #expect(shuf1.items.last?.book.name == "斗破苍穹")
    }

    @Test func aggregatorCleansEmbeddedAuthorFromTitleAndMergesCleanSources() {
        var s1 = BookSource(bookSourceUrl: "https://dirty.example", bookSourceName: "腐小说")
        s1.customOrder = 1
        var s2 = BookSource(bookSourceUrl: "https://clean.example", bookSourceName: "干净源")
        s2.customOrder = 2

        let kind = ExploreKind(title: "纯爱", url: "/danmei")
        let e1 = RecommendationSourceEntry(source: s1, kind: kind, specificity: 3)
        let e2 = RecommendationSourceEntry(source: s2, kind: kind, specificity: 3)

        let dirty = SearchBook(
            bookURL: "https://dirty.example/1",
            origin: s1.bookSourceUrl,
            originName: s1.bookSourceName,
            type: 0,
            name: "老婆，你理理我啊 作者：羊羊不咩",
            author: ""
        )
        let clean = SearchBook(
            bookURL: "https://clean.example/9",
            origin: s2.bookSourceUrl,
            originName: s2.bookSourceName,
            type: 0,
            name: "老婆，你理理我啊（完结+番外）",
            author: "羊羊不咩"
        )

        let aggregated = RecommendationAggregator.aggregate(collected: [(e1, [dirty]), (e2, [clean])])
        #expect(aggregated.count == 1)
        #expect(aggregated[0].name == "老婆，你理理我啊")
        #expect(aggregated[0].author == "羊羊不咩")
        #expect(aggregated[0].recommendCount == 2)
    }

    @Test func jinjiangProviderParsesHTMLAndJSONAndDefersPrimaryOriginToFreeSource() throws {
        let html = """
        <table class="cytable">
        <tr><td>作者</td><td>作品</td><td>类型</td><td>进度</td><td>字数</td></tr>
        <tr>
          <td><a href="oneauthor.php?authorid=1">墨香铜臭</a></td>
          <td><a href="onebook.php?novelid=3200611" title="简介：为你，所向披靡！&#10;标签：灵异神怪 情有独钟 仙侠修真">天官赐福</a></td>
          <td>原创-纯爱-架空历史-爱情-主受</td>
          <td>完结</td>
          <td>1093267</td>
        </tr>
        <tr>
          <td><a href="oneauthor.php?authorid=2">多木木多</a></td>
          <td><a href="onebook.php?novelid=12345" title="简介：清穿种田日常">清穿日常（剧名：卿卿日常）</a></td>
          <td>原创-言情-古色古香-爱情</td>
          <td>完结</td>
          <td>2497010</td>
        </tr>
        </table>
        """
        let htmlBooks = JinjiangRankingProvider.parseBookbaseHTML(html, kindTitle: "晋江纯爱")
        #expect(htmlBooks.count == 2)
        #expect(htmlBooks[0].name == "天官赐福")
        #expect(htmlBooks[0].author == "墨香铜臭")
        #expect(htmlBooks[0].wordCount == "1093267")
        #expect(htmlBooks[0].intro == "为你，所向披靡！")

        let appJSON = """
        {"code":"200","data":[{"channelName":"VIP金榜","data":[{"novelId":"8888","novelName":"难哄","authorName":"竹已","novelStep":"2","novelSize":"389931","novelIntroShort":"重逢甜文","cover":"https://img.example/nanhong.jpg"}]}]}
        """
        let jsonBooks = JinjiangRankingProvider.parseAppChannelJSON(Data(appJSON.utf8), kindTitle: "晋江言情金榜")
        #expect(jsonBooks.count == 1)
        #expect(jsonBooks[0].name == "难哄")
        #expect(jsonBooks[0].coverURL == "https://img.example/nanhong.jpg")

        let jjEntry = RecommendationSourceEntry(
            source: JinjiangRankingProvider.virtualSource(),
            kind: ExploreKind(title: "晋江纯爱", url: JinjiangRankingProvider.virtualSourceURL),
            specificity: 3
        )
        var freeSource = BookSource(bookSourceUrl: "https://free-novel.example", bookSourceName: "免费书源")
        freeSource.customOrder = 10
        let freeEntry = RecommendationSourceEntry(
            source: freeSource,
            kind: ExploreKind(title: "纯爱", url: "/danmei"),
            specificity: 3
        )
        let freeBook = SearchBook(
            bookURL: "https://free-novel.example/b/1",
            origin: freeSource.bookSourceUrl,
            originName: freeSource.bookSourceName,
            type: 0,
            name: "天官赐福",
            author: "墨香铜臭"
        )

        let aggregated = RecommendationAggregator.aggregate(collected: [
            (jjEntry, htmlBooks),
            (freeEntry, [freeBook])
        ])
        let tgcf = try #require(aggregated.first { $0.name == "天官赐福" })
        #expect(tgcf.isJinjiangRanked == true)
        #expect(tgcf.primaryOrigin.sourceURL == freeSource.bookSourceUrl)
        #expect(tgcf.wordCount == "109.3万字")
        #expect(tgcf.serialStatus == .completed)

        let qingchuan = try #require(aggregated.first { $0.name == "清穿日常" })
        #expect(qingchuan.isJinjiangRanked == true)
        #expect(qingchuan.primaryOrigin.sourceURL == JinjiangRankingProvider.virtualSourceURL)

        let jjOnly = RecommendationFeedEngine.evaluate(books: aggregated, onlyJinjiang: true)
        #expect(jjOnly.jinjiangCount == 2)
        #expect(jjOnly.items.count == 2)
    }

    @Test func samePageDetailAndChaptersReusesHTTPResponseWithoutSecondRequest() async {
        let transport = SamePageVerifyTransport()
        var source = BookSource(bookSourceUrl: "https://samepage.example", bookSourceName: "同页源")
        source.enabled = true
        source.ruleBookInfo = .init(name: "$.name", author: "$.author", intro: "$.intro", tocUrl: "$.tocUrl", wordCount: "$.words")
        source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let searchBook = SearchBook(
            bookURL: "https://samepage.example/book/1",
            origin: source.bookSourceUrl,
            originName: source.bookSourceName,
            type: 0,
            name: "一念永恒",
            author: "耳根"
        )
        let service = NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4.5)
        let report = await service.loadDetailAndChapters(searchBook: searchBook, source: source, maxTocPages: 1)

        #expect(report.hasReadableChapters == true)
        #expect(report.chapters.count == 2)
        #expect(report.isCompleteTOC == true)
        #expect(report.book.wordCount == "368万字")
        #expect(await transport.callCount() == 1)
    }

    @Test func sourceVerifierKeepsValidDiscardsBrokenFallsBackAndTripsDeadSource() async throws {
        let transport = VerifierTestTransport()
        let bookService = NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4.5)
        let searchService = BookSearchService(transport: transport, networkPolicy: .init())
        let verifier = RecommendationSourceVerifier(
            bookService: bookService,
            searchService: searchService,
            maxConcurrent: 1,
            maxPerHost: 2,
            maxConcurrentFallbackSearches: 1,
            maxKnownOriginsPerBook: 4,
            maxFallbackSearchSources: 5,
            probeHardDeadline: 5.0,
            fallbackHardDeadline: 6.0,
            cacheTTL: 3600
        )

        var deadSource = BookSource(bookSourceUrl: "https://dead.example", bookSourceName: "死目录源")
        deadSource.enabled = true
        deadSource.customOrder = 1
        deadSource.ruleBookInfo = .init(name: "$.name", author: "$.author")
        deadSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        var goodSource = BookSource(bookSourceUrl: "https://good.example", bookSourceName: "可用好源")
        goodSource.enabled = true
        goodSource.customOrder = 2
        goodSource.ruleBookInfo = .init(name: "$.name", author: "$.author", intro: "$.intro", wordCount: "$.words")
        goodSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        var searchSource = BookSource(bookSourceUrl: "https://search.example", bookSourceName: "快搜活源")
        searchSource.enabled = true
        searchSource.customOrder = 3
        searchSource.searchUrl = "/search?q={{key}}"
        searchSource.ruleSearch = .init(bookList: "$.results", name: "$.name", author: "$.author", bookUrl: "$.url")
        searchSource.ruleBookInfo = .init(name: "$.name", author: "$.author", intro: "$.intro")
        searchSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let dead1 = RecommendationOrigin(sourceURL: deadSource.bookSourceUrl, sourceName: deadSource.bookSourceName, bookURL: "https://dead.example/b/1", kindTitle: "纯爱")
        let dead2 = RecommendationOrigin(sourceURL: deadSource.bookSourceUrl, sourceName: deadSource.bookSourceName, bookURL: "https://dead.example/b/2", kindTitle: "纯爱")
        let dead3 = RecommendationOrigin(sourceURL: deadSource.bookSourceUrl, sourceName: deadSource.bookSourceName, bookURL: "https://dead.example/b/3", kindTitle: "纯爱")
        let good1 = RecommendationOrigin(sourceURL: goodSource.bookSourceUrl, sourceName: goodSource.bookSourceName, bookURL: "https://good.example/b/1", kindTitle: "纯爱")
        let goodFallback = RecommendationOrigin(sourceURL: goodSource.bookSourceUrl, sourceName: goodSource.bookSourceName, bookURL: "https://good.example/b/fallback", kindTitle: "纯爱")
        let jjMatchOrigin = RecommendationOrigin(sourceURL: JinjiangRankingProvider.virtualSourceURL, sourceName: JinjiangRankingProvider.virtualSourceName, bookURL: "https://www.jjwxc.net/onebook.php?novelid=100", kindTitle: "晋江纯爱")
        let jjMissingOrigin = RecommendationOrigin(sourceURL: JinjiangRankingProvider.virtualSourceURL, sourceName: JinjiangRankingProvider.virtualSourceName, bookURL: "https://www.jjwxc.net/onebook.php?novelid=999", kindTitle: "晋江纯爱")

        let candidates: [RecommendedBook] = [
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "死书一", author: "甲"), name: "死书一", author: "甲", primaryOrigin: dead1, candidateOrigins: [dead1]),
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "死书二", author: "乙"), name: "死书二", author: "乙", primaryOrigin: dead2, candidateOrigins: [dead2]),
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "死书三", author: "丙"), name: "死书三", author: "丙", primaryOrigin: dead3, candidateOrigins: [dead3]),
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "好书一", author: "丁"), name: "好书一", author: "丁", primaryOrigin: good1, candidateOrigins: [good1]),
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "换源书", author: "戊"), name: "换源书", author: "戊", primaryOrigin: dead1, candidateOrigins: [dead1, goodFallback]),
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "天官赐福", author: "墨香铜臭"), name: "天官赐福", author: "墨香铜臭", isJinjiangRanked: true, primaryOrigin: jjMatchOrigin, candidateOrigins: [jjMatchOrigin]),
            RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "谁教你这么当狼的", author: "顾曲澜汐"), name: "谁教你这么当狼的", author: "顾曲澜汐", isJinjiangRanked: true, primaryOrigin: jjMissingOrigin, candidateOrigins: [jjMissingOrigin])
        ]

        var verified: [VerifiedRecommendationBook] = []
        var discarded: [String] = []
        var lastProgress: RecommendationVerificationProgress?
        for await event in verifier.verifyBooksStream(
            categoryID: RecommendationCategory.danmei.id,
            candidates: candidates,
            sources: [deadSource, goodSource, searchSource]
        ) {
            switch event {
            case .verified(let item):
                verified.append(item)
            case .discarded(let bookID, _, _):
                discarded.append(bookID)
            case .progress(let progress):
                lastProgress = progress
            }
        }

        let verifiedNames = Set(verified.map(\.recommendedBook.name))
        #expect(verifiedNames == ["好书一", "换源书", "天官赐福"])
        #expect(discarded.count == 4)
        #expect(lastProgress?.trippedSources == 1)
        // Circuit breaker tripped dead.example after 2 failures, so dead/b/3 was never requested
        #expect(await transport.deadHostCalls() == 2)

        let tgcf = try #require(verified.first { $0.recommendedBook.name == "天官赐福" })
        #expect(tgcf.recommendedBook.isJinjiangRanked == true)
        #expect(tgcf.recommendedBook.primaryOrigin.sourceURL == searchSource.bookSourceUrl)
        #expect(tgcf.chapters.count == 2)

        let goodVerified = try #require(verified.first { $0.recommendedBook.name == "好书一" })
        #expect(goodVerified.recommendedBook.wordCount == "125万字")
        #expect(goodVerified.isCompleteTOC == true)
    }

    @Test func bogusUndefinedNextTocUrlIsIgnoredAndBrokenPageTwoRejectedInFavorOfSinglePage() async throws {
        let transport = PaginationSafetyTransport()
        let bookService = NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 3.5)

        // 1. Source whose nextTocUrl evaluates to literal "undefined" (real zzdushu bug) must ignore it without 404
        var undefinedSource = BookSource(bookSourceUrl: "https://undef.example", bookSourceName: "防undefined源")
        undefinedSource.enabled = true
        undefinedSource.ruleBookInfo = .init(name: "$.name", author: "$.author")
        undefinedSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url", nextTocUrl: "$.nextUrl")

        let undefSearch = SearchBook(bookURL: "https://undef.example/b/1", origin: undefinedSource.bookSourceUrl, originName: undefinedSource.bookSourceName, type: 0, name: "人间万物主", author: "祈安年")
        let undefReport = await bookService.loadDetailAndChapters(searchBook: undefSearch, source: undefinedSource, maxTocPages: 2)
        #expect(undefReport.isUsable == true)
        #expect(undefReport.chapters.count == 2)
        #expect(await transport.requestedUndefinedURL() == false)

        // 2. Source whose page 2 returns real 404 must be rejected by verifier in favor of healthy single-page source
        var brokenPaginated = BookSource(bookSourceUrl: "https://brokenpage2.example", bookSourceName: "分页坏源")
        brokenPaginated.enabled = true
        brokenPaginated.customOrder = 1
        brokenPaginated.ruleBookInfo = .init(name: "$.name", author: "$.author")
        brokenPaginated.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url", nextTocUrl: "$.nextUrl")

        var singlePageGood = BookSource(bookSourceUrl: "https://singlegood.example", bookSourceName: "单页好源")
        singlePageGood.enabled = true
        singlePageGood.customOrder = 50
        singlePageGood.ruleBookInfo = .init(name: "$.name", author: "$.author")
        singlePageGood.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let verifier = RecommendationSourceVerifier(
            bookService: bookService,
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 2,
            maxFallbackSearchSources: 0
        )
        let badOrigin = RecommendationOrigin(sourceURL: brokenPaginated.bookSourceUrl, sourceName: brokenPaginated.bookSourceName, bookURL: "https://brokenpage2.example/b/1", kindTitle: "玄幻")
        let goodOrigin = RecommendationOrigin(sourceURL: singlePageGood.bookSourceUrl, sourceName: singlePageGood.bookSourceName, bookURL: "https://singlegood.example/b/1", kindTitle: "玄幻")
        let onlyBadBook = RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "仅坏分页书", author: "甲"), name: "仅坏分页书", author: "甲", primaryOrigin: badOrigin, candidateOrigins: [badOrigin])
        let dualBook = RecommendedBook(id: RecommendationAggregator.canonicalBookKey(name: "双源书", author: "乙"), name: "双源书", author: "乙", primaryOrigin: badOrigin, candidateOrigins: [badOrigin, goodOrigin])

        var verified: [VerifiedRecommendationBook] = []
        var discardedCount = 0
        for await event in verifier.verifyBooksStream(
            categoryID: RecommendationCategory.xuanhuan.id,
            candidates: [onlyBadBook, dualBook],
            sources: [brokenPaginated, singlePageGood]
        ) {
            if case .verified(let item) = event { verified.append(item) }
            if case .discarded = event { discardedCount += 1 }
        }
        #expect(discardedCount == 1)
        #expect(verified.count == 1)
        #expect(verified[0].recommendedBook.name == "双源书")
        #expect(verified[0].source.bookSourceUrl == singlePageGood.bookSourceUrl)
        #expect(verified[0].isCompleteTOC == true)

        // 3. Fast-verify mode parses at most 5 chapters from a 20-chapter book and marks isCompleteTOC = false
        let fastSearch = SearchBook(bookURL: "https://singlegood.example/b/many", origin: singlePageGood.bookSourceUrl, originName: singlePageGood.bookSourceName, type: 0, name: "长篇书", author: "丙")
        let fastReport = await bookService.loadDetailAndChapters(searchBook: fastSearch, source: singlePageGood, maxTocPages: 1, maxChaptersToParse: 5)
        #expect(fastReport.isUsable == true)
        #expect(fastReport.chapters.count == 5)
        #expect(fastReport.isCompleteTOC == false)
    }

    @Test func dynamicDeadlineScalesByStepsAndTimeoutCircuitBreakerToleratesThreeSlowBooks() async {
        var step1Source = BookSource(bookSourceUrl: "https://step1.example", bookSourceName: "单步源")
        step1Source.ruleBookInfo = .init(name: "$.name")
        step1Source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        var step2Source = BookSource(bookSourceUrl: "https://step2.example", bookSourceName: "两步源")
        step2Source.ruleBookInfo = .init(name: "$.name", tocUrl: "$.tocUrl")
        step2Source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        var step3Source = BookSource(bookSourceUrl: "https://step3.example", bookSourceName: "三步源")
        step3Source.ruleBookInfo = .init(name: "$.name", tocUrl: "$.tocUrl")
        step3Source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url", nextTocUrl: "$.next")

        let defaultVerifier = RecommendationSourceVerifier()
        #expect(RecommendationSourceVerifier.expectedProbeSteps(for: step1Source) == 1)
        #expect(RecommendationSourceVerifier.expectedProbeSteps(for: step2Source) == 2)
        #expect(RecommendationSourceVerifier.expectedProbeSteps(for: step3Source) == 3)
        #expect(defaultVerifier.effectiveProbeDeadline(for: step1Source) == 6.0)
        #expect(defaultVerifier.effectiveProbeDeadline(for: step2Source) == 9.0)
        #expect(defaultVerifier.effectiveProbeDeadline(for: step3Source) > 11.0)

        // Timeout-tolerant circuit breaker: 3 consecutive timeouts do NOT trip the source, so book #4 succeeds!
        let transport = TimeoutRecoveryTransport()
        var flakySource = BookSource(bookSourceUrl: "https://flaky.example", bookSourceName: "偶发慢源")
        flakySource.enabled = true
        flakySource.ruleBookInfo = .init(name: "$.name", author: "$.author")
        flakySource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 2.0),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 1,
            maxPerHost: 1,
            maxFallbackSearchSources: 0,
            probeHardDeadline: 0.25
        )
        let books = (1...4).map { idx in
            let origin = RecommendationOrigin(sourceURL: flakySource.bookSourceUrl, sourceName: flakySource.bookSourceName, bookURL: "https://flaky.example/b/\(idx)", kindTitle: "玄幻")
            return RecommendedBook(
                id: RecommendationAggregator.canonicalBookKey(name: "慢书\(idx)", author: "甲"),
                name: "慢书\(idx)",
                author: "甲",
                primaryOrigin: origin,
                candidateOrigins: [origin]
            )
        }

        var verifiedNames: [String] = []
        var timedOutDiscards = 0
        var lastTripped = 0
        for await event in verifier.verifyBooksStream(
            categoryID: RecommendationCategory.xuanhuan.id,
            candidates: books,
            sources: [flakySource]
        ) {
            switch event {
            case .verified(let item):
                verifiedNames.append(item.recommendedBook.name)
            case .discarded(_, _, let timedOut):
                if timedOut { timedOutDiscards += 1 }
            case .progress(let progress):
                lastTripped = progress.trippedSources
            }
        }
        #expect(timedOutDiscards == 3)
        #expect(verifiedNames == ["慢书4"])
        #expect(lastTripped == 0)
    }

    @Test func qidianQQReadingWeReadFanqieParsersExtractRealFixtures() throws {
        // 1. 起点 m.qidian.com SSR fixture
        let qidianHTML = """
        <div class="y-list__content">
          <div class="y-list__item" data-index="0">
            <a href="//m.qidian.com/book/1040765595/" class="_bookItem_1i1u2_93">
              <img src="https://imgservices-1252317822.image.myqcloud.com/coco/s06272023/b412ecf2.e7k0cq.png"
                   data-src="//bookcover.yuewen.com/qdbimg/349573/1040765595/180" alt="夜无疆在线阅读">
              <div class="_bookItemRight_1i1u2_98">
                <div class="_topTitle_1i1u2_157"><h2 class="_title_1i1u2_355">夜无疆</h2></div>
                <p class="_bookDesc_1i1u2_103">那一天太阳落下再也没有升起，大世重开。</p>
                <p class="_subTitle_1i1u2_406">辰东 <em>·</em> 玄幻 <em>·</em> 433.97万字</p>
              </div>
            </a>
          </div>
        </div>
        """
        let qdBooks = QidianRankingProvider.parseRankHTML(qidianHTML, kindTitle: "起点玄幻")
        #expect(qdBooks.count == 1)
        #expect(qdBooks[0].name == "夜无疆")
        #expect(qdBooks[0].author == "辰东")
        #expect(qdBooks[0].wordCount == "433.97万字")
        #expect(qdBooks[0].kind == "玄幻")
        #expect(qdBooks[0].bookURL == "https://m.qidian.com/book/1040765595/")
        #expect(qdBooks[0].coverURL == "https://bookcover.yuewen.com/qdbimg/349573/1040765595/180")
        #expect(qdBooks[0].origin == QidianRankingProvider.virtualSourceURL)

        // 2. QQ阅读 book.qq.com SSR fixture + CategoryFilter + cover formula
        let qqHTML = """
        <div class="book-large rank-book">
          <a title="《百花杀》影视原著" href="//book.qq.com/book-detail/61798231" class="wrap">
            <div class="content">
              <h4 class="title ypc-link">《百花杀》影视原著</h4>
              <p class="intro">重生归来执掌风云的古代言情佳作。</p>
              <p class="other">
                <object>
                  <a href="//book.qq.com/book-writer/1001">锦凰</a>
                  <a href="//book.qq.com/book-cate/30013-30014-0-0-0-0-0-1"> ·宅斗 </a>
                </object>
                <span>·完结</span>
                <span>·188.5万字</span>
              </p>
            </div>
          </a>
        </div>
        <div class="book-large rank-book">
          <a title="全民转职" href="//book.qq.com/book-detail/61313205" class="wrap">
            <div class="content">
              <h4 class="title ypc-link">全民转职</h4>
              <p class="intro">全球转职时代神话降临。</p>
              <p class="other">
                <object>
                  <a href="//book.qq.com/book-writer/1002">晚风吹海狼浪</a>
                  <a href="//book.qq.com/book-cate/20019-20026-0-0-0-0-0-1"> ·异能 </a>
                </object>
                <span>·连载</span>
                <span>·5.6万字</span>
              </p>
            </div>
          </a>
        </div>
        """
        let qqAll = QQReadingRankingProvider.parseRankHTML(qqHTML, kindTitle: "QQ阅读热销榜")
        #expect(qqAll.count == 2)
        #expect(qqAll[0].name == "百花杀")
        #expect(qqAll[0].author == "锦凰")
        #expect(qqAll[0].wordCount == "188.5万字")
        #expect(qqAll[0].kind == "宅斗,完结")
        #expect(qqAll[0].coverURL == "https://wfqqreader-1252317822.image.myqcloud.com/cover/231/61798231/t6_61798231.jpg")
        let ancientFilter = QQReadingRankingProvider.CategoryFilter(allowedCategoryIDs: ["30013"], allowedKeywords: ["宅斗", "古言"])
        let qqFiltered = QQReadingRankingProvider.parseRankHTML(qqHTML, kindTitle: "QQ阅读古言", categoryFilter: ancientFilter)
        #expect(qqFiltered.count == 1)
        #expect(qqFiltered[0].name == "百花杀")

        // 3. 微信读书 JSON API fixture + editorial cleanup + onlyCompleted/onlyNovels filters
        let weReadJSON = """
        {
          "books": [
            {
              "bookInfo": {
                "bookId": "22261199",
                "title": "牧神记（同名国漫原著）",
                "author": "宅猪著\\n某人 译",
                "cover": "https://cdn.weread.qq.com/weread/cover/16/t6_22261199.jpg",
                "intro": "大墟的祖训说，天黑，别出门。",
                "category": "男生小说-东方玄幻",
                "finished": 1
              }
            },
            {
              "bookInfo": {
                "bookId": "33333333",
                "title": "青山",
                "author": "会说话的肘子",
                "cover": "https://cdn.weread.qq.com/weread/cover/16/t6_33333333.jpg",
                "intro": "洛城夜幕下的少年奇旅。",
                "category": "男生小说-东方玄幻",
                "finished": 0
              }
            },
            {
              "bookInfo": {
                "bookId": "44444444",
                "title": "AI提效（微信读书特别版）",
                "author": "秋叶",
                "cover": "https://cdn.weread.qq.com/weread/cover/16/t6_44444444.jpg",
                "intro": "办公提效工具书。",
                "category": "计算机-人工智能",
                "finished": 1
              }
            }
          ]
        }
        """
        let wrNovels = WeReadRankingProvider.parseCategoryJSON(Data(weReadJSON.utf8), kindTitle: "微信读书总榜", onlyCompleted: false, onlyNovels: true)
        #expect(wrNovels.count == 2)
        #expect(wrNovels[0].name == "牧神记")
        #expect(wrNovels[0].author == "宅猪")
        #expect(wrNovels[0].kind == "东方玄幻,完结")
        #expect(wrNovels[1].name == "青山")
        #expect(wrNovels[1].kind == "东方玄幻,连载")
        let wrCompleted = WeReadRankingProvider.parseCategoryJSON(Data(weReadJSON.utf8), kindTitle: "微信读书完结榜", onlyCompleted: true, onlyNovels: true)
        #expect(wrCompleted.count == 1)
        #expect(wrCompleted[0].name == "牧神记")

        // 4. 番茄小说 JSON API fixture + 2025-2026 recency + Baihe exclusion
        let fanqieJSON = """
        {
          "code": 0,
          "data": {
            "data": [
              {
                "book_id": "7500112233",
                "book_name": "都重生了，谁还装富二代啊",
                "author": "爱和美式",
                "category": "都市日常",
                "creation_status": "1",
                "score": "9.1",
                "word_number": "865000",
                "create_time": "2026-04-18T12:00:00+08:00",
                "thumb_url": "https://p3-novel.byteimg.com/cover/1.jpg",
                "abstract": "重回大学时代开启全新人生。"
              },
              {
                "book_id": "7000112233",
                "book_name": "五年前老完结",
                "author": "老作者",
                "category": "都市日常",
                "creation_status": "0",
                "score": "9.4",
                "word_number": "2200000",
                "create_time": "2021-05-01T10:00:00+08:00",
                "thumb_url": "https://p3-novel.byteimg.com/cover/2.jpg",
                "abstract": "多年前完结老书。"
              },
              {
                "book_id": "7500998877",
                "book_name": "双女主甜文",
                "author": "某作者",
                "category": "双女主",
                "creation_status": "1",
                "score": "9.0",
                "word_number": "500000",
                "create_time": "2026-06-01T10:00:00+08:00",
                "abstract": "百合题材自动屏蔽。"
              }
            ]
          }
        }
        """
        let fqFresh = FanqieRankingProvider.parseCategoryJSON(Data(fanqieJSON.utf8), kindTitle: "番茄都市日常", minCreateYear: 2025)
        #expect(fqFresh.count == 1)
        #expect(fqFresh[0].name == "都重生了，谁还装富二代啊")
        #expect(fqFresh[0].author == "爱和美式")
        #expect(fqFresh[0].wordCount == "865000")
        #expect(fqFresh[0].kind == "都市日常,连载,9.1分")
        #expect(fqFresh[0].coverURL == "https://p3-novel.byteimg.com/cover/1.jpg")
        #expect(fqFresh[0].origin == FanqieRankingProvider.virtualSourceURL)
    }

    @Test func multiPlatformAggregationMergesPlatformsPrefersRealOriginAndFiltersFeed() throws {
        var freeSource = BookSource(bookSourceUrl: "https://free-hub.example", bookSourceName: "免费书源A")
        freeSource.customOrder = 5
        let freeEntry = RecommendationSourceEntry(source: freeSource, kind: ExploreKind(title: "玄幻", url: "/xh"), specificity: 3)
        let qdEntry = RecommendationSourceEntry(source: OfficialRankingPlatform.qidian.virtualSource(), kind: ExploreKind(title: "起点玄幻", url: OfficialRankingPlatform.qidian.virtualSourceURL), specificity: 3)
        let qqEntry = RecommendationSourceEntry(source: OfficialRankingPlatform.qqReading.virtualSource(), kind: ExploreKind(title: "QQ阅读玄幻", url: OfficialRankingPlatform.qqReading.virtualSourceURL), specificity: 3)
        let wrEntry = RecommendationSourceEntry(source: OfficialRankingPlatform.weRead.virtualSource(), kind: ExploreKind(title: "微信读书玄幻", url: OfficialRankingPlatform.weRead.virtualSourceURL), specificity: 3)
        let fqEntry = RecommendationSourceEntry(source: OfficialRankingPlatform.fanqie.virtualSource(), kind: ExploreKind(title: "番茄玄幻", url: OfficialRankingPlatform.fanqie.virtualSourceURL), specificity: 3)

        let qdBook = SearchBook(bookURL: "https://m.qidian.com/book/1/", origin: OfficialRankingPlatform.qidian.virtualSourceURL, originName: "起点中文网", type: 0, name: "剑来", author: "烽火戏诸侯")
        let qqBook = SearchBook(bookURL: "https://book.qq.com/book-detail/1", origin: OfficialRankingPlatform.qqReading.virtualSourceURL, originName: "QQ阅读", type: 0, name: "剑来", author: "烽火戏诸侯")
        let wrBook = SearchBook(bookURL: "https://weread.qq.com/web/bookDetail/1", origin: OfficialRankingPlatform.weRead.virtualSourceURL, originName: "微信读书", type: 0, name: "剑来", author: "烽火戏诸侯")
        let freeBook = SearchBook(bookURL: "https://free-hub.example/b/1", origin: freeSource.bookSourceUrl, originName: freeSource.bookSourceName, type: 0, name: "剑来", author: "烽火戏诸侯")
        let fqBook = SearchBook(bookURL: "https://fanqienovel.com/page/999", origin: OfficialRankingPlatform.fanqie.virtualSourceURL, originName: "番茄小说", type: 0, name: "凡骨", author: "壹更大师")

        let aggregated = RecommendationAggregator.aggregate(collected: [
            (qdEntry, [qdBook]),
            (qqEntry, [qqBook]),
            (wrEntry, [wrBook]),
            (freeEntry, [freeBook]),
            (fqEntry, [fqBook])
        ])

        let jianlai = try #require(aggregated.first { $0.name == "剑来" })
        #expect(jianlai.rankedPlatforms == [.qidian, .qqReading, .weRead])
        #expect(jianlai.primaryOrigin.sourceURL == freeSource.bookSourceUrl)
        #expect(jianlai.orderedRankedPlatforms(preferringFemaleOrder: false) == [.qidian, .qqReading, .weRead])

        let qdFeed = RecommendationFeedEngine.evaluate(books: aggregated, platformFilter: .qidian)
        #expect(qdFeed.count(for: .qidian) == 1)
        #expect(qdFeed.count(for: .qqReading) == 1)
        #expect(qdFeed.count(for: .weRead) == 1)
        #expect(qdFeed.count(for: .fanqie) == 1)
        #expect(qdFeed.items.map(\.book.name) == ["剑来"])

        let fqFeed = RecommendationFeedEngine.evaluate(books: aggregated, platformFilter: .fanqie)
        #expect(fqFeed.items.map(\.book.name) == ["凡骨"])

        // Verify mergeSnapshots unions newly discovered official ranking platforms onto cached books.
        let cachedBook = RecommendedBook(
            id: jianlai.id,
            name: "剑来",
            author: "烽火戏诸侯",
            rankedPlatforms: [.qidian],
            primaryOrigin: jianlai.primaryOrigin,
            candidateOrigins: [jianlai.primaryOrigin]
        )
        let existingSnap = RecommendationCategorySnapshot(categoryID: "xuanhuan", updatedAt: Date(timeIntervalSince1970: 100), books: [cachedBook], attemptedSourceCount: 1, succeededSourceCount: 1)
        let incomingSnap = RecommendationCategorySnapshot(categoryID: "xuanhuan", updatedAt: Date(timeIntervalSince1970: 200), books: [jianlai], attemptedSourceCount: 4, succeededSourceCount: 4)
        let merged = RecommendationAggregator.mergeSnapshots(existing: existingSnap, incoming: incomingSnap).merged
        #expect(merged.books.first?.rankedPlatforms == [.qidian, .qqReading, .weRead])
    }

    @Test func legacyJinjiangCodableMigratesIntoRankedPlatforms() throws {
        let legacyJSON = """
        {
          "id": "天官赐福\\u0000墨香铜臭",
          "name": "天官赐福",
          "author": "墨香铜臭",
          "serialStatus": "completed",
          "isJinjiangRanked": true,
          "rankedPlatforms": ["jinjiang", "qimao"],
          "primaryOrigin": {
            "sourceURL": "https://free.example",
            "sourceName": "免费源",
            "bookURL": "https://free.example/1",
            "kindTitle": "纯爱"
          },
          "candidateOrigins": [
            {
              "sourceURL": "https://free.example",
              "sourceName": "免费源",
              "bookURL": "https://free.example/1",
              "kindTitle": "纯爱"
            }
          ],
          "sourceOrder": 1
        }
        """
        let decoded = try JSONDecoder().decode(RecommendedBook.self, from: Data(legacyJSON.utf8))
        #expect(decoded.isJinjiangRanked == true)
        #expect(decoded.rankedPlatforms == [.jinjiang])

        var multi = decoded
        multi.rankedPlatforms.insert(.weRead)
        let reencoded = try JSONEncoder().encode(multi)
        let roundTrip = try JSONDecoder().decode(RecommendedBook.self, from: reencoded)
        #expect(roundTrip.rankedPlatforms == [.jinjiang, .weRead])
        #expect(roundTrip.isJinjiangRanked == true)
    }

    @Test func officialRankedVirtualBooksUseFallbackSearchWhileUnrankedSingleSourceDoesNot() async {
        let transport = MultiPlatformVerifierTransport()
        var deadSource = BookSource(bookSourceUrl: "https://dead-only.example", bookSourceName: "失效源")
        deadSource.enabled = true
        deadSource.ruleBookInfo = .init(name: "$.name", author: "$.author")
        deadSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        var searchSource = BookSource(bookSourceUrl: "https://fallback-good.example", bookSourceName: "搜索好源")
        searchSource.enabled = true
        searchSource.searchUrl = "https://fallback-good.example/search?q={{key}}"
        searchSource.ruleSearch = .init(bookList: "$.results", name: "$.name", author: "$.author", bookUrl: "$.url")
        searchSource.ruleBookInfo = .init(name: "$.name", author: "$.author", intro: "$.intro")
        searchSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let qidianOrigin = RecommendationOrigin(
            sourceURL: OfficialRankingPlatform.qidian.virtualSourceURL,
            sourceName: OfficialRankingPlatform.qidian.displayName,
            bookURL: "https://m.qidian.com/book/1040765595/",
            kindTitle: "起点玄幻"
        )
        let qidianBook = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "夜无疆", author: "辰东"),
            name: "夜无疆",
            author: "辰东",
            rankedPlatforms: [.qidian],
            primaryOrigin: qidianOrigin,
            candidateOrigins: [qidianOrigin]
        )
        let unrankedDeadOrigin = RecommendationOrigin(
            sourceURL: deadSource.bookSourceUrl,
            sourceName: deadSource.bookSourceName,
            bookURL: "https://dead-only.example/b/1",
            kindTitle: "玄幻"
        )
        let unrankedDeadBook = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "单源死书", author: "路人"),
            name: "单源死书",
            author: "路人",
            primaryOrigin: unrankedDeadOrigin,
            candidateOrigins: [unrankedDeadOrigin]
        )

        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4.5),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 4,
            maxFallbackSearchSources: 5,
            probeHardDeadline: 3.0,
            fallbackHardDeadline: 4.0
        )

        var verified: [VerifiedRecommendationBook] = []
        var discardedIDs: [String] = []
        for await event in verifier.verifyBooksStream(
            categoryID: RecommendationCategory.xuanhuan.id,
            candidates: [qidianBook, unrankedDeadBook],
            sources: [deadSource, searchSource]
        ) {
            switch event {
            case .verified(let item): verified.append(item)
            case .discarded(let id, _, _): discardedIDs.append(id)
            case .progress: break
            }
        }

        #expect(verified.count == 1)
        #expect(verified[0].recommendedBook.name == "夜无疆")
        #expect(verified[0].recommendedBook.rankedPlatforms == [.qidian])
        #expect(verified[0].recommendedBook.primaryOrigin.sourceURL == searchSource.bookSourceUrl)
        #expect(discardedIDs == [unrankedDeadBook.id])
        #expect(await transport.searchedQueries().contains("夜无疆"))
        #expect(!(await transport.searchedQueries().contains("单源死书")))
    }

    @Test func sourceSummaryMatchesPerCategoryCountsAndPaginatedCounts() throws {
        var s1 = BookSource(bookSourceUrl: "https://s1.example", bookSourceName: "源1")
        s1.enabled = true; s1.enabledExplore = true
        s1.exploreUrl = "玄幻::/xh_{{page}}&&都市::/urban&&仙侠::/xx_{{page}}"
        var s2 = BookSource(bookSourceUrl: "https://s2.example", bookSourceName: "源2")
        s2.enabled = true; s2.enabledExplore = true
        s2.exploreUrl = "玄幻小说::/xh2&&古代言情::/gy_<,{{page}}>"
        var disabled = BookSource(bookSourceUrl: "https://s3.example", bookSourceName: "禁用源")
        disabled.enabled = false; disabled.enabledExplore = true
        disabled.exploreUrl = "玄幻::/disabled_{{page}}"

        let sources = [s1, s2, disabled]
        let summary = RecommendationTaxonomy.sourceSummary(from: sources)
        for cat in RecommendationCategory.allCategories {
            let entries = RecommendationTaxonomy.matchedEntries(for: cat, from: sources)
            #expect(summary.counts[cat.id] == entries.count)
            #expect(summary.paginatedCounts[cat.id] == entries.filter(\.supportsPagination).count)
        }
        #expect(summary.counts[RecommendationCategory.xuanhuan.id] == 2)
        #expect(summary.paginatedCounts[RecommendationCategory.xuanhuan.id] == 1)
        #expect(summary.paginatedCounts[RecommendationCategory.ancientRomance.id] == 1)
    }

    @Test func mergeSnapshotsPreservesVerifiedPrimaryOriginUnlessExplicitlyPromoted() throws {
        let verifiedOrigin = RecommendationOrigin(sourceURL: "https://fast.example", sourceName: "快单页源", bookURL: "https://fast.example/1", kindTitle: "仙侠")
        let brokenLowOrderOrigin = RecommendationOrigin(sourceURL: "https://slow-biquge.example", sourceName: "慢分页源", bookURL: "https://slow-biquge.example/1", kindTitle: "仙侠")
        let key = RecommendationAggregator.canonicalBookKey(name: "开局护送未亡人", author: "小忍超可爱")

        let existingVerified = RecommendationCategorySnapshot(
            categoryID: RecommendationCategory.xianxia.id,
            updatedAt: Date(timeIntervalSince1970: 100),
            books: [RecommendedBook(id: key, name: "开局护送未亡人", author: "小忍超可爱", primaryOrigin: verifiedOrigin, candidateOrigins: [verifiedOrigin], sourceOrder: 150)],
            attemptedSourceCount: 1,
            succeededSourceCount: 1
        )
        let incomingRaw = RecommendationCategorySnapshot(
            categoryID: RecommendationCategory.xianxia.id,
            updatedAt: Date(timeIntervalSince1970: 200),
            books: [RecommendedBook(id: key, name: "开局护送未亡人", author: "小忍超可爱", rankedPlatforms: [.qidian], primaryOrigin: brokenLowOrderOrigin, candidateOrigins: [brokenLowOrderOrigin], sourceOrder: 18)],
            attemptedSourceCount: 2,
            succeededSourceCount: 2
        )

        // Default overlap merge MUST NOT overwrite verified primaryOrigin with lower-order unverified origin
        let overlapMerged = RecommendationAggregator.mergeSnapshots(
            existing: existingVerified,
            incoming: incomingRaw,
            preferIncomingPrimary: false
        ).merged
        #expect(overlapMerged.books[0].primaryOrigin.sourceURL == verifiedOrigin.sourceURL)
        #expect(overlapMerged.books[0].rankedPlatforms == [.qidian])

        // Freshly verified incoming snapshot with preferIncomingPrimary: true SHOULD promote its primaryOrigin
        let promotedMerged = RecommendationAggregator.mergeSnapshots(
            existing: existingVerified,
            incoming: incomingRaw,
            preferIncomingPrimary: true
        ).merged
        #expect(promotedMerged.books[0].primaryOrigin.sourceURL == brokenLowOrderOrigin.sourceURL)
    }

    @Test func verifierUpgradesStalePaginatedCacheToFastSinglePageSource() async {
        let transport = PaginatedUpgradeTransport()
        var paginatedSource = BookSource(bookSourceUrl: "https://paginated.example", bookSourceName: "慢分页笔趣阁")
        paginatedSource.enabled = true; paginatedSource.customOrder = 18
        paginatedSource.ruleBookInfo = .init(name: "$.name", author: "$.author")
        paginatedSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url", nextTocUrl: "$.nextUrls")

        var fastSingleSource = BookSource(bookSourceUrl: "https://singlefast.example", bookSourceName: "快单页源")
        fastSingleSource.enabled = true; fastSingleSource.customOrder = 120
        fastSingleSource.ruleBookInfo = .init(name: "$.name", author: "$.author")
        fastSingleSource.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let key = RecommendationAggregator.canonicalBookKey(name: "修仙快书", author: "甲")
        let pagOrigin = RecommendationOrigin(sourceURL: paginatedSource.bookSourceUrl, sourceName: paginatedSource.bookSourceName, bookURL: "https://paginated.example/b/1", kindTitle: "仙侠")
        let fastOrigin = RecommendationOrigin(sourceURL: fastSingleSource.bookSourceUrl, sourceName: fastSingleSource.bookSourceName, bookURL: "https://singlefast.example/b/1", kindTitle: "仙侠")
        let book = RecommendedBook(id: key, name: "修仙快书", author: "甲", primaryOrigin: pagOrigin, candidateOrigins: [pagOrigin, fastOrigin], sourceOrder: 18)

        let staleCache: [String: ResolvedBookOrigin] = [
            key: ResolvedBookOrigin(sourceURL: paginatedSource.bookSourceUrl, sourceName: paginatedSource.bookSourceName, bookURL: pagOrigin.bookURL, updatedAt: Date())
        ]
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4.0),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 2,
            maxFallbackSearchSources: 0
        )

        var verified: [VerifiedRecommendationBook] = []
        for await event in verifier.verifyBooksStream(
            categoryID: RecommendationCategory.xianxia.id,
            candidates: [book],
            sources: [paginatedSource, fastSingleSource],
            resolvedOrigins: staleCache
        ) {
            if case .verified(let item) = event {
                verified.append(item)
            }
        }
        #expect(verified.count == 1)
        #expect(verified[0].source.bookSourceUrl == fastSingleSource.bookSourceUrl)
        #expect(verified[0].usedCache == false)
        #expect(verified[0].isCompleteTOC == true)
    }

    @Test func concurrentPaginatedTOCLoaderPreservesExactChapterOrder() async {
        let transport = ConcurrentBatchTOCTransport()
        var source = BookSource(bookSourceUrl: "https://batchtoc.example", bookSourceName: "并发分页源")
        source.enabled = true
        source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url", nextTocUrl: "$.nextUrls")

        let book = Book(bookUrl: "https://batchtoc.example/b/1", name: "长篇分页测试", author: "作者", origin: source.bookSourceUrl)
        let service = NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 5.0)
        let report = await service.loadChapters(book: book, source: source, maxPages: 20)

        #expect(report.pagesVisited == 10)
        #expect(report.chapters.count == 20)
        let expectedTitles = (1...20).map { "第\($0)章" }
        #expect(report.chapters.map(\.title) == expectedTitles)
    }

    @Test func officialRanksRecordMergeRoundTripAndSortFreshRankFirstInFeed() throws {
        var s1 = BookSource(bookSourceUrl: "https://p1.example", bookSourceName: "免费源1"); s1.customOrder = 1
        var s2 = BookSource(bookSourceUrl: "https://p2.example", bookSourceName: "免费源2"); s2.customOrder = 2
        var s3 = BookSource(bookSourceUrl: "https://p3.example", bookSourceName: "免费源3"); s3.customOrder = 3
        let kind = ExploreKind(title: "仙侠", url: "/xx")
        let e1 = RecommendationSourceEntry(source: s1, kind: kind, specificity: 3)
        let e2 = RecommendationSourceEntry(source: s2, kind: kind, specificity: 3)
        let e3 = RecommendationSourceEntry(source: s3, kind: kind, specificity: 3)
        let qdEntry = RecommendationSourceEntry(
            source: OfficialRankingPlatform.qidian.virtualSource(),
            kind: ExploreKind(title: "起点仙侠", url: OfficialRankingPlatform.qidian.virtualSourceURL),
            specificity: 3
        )

        let qd1 = SearchBook(bookURL: "https://m.qidian.com/book/1/", origin: OfficialRankingPlatform.qidian.virtualSourceURL, originName: "起点中文网", type: 0, name: "让仙门再次伟大", author: "作者甲")
        let qd2 = SearchBook(bookURL: "https://m.qidian.com/book/2/", origin: OfficialRankingPlatform.qidian.virtualSourceURL, originName: "起点中文网", type: 0, name: "剑烛大荒", author: "作者乙")
        let qd3Old = SearchBook(bookURL: "https://m.qidian.com/book/3/", origin: OfficialRankingPlatform.qidian.virtualSourceURL, originName: "起点中文网", type: 0, name: "老经典仙侠", author: "老作者")

        let f1Old = SearchBook(bookURL: "https://p1.example/old", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "老经典仙侠", author: "老作者")
        let f2Old = SearchBook(bookURL: "https://p2.example/old", origin: s2.bookSourceUrl, originName: s2.bookSourceName, type: 0, name: "老经典仙侠", author: "老作者")
        let f3Old = SearchBook(bookURL: "https://p3.example/old", origin: s3.bookSourceUrl, originName: s3.bookSourceName, type: 0, name: "老经典仙侠", author: "老作者")
        let f1New = SearchBook(bookURL: "https://p1.example/new1", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "让仙门再次伟大", author: "作者甲")
        let f1New2 = SearchBook(bookURL: "https://p1.example/new2", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "剑烛大荒", author: "作者乙")
        let unrankedHot1 = SearchBook(bookURL: "https://p1.example/unr", origin: s1.bookSourceUrl, originName: s1.bookSourceName, type: 0, name: "无榜老书", author: "丙")
        let unrankedHot2 = SearchBook(bookURL: "https://p2.example/unr", origin: s2.bookSourceUrl, originName: s2.bookSourceName, type: 0, name: "无榜老书", author: "丙")
        let unrankedHot3 = SearchBook(bookURL: "https://p3.example/unr", origin: s3.bookSourceUrl, originName: s3.bookSourceName, type: 0, name: "无榜老书", author: "丙")

        let aggregated = RecommendationAggregator.aggregate(collected: [
            (qdEntry, [qd1, qd2, qd3Old]),
            (e1, [f1Old, f1New, f1New2, unrankedHot1]),
            (e2, [f2Old, unrankedHot2]),
            (e3, [f3Old, unrankedHot3])
        ])

        let book1 = try #require(aggregated.first { $0.name == "让仙门再次伟大" })
        let book2 = try #require(aggregated.first { $0.name == "剑烛大荒" })
        let book3 = try #require(aggregated.first { $0.name == "老经典仙侠" })
        #expect(book1.officialRank(for: .qidian) == 1)
        #expect(book2.officialRank(for: .qidian) == 2)
        #expect(book3.officialRank(for: .qidian) == 3)
        #expect(book3.recommendCount > book1.recommendCount)

        // Filtering by 起点榜 in default .hot mode must honor live official rank (#1, #2, #3), NOT pirate recommendCount!
        let qidianFeed = RecommendationFeedEngine.evaluate(books: aggregated, platformFilter: .qidian, sortMode: .hot)
        #expect(qidianFeed.items.map(\.book.name) == ["让仙门再次伟大", "剑烛大荒", "老经典仙侠"])

        // .officialRank sort without platform filter ranks official #1/#2/#3 before unranked multi-source old books.
        let officialSortFeed = RecommendationFeedEngine.evaluate(books: aggregated, sortMode: .officialRank)
        #expect(officialSortFeed.items.map(\.book.name) == ["让仙门再次伟大", "剑烛大荒", "老经典仙侠", "无榜老书"])

        // Page 2 aggregation offset (120) must never clobber Page 1 #1 rank during mergeSnapshots.
        let page2Books = RecommendationAggregator.aggregate(
            collected: [(qdEntry, [SearchBook(bookURL: "https://m.qidian.com/book/9/", origin: OfficialRankingPlatform.qidian.virtualSourceURL, originName: "起点中文网", type: 0, name: "第二页新书", author: "丁"), qd1])],
            officialRankOffset: 120
        )
        #expect(page2Books.first { $0.name == "第二页新书" }?.officialRank(for: .qidian) == 121)
        let snap1 = RecommendationCategorySnapshot(categoryID: "xianxia", updatedAt: Date(timeIntervalSince1970: 100), books: aggregated, attemptedSourceCount: 4, succeededSourceCount: 4, currentPage: 1)
        let snap2 = RecommendationCategorySnapshot(categoryID: "xianxia", updatedAt: Date(timeIntervalSince1970: 200), books: page2Books, attemptedSourceCount: 1, succeededSourceCount: 1, currentPage: 2)
        let merged = RecommendationAggregator.mergeSnapshots(existing: snap1, incoming: snap2).merged
        #expect(merged.books.first { $0.name == "让仙门再次伟大" }?.officialRank(for: .qidian) == 1)
        #expect(merged.books.first { $0.name == "第二页新书" }?.officialRank(for: .qidian) == 121)

        // Codable round-trip preserves officialRanks cleanly.
        let encoded = try JSONEncoder().encode(book1)
        let decoded = try JSONDecoder().decode(RecommendedBook.self, from: encoded)
        #expect(decoded.officialRanks == [.qidian: 1])
        #expect(decoded.bestOfficialRank == 1)
    }

    @Test func weReadRecencyFilterKeepsSerializingAndRecentPublishedBooksOnly() {
        let json = """
        {
          "books": [
            {"bookInfo": {"bookId": "1", "title": "青山", "author": "会说话的肘子", "category": "男生小说-东方玄幻", "finished": 0, "publishTime": ""}},
            {"bookInfo": {"bookId": "2", "title": "新完结佳作", "author": "新作者", "category": "男生小说-东方玄幻", "finished": 1, "publishTime": "2025-09-01 00:00:00"}},
            {"bookInfo": {"bookId": "3", "title": "五年前老书", "author": "老作者", "category": "男生小说-东方玄幻", "finished": 1, "publishTime": "2018-04-12 00:00:00"}},
            {"bookInfo": {"bookId": "4", "title": "无日期旧完结", "author": "旧作者", "category": "男生小说-东方玄幻", "finished": 1, "publishTime": ""}}
          ]
        }
        """
        let all = WeReadRankingProvider.parseCategoryJSON(Data(json.utf8), kindTitle: "微信读书玄幻", preferRecentAndSerial: false)
        #expect(all.count == 4)

        let fresh = WeReadRankingProvider.parseCategoryJSON(Data(json.utf8), kindTitle: "微信读书玄幻", preferRecentAndSerial: true, minimumPublishYear: 2024)
        #expect(fresh.map(\.name) == ["青山", "新完结佳作"])
    }

    @Test func contentGuardStrictGBFilterTitleBracketsAndOrderedBatchMergeWorkDeterministically() {
        // 1. Strict GB filter accepts genuine GB/女攻/第四爱/女A男O and rejects 女攻略 false positives, BL, and GL
        #expect(RecommendationContentGuard.isStrictGBContent(name: "甜蜜狩猎场[GB]", kind: nil, intro: nil) == true)
        #expect(RecommendationContentGuard.isStrictGBContent(name: "她的私有（女A男O GB）", kind: nil, intro: nil) == true)
        #expect(RecommendationContentGuard.isStrictGBContent(name: "战神将军与笼中雀", kind: "女攻", intro: "第四爱甜文") == true)
        #expect(RecommendationContentGuard.isStrictGBContent(name: "黑莲花庶女攻略", kind: "古言", intro: "庶女步步为营") == false)
        #expect(RecommendationContentGuard.isStrictGBContent(name: "渎神：睡服神女攻略", kind: "仙侠", intro: nil) == false)
        #expect(RecommendationContentGuard.isStrictGBContent(name: "纯爱双男主[GB]", kind: "耽美", intro: nil) == false)
        #expect(RecommendationContentGuard.isStrictGBContent(name: "百合甜文[GB]", kind: "GL", intro: nil) == false)

        // 2. Adult/PO18 spam rejected in Danmei while Baihe rejected globally; Jinjiang brackets stripped for clean search
        #expect(RecommendationContentGuard.isAdultSpam(name: "碧琉璃（FUTA,ABO）", kind: "连载", intro: nil, sourceName: "龙腾小说2") == true)
        #expect(RecommendationContentGuard.containsBaihe(name: "白月光GL", kind: nil, intro: nil) == true)
        #expect(BookSourceSwitchService.cleanBookTitle("乱浮生[破镜重圆]") == "乱浮生")
        #expect(BookSourceSwitchService.cleanBookTitle("原来我是娇纵炮灰[快穿]") == "原来我是娇纵炮灰")

        // 3. Jinjiang App JSON skips completed classics inside 频道金榜 while keeping live serials & filtered class
        let jjJSON = """
        {
          "data": [
            {
              "channelName": "频道金榜",
              "data": [
                {"novelId": "10", "novelName": "老完结经典", "authorName": "甲", "novelStep": "2", "novelClass": "原创-纯爱-近代现代-爱情"},
                {"novelId": "11", "novelName": "实时热榜连载", "authorName": "乙", "novelStep": "1", "novelClass": "原创-纯爱-近代现代-爱情"}
              ]
            },
            {
              "channelName": "佳作推荐",
              "data": [
                {"novelId": "12", "novelName": "古言不匹配", "authorName": "丙", "novelStep": "1", "novelClass": "原创-言情-架空历史-爱情"},
                {"novelId": "13", "novelName": "现言新书", "authorName": "丁", "novelStep": "1", "novelClass": "原创-言情-近代现代-爱情"}
              ]
            }
          ]
        }
        """
        let jjFiltered = JinjiangRankingProvider.parseAppChannelJSON(
            Data(jjJSON.utf8),
            kindTitle: "晋江现代金榜",
            novelClassKeywords: ["近代现代"],
            skipCompletedSummary: true
        )
        #expect(jjFiltered.map(\.name) == ["实时热榜连载", "现言新书"])

        // 4. Ordered batch merging preserves earliest batch priority regardless of async completion order
        let bA = SearchBook(bookURL: "https://e.com/a", origin: "qidian://ranking", originName: "起点", type: 0, name: "第一名", author: "甲")
        let bB = SearchBook(bookURL: "https://e.com/b", origin: "qidian://ranking", originName: "起点", type: 0, name: "第二名", author: "乙")
        let bC = SearchBook(bookURL: "https://e.com/c", origin: "qidian://ranking", originName: "起点", type: 0, name: "第三名", author: "丙")
        let bD = SearchBook(bookURL: "https://e.com/d", origin: "qidian://ranking", originName: "起点", type: 0, name: "第四名", author: "丁")
        let merged = OfficialRankingHelpers.mergeOrderedBatches([
            (2, [bB, bC]),
            (0, [bA, bB]),
            (1, [bD, bA])
        ])
        #expect(merged.map(\.name) == ["第一名", "第二名", "第四名", "第三名"])
    }

    @Test func qidianAndQQReadingFullMonthly100JSONProvidersAndPriorityOrdering() async throws {
        // 1. Qidian CSRF warmup -> ReadIndex (high-priority pinned) + Hotsales + Monthly Ticket pages 1..5 (#1..#100)
        let qdTransport = Build48OfficialRankTransport()
        let qidian = QidianRankingProvider(transport: qdTransport, timeout: 5.0)
        let urbanBooks = await qidian.fetch(category: .urban, page: 1, now: Date(timeIntervalSince1970: 1_796_432_400))
        // Must pin ReadIndex high-priority book first, include #91..#100 from page 5, and deduplicate overlaps cleanly.
        #expect(urbanBooks.first?.name == "请勿高考时渡劫")
        #expect(urbanBooks.first?.kind?.contains("高热精选") == true)
        #expect(urbanBooks.contains { $0.name == "杏林警途" && $0.author == "奉义天涯" })
        #expect(urbanBooks.contains { $0.name == "重生鉴宝：我真没想当专家" })
        #expect(await qdTransport.qidianMonthlyPagesRequested().isSuperset(of: [1, 2, 3, 4, 5]))

        // 2. QQReading ubook.reader.qq.com JSON API -> exact per-category monthly ticket Top 100 (pages 1..5) + Baihe guard
        let qq = QQReadingRankingProvider(transport: qdTransport, timeout: 5.0)
        let qqUrban = await qq.fetch(category: .urban, page: 1)
        #expect(qqUrban.first?.name == "1984：从川菜馆开始")
        #expect(qqUrban.first?.author == "轻语江湖")
        #expect(qqUrban.first?.wordCount == "556万字")
        #expect(qqUrban.contains { $0.name == "修真聊天群（聊天群的日常生活）" })
        #expect(!qqUrban.contains { $0.name.contains("百合") })
        #expect(await qdTransport.qqUrbanPagesRequested().isSuperset(of: [1, 2, 3, 4, 5]))
    }

    @Test func verifierRescuesParentheticalSubtitlesAuthorTyposAndHighCustomOrderFastSources() async throws {
        // Verify fallbackShortQuery helper covers parentheticals and colon/comma subtitles cleanly.
        #expect(RecommendationSourceVerifier.fallbackShortQuery(for: "修真聊天群（聊天群的日常生活）") == "修真聊天群")
        #expect(RecommendationSourceVerifier.fallbackShortQuery(for: "1984：从川菜馆开始") == "从川菜馆开始")
        #expect(RecommendationSourceVerifier.fallbackShortQuery(for: "东南亚教父，从金山角收债开始") == "从金山角收债开始")

        let transport = Build48VerifierRescueTransport()
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4.0),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 4,
            maxConcurrentFallbackSearches: 4,
            maxFallbackSearchSources: 20,
            probeHardDeadline: 4.0,
            fallbackHardDeadline: 6.0,
            cacheTTL: 0
        )

        // Create 60 dummy low-priority sources (customOrder 1..60) + login-gated 木里书屋 (order 2)
        // + ultra-fast golden source 零点看书1 at high customOrder = 271 (would have been truncated by old limit=56!).
        var sources: [BookSource] = []
        for idx in 1...60 {
            var dummy = BookSource(bookSourceUrl: "https://dummy\(idx).example", bookSourceName: "普通源\(idx)")
            dummy.enabled = true
            dummy.customOrder = idx
            dummy.searchUrl = "/s?q={{key}}"
            dummy.ruleSearch = .init(bookList: "$.results", name: "$.name", author: "$.author", bookUrl: "$.url")
            dummy.ruleBookInfo = .init(name: "$.name", author: "$.author")
            dummy.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")
            sources.append(dummy)
        }
        var muli = BookSource(bookSourceUrl: "https://mulides-pyfq.ms.show/", bookSourceName: "木里书屋")
        muli.enabled = true
        muli.customOrder = 2
        muli.searchUrl = "/s?q={{key}}"
        muli.ruleSearch = .init(bookList: "$.results", name: "$.name", author: "$.author", bookUrl: "$.url")
        muli.ruleBookInfo = .init(name: "$.name", author: "$.author")
        muli.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")
        sources.append(muli)

        var lingdian = BookSource(bookSourceUrl: "http://23.225.143.232", bookSourceName: "零点看书1")
        lingdian.enabled = true
        lingdian.customOrder = 271
        lingdian.searchUrl = "/ar.php?keyWord={{key}}"
        lingdian.ruleSearch = .init(bookList: "$.results", name: "$.name", author: "$.author", bookUrl: "$.url")
        lingdian.ruleBookInfo = .init(name: "$.name", author: "$.author")
        lingdian.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")
        sources.append(lingdian)

        let qqOrigin = RecommendationOrigin(sourceURL: OfficialRankingPlatform.qqReading.virtualSourceURL, sourceName: "QQ阅读", bookURL: "https://book.qq.com/book-detail/1", kindTitle: "QQ阅读都市月票")
        let qdOrigin = RecommendationOrigin(sourceURL: OfficialRankingPlatform.qidian.virtualSourceURL, sourceName: "起点中文网", bookURL: "https://m.qidian.com/book/100/", kindTitle: "起点都市")

        let b1 = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "修真聊天群（聊天群的日常生活）", author: "圣骑士的传说"),
            name: "修真聊天群（聊天群的日常生活）",
            author: "圣骑士的传说",
            rankedPlatforms: [.qqReading],
            officialRanks: [.qqReading: 3],
            primaryOrigin: qqOrigin,
            candidateOrigins: [qqOrigin]
        )
        let b2 = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "重生鉴宝：我真没想当专家", author: "眀智"),
            name: "重生鉴宝：我真没想当专家",
            author: "眀智",
            rankedPlatforms: [.qidian],
            officialRanks: [.qidian: 100],
            primaryOrigin: qdOrigin,
            candidateOrigins: [qdOrigin]
        )

        var verified: [VerifiedRecommendationBook] = []
        for await event in verifier.verifyBooksStream(
            categoryID: RecommendationCategory.urban.id,
            candidates: [b1, b2],
            sources: sources
        ) {
            if case .verified(let item) = event {
                verified.append(item)
            }
        }

        // Both books must be rescued by 零点看书1 (customOrder 271), and login-gated 木里书屋 must never be queried.
        #expect(Set(verified.map(\.recommendedBook.name)) == ["修真聊天群（聊天群的日常生活）", "重生鉴宝：我真没想当专家"])
        #expect(verified.allSatisfy { $0.source.bookSourceUrl == "http://23.225.143.232" })
        #expect(await transport.hitLoginGatedMuli() == false)
    }
}

private actor PaginatedUpgradeTransport: HTTPTransport {
    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!.absoluteString
        if url.contains("singlefast.example") {
            let ok = #"{"name":"修仙快书","author":"甲","chapters":[{"title":"第1章","url":"/c/1"},{"title":"第2章","url":"/c/2"}]}"#
            return .init(data: Data(ok.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        throw URLError(.timedOut)
    }
}

private actor ConcurrentBatchTOCTransport: HTTPTransport {
    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!.absoluteString
        if url.hasSuffix("/b/1") {
            let nextList = (2...10).map { #""https://batchtoc.example/p/\#($0)""# }.joined(separator: ",")
            let json = #"{"chapters":[{"title":"第1章","url":"/c/1"},{"title":"第2章","url":"/c/2"}],"nextUrls":[\#(nextList)]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if let pStr = url.components(separatedBy: "/p/").last, let p = Int(pStr) {
            // Deliberately add inverse jitter so later pages return sooner, proving deterministic reassembly.
            let jitterMs = max(1, (11 - p) * 5)
            try await Task.sleep(for: .milliseconds(jitterMs))
            let c1 = (p - 1) * 2 + 1
            let c2 = c1 + 1
            let json = #"{"chapters":[{"title":"第\#(c1)章","url":"/c/\#(c1)"},{"title":"第\#(c2)章","url":"/c/\#(c2)"}],"nextUrls":[]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        throw URLError(.fileDoesNotExist)
    }
}

private actor MultiPlatformVerifierTransport: HTTPTransport {
    private var queries: [String] = []

    func searchedQueries() -> [String] { queries }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!.absoluteString
        if url.contains("dead-only.example") {
            return .init(data: Data(#"{"name":"单源死书","author":"路人","chapters":[]}"#.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("fallback-good.example/search") {
            let decoded = url.removingPercentEncoding ?? url
            if let q = decoded.components(separatedBy: "q=").last {
                queries.append(q)
            }
            if decoded.contains("夜无疆") {
                let found = #"{"results":[{"name":"夜无疆","author":"辰东","url":"https://fallback-good.example/b/ywj"}]}"#
                return .init(data: Data(found.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
            }
            return .init(data: Data(#"{"results":[]}"#.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("fallback-good.example/b/ywj") {
            let ok = """
            {
              "name": "夜无疆",
              "author": "辰东",
              "intro": "那一天太阳落下再也没有升起。",
              "chapters": [
                {"title": "第一章 黎明前", "url": "https://fallback-good.example/c/1"},
                {"title": "第二章 启程", "url": "https://fallback-good.example/c/2"}
              ]
            }
            """
            return .init(data: Data(ok.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        throw URLError(.fileDoesNotExist)
    }
}

private actor TimeoutRecoveryTransport: HTTPTransport {
    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!.absoluteString
        if url.hasSuffix("/b/4") {
            let ok = #"{"name":"慢书4","author":"甲","chapters":[{"title":"第一章 恢复","url":"/c/1"}]}"#
            return .init(data: Data(ok.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        throw URLError(.timedOut)
    }
}

private actor PaginationSafetyTransport: HTTPTransport {
    private var hitUndefined = false

    func requestedUndefinedURL() -> Bool { hitUndefined }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!.absoluteString
        if url.contains("undefined") {
            hitUndefined = true
            return .init(data: Data(), statusCode: 404, headers: [:], finalURL: request.url!)
        }
        if url.contains("undef.example/b/1") {
            let json = #"{"name":"人间万物主","author":"祈安年","nextUrl":"undefined","chapters":[{"title":"第1章","url":"/c/1"},{"title":"第2章","url":"/c/2"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("brokenpage2.example/b/1") {
            let json = #"{"name":"坏分页","author":"甲","nextUrl":"https://brokenpage2.example/b/page2-404","chapters":[{"title":"第1章","url":"/c/1"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("brokenpage2.example/b/page2-404") {
            return .init(data: Data("Not Found".utf8), statusCode: 404, headers: [:], finalURL: request.url!)
        }
        if url.contains("singlegood.example/b/many") {
            let list = (1...20).map { #"{"title":"第\#($0)章","url":"/c/\#($0)"}"# }.joined(separator: ",")
            let json = #"{"name":"长篇书","author":"丙","chapters":[\#(list)]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("singlegood.example/b/1") {
            let json = #"{"name":"双源书","author":"乙","chapters":[{"title":"第1章","url":"/c/1"},{"title":"第2章","url":"/c/2"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        throw URLError(.fileDoesNotExist)
    }
}

private actor SamePageVerifyTransport: HTTPTransport {
    private var calls = 0

    func callCount() -> Int { calls }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        calls += 1
        let json = """
        {
          "name": "一念永恒",
          "author": "耳根",
          "intro": "一念成沧海，一念化桑田，精彩修真大作。",
          "words": "368万字",
          "tocUrl": "https://samepage.example/book/1",
          "chapters": [
            {"title": "第一章 他叫白小纯", "url": "https://samepage.example/c/1"},
            {"title": "第二章 火灶房", "url": "https://samepage.example/c/2"}
          ]
        }
        """
        return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
    }
}

private actor VerifierTestTransport: HTTPTransport {
    private var deadCalls = 0

    func deadHostCalls() -> Int { deadCalls }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!.absoluteString
        if url.contains("dead.example") {
            deadCalls += 1
            let empty = #"{"name":"死书","author":"甲","chapters":[]}"#
            return .init(data: Data(empty.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("good.example") {
            let ok = """
            {
              "name": "好书",
              "author": "丁",
              "intro": "这是一本经过真实目录验证的优质小说简介。",
              "words": "1250000",
              "chapters": [
                {"title": "第一章 开端", "url": "https://good.example/c/1"},
                {"title": "第二章 进阶", "url": "https://good.example/c/2"}
              ]
            }
            """
            return .init(data: Data(ok.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("search.example/search") {
            if url.removingPercentEncoding?.contains("天官赐福") == true {
                let found = #"{"results":[{"name":"天官赐福","author":"墨香铜臭","url":"https://search.example/b/tgcf"}]}"#
                return .init(data: Data(found.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
            }
            return .init(data: Data(#"{"results":[]}"#.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if url.contains("search.example/b/tgcf") {
            let tgcf = """
            {
              "name": "天官赐福",
              "author": "墨香铜臭",
              "intro": "为你，所向披靡！全本免费可阅读。",
              "chapters": [
                {"title": "第一章 太子殿下", "url": "https://search.example/c/1"},
                {"title": "第二章 与君山", "url": "https://search.example/c/2"}
              ]
            }
            """
            return .init(data: Data(tgcf.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        throw URLError(.fileDoesNotExist)
    }
}

private actor Build48OfficialRankTransport: HTTPTransport {
    private var qdMonthlyPages: Set<Int> = []
    private var qqUrbanPages: Set<Int> = []

    func qidianMonthlyPagesRequested() -> Set<Int> { qdMonthlyPages }
    func qqUrbanPagesRequested() -> Set<Int> { qqUrbanPages }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!
        let str = url.absoluteString

        if str.contains("m.qidian.com/rank/yuepiao/catid4/") {
            return .init(
                data: Data("<html><body></body></html>".utf8),
                statusCode: 200,
                headers: ["Set-Cookie": "_csrfToken=test-csrf-token-48; Path=/; Domain=.qidian.com"],
                finalURL: url
            )
        }
        if str.contains("m.qidian.com/webcommon/rank/readIndexlist") {
            let json = #"{"code":0,"data":{"total":210,"records":[{"bid":"1049898328","bName":"请勿高考时渡劫","bAuth":"最白的乌鸦","cat":"都市","cnt":"69.8万字","rankNum":1,"desc":"高热都市修仙"}]}}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        if str.contains("m.qidian.com/webcommon/rank/hotsaleslist") {
            let json = #"{"code":0,"data":{"total":100,"records":[{"bid":"1049898328","bName":"请勿高考时渡劫","bAuth":"最白的乌鸦","cat":"都市","cnt":"69.8万字","rankNum":1}]}}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        if str.contains("m.qidian.com/webcommon/rank/yuepiaolist") {
            let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
            let pageNum = Int(comps?.queryItems?.first(where: { $0.name == "pageNum" })?.value ?? "1") ?? 1
            let catId = comps?.queryItems?.first(where: { $0.name == "catId" })?.value ?? "4"
            if catId == "4" { qdMonthlyPages.insert(pageNum) }
            if catId == "4", pageNum == 5 {
                let json = #"{"code":0,"data":{"total":100,"records":[{"bid":"1041000091","bName":"杏林警途","bAuth":"奉义天涯","cat":"都市","cnt":"101万字","rankNum":91},{"bid":"1041000100","bName":"重生鉴宝：我真没想当专家","bAuth":"眀智","cat":"都市","cnt":"314万字","rankNum":100}]}}"#
                return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
            }
            let json = #"{"code":0,"data":{"total":100,"records":[{"bid":"104\#(catId)\#(pageNum)","bName":"都市月票\#(catId)_\#(pageNum)","bAuth":"作者\#(pageNum)","cat":"都市","cnt":"80万字","rankNum":\#((pageNum - 1) * 20 + 1)}]}}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        if str.contains("ubook.reader.qq.com/api/book/rank") {
            let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
            let col = comps?.queryItems?.first(where: { $0.name == "columnId" })?.value ?? ""
            let pageIdx = Int(comps?.queryItems?.first(where: { $0.name == "pageIndex" })?.value ?? "1") ?? 1
            if col == "542803" { qqUrbanPages.insert(pageIdx) }
            if col == "542803", pageIdx == 1 {
                let json = """
                {"code":0,"data":{"pages":10,"pageIndex":1,"column":{"books":[
                  {"id":54818819,"title":"1984：从川菜馆开始","author":"轻语江湖","finished":false,"totalWords":5560000,"categories":[{"id":20000,"name":"小说"},{"id":20019,"name":"都市"}],"intro":"年代美食文"},
                  {"id":10000003,"title":"修真聊天群（聊天群的日常生活）","author":"圣骑士的传说","finished":true,"totalWords":8480000,"categories":[{"id":20019,"name":"都市"}],"intro":"聊天群"},
                  {"id":99999999,"title":"测试双女主百合日常","author":"路人","finished":false,"totalWords":100000,"categories":[{"id":20019,"name":"都市"}],"intro":"百合GL"}
                ]}}}
                """
                return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
            }
            let json = #"{"code":0,"data":{"pages":10,"pageIndex":\#(pageIdx),"column":{"books":[{"id":5400\#(col)\#(pageIdx),"title":"QQ月票\#(col)_\#(pageIdx)","author":"QQ作者","finished":false,"totalWords":1200000,"categories":[{"id":20019,"name":"都市"}]}]}}}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        throw URLError(.fileDoesNotExist)
    }
}

private actor Build48VerifierRescueTransport: HTTPTransport {
    private var calledMuli = false

    func hitLoginGatedMuli() -> Bool { calledMuli }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let url = request.url!
        let str = url.absoluteString
        let decoded = str.removingPercentEncoding ?? str

        if str.contains("mulides-pyfq.ms.show") {
            calledMuli = true
            return .init(data: Data(#"{"results":[]}"#.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        if str.contains("23.225.143.232/ar.php") {
            // Only match 修真聊天群 when parenthetical subtitle was stripped (Wave 3 short query)!
            if decoded.contains("keyWord=修真聊天群") && !decoded.contains("聊天群的日常生活") {
                let json = #"{"results":[{"name":"修真聊天群","author":"圣骑士的传说","url":"http://23.225.143.232/b/xzltq"}]}"#
                return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
            }
            // Match 重生鉴宝：我真没想当专家 with pirate-site 1-char author typo "明智" instead of "眀智"!
            if decoded.contains("重生鉴宝：我真没想当专家") {
                let json = #"{"results":[{"name":"重生鉴宝：我真没想当专家","author":"明智","url":"http://23.225.143.232/b/csjb"}]}"#
                return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
            }
            return .init(data: Data(#"{"results":[]}"#.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        if str.contains("23.225.143.232/b/xzltq") {
            let json = #"{"name":"修真聊天群","author":"圣骑士的传说","chapters":[{"title":"第1章","url":"/c/1"},{"title":"第2章","url":"/c/2"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        if str.contains("23.225.143.232/b/csjb") {
            let json = #"{"name":"重生鉴宝：我真没想当专家","author":"明智","chapters":[{"title":"第1章","url":"/c/1"},{"title":"第2章","url":"/c/2"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: url)
        }
        return .init(data: Data(#"{"results":[]}"#.utf8), statusCode: 200, headers: [:], finalURL: url)
    }
}

private extension RecommendationTaxonomy {
    static var allCategoriesCountForTest: Int {
        RecommendationCategory.allCategories.count
    }
}
