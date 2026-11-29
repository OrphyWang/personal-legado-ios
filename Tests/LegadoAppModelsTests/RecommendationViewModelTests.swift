import Foundation
import Testing
@testable import LegadoAppModels
@testable import LegadoCore

@MainActor
struct RecommendationViewModelTests {
    @Test func manualOnlyUpdateLoadsCacheWithoutNetworkAndPreservesPreviousSnapshotOnFailure() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        let transport = CountingRecommendationTransport()
        let service = BookExploreService(transport: transport, networkPolicy: .init())
        let aggregator = RecommendationAggregator(exploreService: service, maxConcurrent: 4, perSourceTimeout: 3, hardDeadline: 5)
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 2,
            maxFallbackSearchSources: 0
        )

        var sourceA = BookSource(bookSourceUrl: "https://rec-a.example", bookSourceName: "源A")
        sourceA.enabled = true
        sourceA.enabledExplore = true
        sourceA.exploreUrl = "纯爱::/pure"
        sourceA.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        sourceA.ruleBookInfo = .init(name: "$.name", author: "$.author")
        sourceA.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")
        sourceA.customOrder = 1

        let vm = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        vm.loadCachedIndexIfNeeded()
        vm.loadCachedSnapshot(for: .danmei)
        #expect(await transport.callCount() == 0)
        #expect(vm.snapshot(for: .danmei) == nil)

        // Manual refresh triggers explore + TOC verification, keeps verified 长相思 and discards empty-TOC 无源空壳书
        vm.updateCategory(.danmei, sources: [sourceA])
        try await waitUntil { !vm.isUpdating }
        #expect(await transport.callCount() >= 2)
        #expect(vm.snapshot(for: .danmei)?.books.map(\.name) == ["长相思"])
        #expect(vm.verifyDiscarded == 1)
        // Verified book is immediately cached for 0-second instant open
        let verifiedBook = try #require(vm.snapshot(for: .danmei)?.books.first)
        if case .preloaded(_, _, let chapters) = vm.openingPlan(for: verifiedBook, in: [sourceA]) {
            #expect(chapters.count == 1)
        } else {
            Issue.record("Expected verified recommendation book to open via instant .preloaded plan")
        }

        // New VM instance reads saved snapshot without triggering network
        let callsAfterFirstUpdate = await transport.callCount()
        let reloadedVM = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        reloadedVM.loadCachedSnapshot(for: .danmei)
        #expect(await transport.callCount() == callsAfterFirstUpdate)
        #expect(reloadedVM.snapshot(for: .danmei)?.books.map(\.name) == ["长相思"])

        // When next manual refresh fails/returns empty, existing cached snapshot stays intact
        await transport.setFailAll(true)
        reloadedVM.updateCategory(.danmei, sources: [sourceA])
        try await waitUntil { !reloadedVM.isUpdating }
        #expect(reloadedVM.snapshot(for: .danmei)?.books.map(\.name) == ["长相思"])
        #expect(reloadedVM.errorMessage != nil)
    }

    @Test func digNextPageFetchesPageTwoMergesNewBooksAndPersistsDismissUndo() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMPaginationTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        let transport = PaginatedRecommendationTransport()
        let service = BookExploreService(transport: transport, networkPolicy: .init())
        let aggregator = RecommendationAggregator(exploreService: service, maxConcurrent: 4, perSourceTimeout: 3, hardDeadline: 5)
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 2,
            maxFallbackSearchSources: 0
        )

        var source = BookSource(bookSourceUrl: "https://page-test.example", bookSourceName: "分页源")
        source.enabled = true
        source.enabledExplore = true
        source.exploreUrl = "仙侠::/xianxia?p={{page}}"
        source.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        source.ruleBookInfo = .init(name: "$.name", author: "$.author")
        source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")
        source.customOrder = 1

        let vm = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        #expect(vm.paginatedSourceCount(for: .xianxia, in: [source]) == 1)

        // Page 1 fetch
        vm.updateCategory(.xianxia, sources: [source])
        try await waitUntil { !vm.isUpdating }
        #expect(vm.snapshot(for: .xianxia)?.currentPage == 1)
        #expect(vm.snapshot(for: .xianxia)?.books.map(\.name) == ["第一页古书"])

        // Dig Page 2 merges new verified book and marks it as latestBatchBookIDs
        vm.digNextPage(for: .xianxia, sources: [source])
        try await waitUntil { !vm.isUpdating }
        let snap2 = try #require(vm.snapshot(for: .xianxia))
        #expect(snap2.currentPage == 2)
        #expect(snap2.books.count == 2)
        let page2Book = try #require(snap2.books.first { $0.name == "第二页新书" })
        #expect(snap2.latestBatchBookIDs == [page2Book.id])

        // Dismiss + undo + re-dismiss persists cleanly across reloads
        vm.dismissBook(page2Book)
        #expect(vm.userState.dismissedBooks.count == 1)
        vm.undoLastDismiss()
        #expect(vm.userState.dismissedBooks.isEmpty)

        vm.dismissBook(page2Book)
        vm.markBooksAsSeen([page2Book])
        vm.setHideShelfBooks(false)

        let reloaded = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        reloaded.loadCachedSnapshot(for: .xianxia)
        #expect(reloaded.snapshot(for: .xianxia)?.currentPage == 2)
        #expect(reloaded.userState.dismissedBooks.count == 1)
        #expect(reloaded.userState.seenBookIDs.contains(page2Book.id))
        #expect(reloaded.userState.hideShelfBooks == false)

        // Marking a book unavailable immediately removes it from the snapshot and persisted disk cache
        reloaded.markBookUnavailable(bookID: page2Book.id, inCategoryID: RecommendationCategory.xianxia.id)
        #expect(reloaded.snapshot(for: .xianxia)?.books.map(\.name) == ["第一页古书"])
        #expect(store.loadSnapshot(categoryID: RecommendationCategory.xianxia.id)?.books.map(\.name) == ["第一页古书"])
    }

    @Test func cancellingStreamingVerificationPreservesAlreadyVerifiedBooks() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMCancelTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        let transport = SlowStreamingTransport()
        let service = BookExploreService(transport: transport, networkPolicy: .init())
        let aggregator = RecommendationAggregator(exploreService: service, maxConcurrent: 2, perSourceTimeout: 3, hardDeadline: 5)
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 1,
            maxPerHost: 1,
            maxFallbackSearchSources: 0
        )

        var source = BookSource(bookSourceUrl: "https://stream.example", bookSourceName: "流式源")
        source.enabled = true
        source.enabledExplore = true
        source.exploreUrl = "玄幻::/xuanhuan"
        source.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        source.ruleBookInfo = .init(name: "$.name", author: "$.author")
        source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let vm = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        vm.updateCategory(.xuanhuan, sources: [source])
        // Wait until at least 1 verified book has streamed into the snapshot while verification is still running
        try await waitUntil { (vm.snapshot(for: .xuanhuan)?.books.count ?? 0) >= 1 }
        vm.cancelUpdate()
        try await waitUntil { !vm.isUpdating }

        let saved = try #require(store.loadSnapshot(categoryID: RecommendationCategory.xuanhuan.id))
        #expect(saved.books.count >= 1)
        #expect(saved.books.count < 4)
        #expect(vm.noticeMessage?.contains("已停止更新") == true)
        #expect(store.loadCheckpoint() == nil)
    }

    @Test func backgroundPauseSavesCheckpointAndForegroundResumeCompletesRemainingWithoutRefetching() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMCheckpointTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        let transport = SlowStreamingTransport()
        let service = BookExploreService(transport: transport, networkPolicy: .init())
        let aggregator = RecommendationAggregator(exploreService: service, maxConcurrent: 2, perSourceTimeout: 3, hardDeadline: 5)
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 1,
            maxPerHost: 1,
            maxFallbackSearchSources: 0
        )

        var source = BookSource(bookSourceUrl: "https://stream.example", bookSourceName: "流式源")
        source.enabled = true
        source.enabledExplore = true
        source.exploreUrl = "玄幻::/xuanhuan"
        source.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        source.ruleBookInfo = .init(name: "$.name", author: "$.author")
        source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let vm = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        vm.updateCategory(.xuanhuan, sources: [source])
        try await waitUntil { (vm.snapshot(for: .xuanhuan)?.books.count ?? 0) >= 1 }

        // Simulate iOS background task expiration before all 4 books finish
        vm.pauseForBackgroundExpiration()
        try await waitUntil { !vm.isUpdating }
        let checkpoint = try #require(store.loadCheckpoint())
        #expect(checkpoint.categoryID == RecommendationCategory.xuanhuan.id)
        #expect(checkpoint.remainingCandidates.count >= 1)
        #expect(await transport.exploreCallCount() == 1)

        // Speed up remaining books and simulate returning to foreground on a fresh VM instance
        await transport.setSlowDelayMilliseconds(10)
        let resumedVM = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        resumedVM.resumeIfPausedForBackground(sources: [source])
        try await waitUntil { !resumedVM.isUpdating }

        let finalSnap = try #require(store.loadSnapshot(categoryID: RecommendationCategory.xuanhuan.id))
        #expect(finalSnap.books.count == 4)
        #expect(store.loadCheckpoint() == nil)
        // Stage 1 explore endpoint was NEVER refetched on resume
        #expect(await transport.exploreCallCount() == 1)
    }

    @Test func resolvedOriginAndSourceHealthEnableInstantReopenAndDemoteBrokenSources() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMHealthTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        let vm = RecommendationViewModel(store: store)

        var badSource = BookSource(bookSourceUrl: "https://bad.example", bookSourceName: "坏源")
        badSource.enabled = true
        badSource.customOrder = 1
        var goodSource = BookSource(bookSourceUrl: "https://good.example", bookSourceName: "好源")
        goodSource.enabled = true
        goodSource.customOrder = 10

        let badOrigin = RecommendationOrigin(sourceURL: badSource.bookSourceUrl, sourceName: badSource.bookSourceName, bookURL: "https://bad.example/1", kindTitle: "纯爱")
        let goodOrigin = RecommendationOrigin(sourceURL: goodSource.bookSourceUrl, sourceName: goodSource.bookSourceName, bookURL: "https://good.example/1", kindTitle: "纯爱")

        let book1 = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "书一", author: "作者甲"),
            name: "书一",
            author: "作者甲",
            primaryOrigin: badOrigin,
            candidateOrigins: [badOrigin, goodOrigin]
        )
        let book2 = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "书二", author: "作者乙"),
            name: "书二",
            author: "作者乙",
            primaryOrigin: badOrigin,
            candidateOrigins: [badOrigin, goodOrigin]
        )

        // Record failure on badSource and success on goodSource for book1
        vm.recordSourceFailure(sourceURL: badSource.bookSourceUrl)
        let resolvedBook = Book(bookUrl: "https://good.example/1", name: "书一", author: "作者甲", origin: goodSource.bookSourceUrl)
        let chapters = [BookChapter(url: "https://good.example/c1", title: "第一章", bookUrl: resolvedBook.bookUrl, index: 0)]
        vm.recordResolvedBook(bookID: book1.id, book: resolvedBook, source: goodSource, chapters: chapters)

        // Re-opening book1 in the same session returns instant .preloaded with cached chapters
        switch vm.openingPlan(for: book1, in: [badSource, goodSource]) {
        case .preloaded(let b, let s, let ch):
            #expect(b.bookUrl == resolvedBook.bookUrl)
            #expect(s.bookSourceUrl == goodSource.bookSourceUrl)
            #expect(ch.count == 1)
        default:
            Issue.record("Expected preloaded instant reopen for book1")
        }

        // Opening a DIFFERENT book (book2) demotes badSource and picks goodSource first
        switch vm.openingPlan(for: book2, in: [badSource, goodSource]) {
        case .direct(_, let s, _):
            #expect(s.bookSourceUrl == goodSource.bookSourceUrl)
        default:
            Issue.record("Expected healthy goodSource first for book2")
        }

        // After cold reload (empty memory cache), hasCachedResolution is honestly false (no fake 秒开),
        // while openingPlan still routes directly to the persisted verified goodSource.
        let coldVM = RecommendationViewModel(store: store)
        coldVM.loadCachedIndexIfNeeded()
        #expect(vm.hasCachedResolution(for: book1) == true)
        #expect(coldVM.hasCachedResolution(for: book1) == false)
        switch coldVM.openingPlan(for: book1, in: [badSource, goodSource]) {
        case .direct(let search, let s, _):
            #expect(s.bookSourceUrl == goodSource.bookSourceUrl)
            #expect(search.bookURL == "https://good.example/1")
        default:
            Issue.record("Expected persisted goodSource on cold reload")
        }

        // Jinjiang-only book opens via autoMatchFreeSource directly
        let jjOrigin = RecommendationOrigin(sourceURL: JinjiangRankingProvider.virtualSourceURL, sourceName: JinjiangRankingProvider.virtualSourceName, bookURL: "https://www.jjwxc.net/onebook.php?novelid=1", kindTitle: "晋江纯爱")
        let jjOnly = RecommendedBook(
            id: RecommendationAggregator.canonicalBookKey(name: "晋江独有", author: "大神"),
            name: "晋江独有",
            author: "大神",
            isJinjiangRanked: true,
            primaryOrigin: jjOrigin,
            candidateOrigins: [jjOrigin]
        )
        switch coldVM.openingPlan(for: jjOnly, in: [badSource, goodSource]) {
        case .autoMatchFreeSource(let search, _):
            #expect(search.name == "晋江独有")
        default:
            Issue.record("Expected autoMatchFreeSource for Jinjiang-only book")
        }
    }

    @Test func prewarmAsyncPopulatesSourceCountsAndIndexOffMainThread() async {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMPrewarm-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        var s1 = BookSource(bookSourceUrl: "https://prewarm1.example", bookSourceName: "预热源1")
        s1.enabled = true; s1.enabledExplore = true
        s1.exploreUrl = "玄幻::/xh_{{page}}&&武侠仙侠::/xx"

        let vm = RecommendationViewModel(store: store)
        #expect(vm.hasSourceCountsReady == false)
        await vm.prewarmAsync(sources: [s1])
        #expect(vm.hasSourceCountsReady == true)
        #expect(vm.sourceCount(for: .xuanhuan, in: [s1]) == 1)
        #expect(vm.paginatedSourceCount(for: .xuanhuan, in: [s1]) == 1)
        #expect(vm.sourceCount(for: .xianxia, in: [s1]) == 1)
        #expect(vm.paginatedSourceCount(for: .xianxia, in: [s1]) == 0)
    }

    @Test func pausingDuringFetchingSourcesSavesRefetchCheckpointAndResumesCleanly() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("RecVMFetchPause-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = RecommendationSnapshotStore(directoryURL: dir)
        let transport = SlowFetchStageTransport()
        let service = BookExploreService(transport: transport, networkPolicy: .init())
        let aggregator = RecommendationAggregator(exploreService: service, maxConcurrent: 2, perSourceTimeout: 3, hardDeadline: 5)
        let verifier = RecommendationSourceVerifier(
            bookService: NetworkBookService(transport: transport, networkPolicy: .init(), timeoutCap: 4),
            searchService: BookSearchService(transport: transport, networkPolicy: .init()),
            maxConcurrent: 2,
            maxFallbackSearchSources: 0
        )

        var source = BookSource(bookSourceUrl: "https://slowfetch.example", bookSourceName: "慢拉取源")
        source.enabled = true; source.enabledExplore = true
        source.exploreUrl = "仙侠::/slow-xx"
        source.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        source.ruleBookInfo = .init(name: "$.name", author: "$.author")
        source.ruleToc = .init(chapterList: "$.chapters", chapterName: "$.title", chapterUrl: "$.url")

        let vm = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        vm.updateCategory(.xianxia, sources: [source])
        try await waitUntil { vm.updatePhase == .fetchingSources && vm.isUpdating }
        try await Task.sleep(for: .milliseconds(80))

        // Expire background lease DURING Stage 1 fetchingSources (before activeCheckpointContext exists!)
        vm.pauseForBackgroundExpiration()
        try await waitUntil { !vm.isUpdating }

        let checkpoint = try #require(store.loadCheckpoint())
        #expect(checkpoint.categoryID == RecommendationCategory.xianxia.id)
        #expect(checkpoint.needsRefetchCurrentCategory == true)

        // Now speed up fetch and verify resume seamlessly refetches and verifies!
        await transport.setFetchDelayMs(10)
        let resumedVM = RecommendationViewModel(store: store, aggregator: aggregator, verifier: verifier)
        resumedVM.resumeIfPausedForBackground(sources: [source])
        try await waitUntil { !resumedVM.isUpdating }

        let finalSnap = try #require(store.loadSnapshot(categoryID: RecommendationCategory.xianxia.id))
        #expect(finalSnap.books.count == 1)
        #expect(finalSnap.books[0].name == "续拉仙侠")
        #expect(store.loadCheckpoint() == nil)
    }

    private func waitUntil(_ condition: @MainActor () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(5)
        while !condition() {
            try #require(ContinuousClock.now < deadline)
            try await Task.sleep(for: .milliseconds(20))
        }
    }
}

private actor PaginatedRecommendationTransport: HTTPTransport {
    func data(for request: URLRequest) async throws -> HTTPResponse {
        let urlStr = request.url?.absoluteString ?? ""
        let json: String
        if urlStr.contains("/b/1") {
            json = #"{"name":"第一页古书","author":"甲","chapters":[{"title":"第一章","url":"/c/1"}]}"#
        } else if urlStr.contains("/b/2") {
            json = #"{"name":"第二页新书","author":"乙","chapters":[{"title":"第一章","url":"/c/2"}]}"#
        } else if urlStr.contains("p=2") {
            json = #"{"books":[{"name":"第一页古书","author":"甲","url":"/b/1"},{"name":"第二页新书","author":"乙","url":"/b/2"}]}"#
        } else {
            json = #"{"books":[{"name":"第一页古书","author":"甲","url":"/b/1"}]}"#
        }
        return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
    }
}

private actor CountingRecommendationTransport: HTTPTransport {
    private var calls = 0
    private var failAll = false

    func callCount() -> Int { calls }
    func setFailAll(_ value: Bool) { failAll = value }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        calls += 1
        if failAll {
            throw URLError(.notConnectedToInternet)
        }
        let urlStr = request.url?.absoluteString ?? ""
        let json: String
        if urlStr.contains("/book/1") {
            json = #"{"name":"长相思","author":"桐华","chapters":[{"title":"第一章 人生若只如初见","url":"/c/1"}]}"#
        } else if urlStr.contains("/book/empty") {
            json = #"{"name":"无源空壳书","author":"路人","chapters":[]}"#
        } else {
            json = #"{"books":[{"name":"长相思","author":"桐华","url":"/book/1"},{"name":"无源空壳书","author":"路人","url":"/book/empty"}]}"#
        }
        return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
    }
}

private actor SlowStreamingTransport: HTTPTransport {
    private var exploreCalls = 0
    private var slowDelayMs = 800

    func exploreCallCount() -> Int { exploreCalls }
    func setSlowDelayMilliseconds(_ ms: Int) { slowDelayMs = ms }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let urlStr = request.url?.absoluteString ?? ""
        if urlStr.contains("/xuanhuan") {
            exploreCalls += 1
            let json = #"{"books":[{"name":"流书一","author":"甲","url":"/s/1"},{"name":"流书二","author":"乙","url":"/s/2"},{"name":"流书三","author":"丙","url":"/s/3"},{"name":"流书四","author":"丁","url":"/s/4"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        if urlStr.contains("/s/1") {
            let json = #"{"name":"流书一","author":"甲","chapters":[{"title":"第一章","url":"/c/1"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        try await Task.sleep(for: .milliseconds(slowDelayMs))
        let json = #"{"name":"流书慢","author":"乙","chapters":[{"title":"第一章","url":"/c/2"}]}"#
        return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
    }
}

private actor SlowFetchStageTransport: HTTPTransport {
    private var fetchDelayMs = 1500

    func setFetchDelayMs(_ ms: Int) { fetchDelayMs = ms }

    func data(for request: URLRequest) async throws -> HTTPResponse {
        let urlStr = request.url?.absoluteString ?? ""
        if urlStr.contains("/slow-xx") {
            try await Task.sleep(for: .milliseconds(fetchDelayMs))
            let json = #"{"books":[{"name":"续拉仙侠","author":"丙","url":"/xx/1"}]}"#
            return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
        }
        let json = #"{"name":"续拉仙侠","author":"丙","chapters":[{"title":"第1章","url":"/c/1"}]}"#
        return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
    }
}
