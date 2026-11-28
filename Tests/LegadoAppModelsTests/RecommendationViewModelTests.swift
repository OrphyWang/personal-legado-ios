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

        var sourceA = BookSource(bookSourceUrl: "https://rec-a.example", bookSourceName: "源A")
        sourceA.enabled = true
        sourceA.enabledExplore = true
        sourceA.exploreUrl = "纯爱::/pure"
        sourceA.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        sourceA.customOrder = 1

        let vm = RecommendationViewModel(store: store, aggregator: aggregator)
        vm.loadCachedIndexIfNeeded()
        vm.loadCachedSnapshot(for: .danmei)
        #expect(await transport.callCount() == 0)
        #expect(vm.snapshot(for: .danmei) == nil)

        // Manual refresh triggers network and persists snapshot
        vm.updateCategory(.danmei, sources: [sourceA])
        try await waitUntil { !vm.isUpdating }
        #expect(await transport.callCount() == 1)
        #expect(vm.snapshot(for: .danmei)?.books.map(\.name) == ["长相思"])

        // New VM instance reads saved snapshot without triggering network
        let reloadedVM = RecommendationViewModel(store: store, aggregator: aggregator)
        reloadedVM.loadCachedSnapshot(for: .danmei)
        #expect(await transport.callCount() == 1)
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

        var source = BookSource(bookSourceUrl: "https://page-test.example", bookSourceName: "分页源")
        source.enabled = true
        source.enabledExplore = true
        source.exploreUrl = "仙侠::/xianxia?p={{page}}"
        source.ruleExplore = .init(bookList: "$.books", name: "$.name", author: "$.author", bookUrl: "$.url")
        source.customOrder = 1

        let vm = RecommendationViewModel(store: store, aggregator: aggregator)
        #expect(vm.paginatedSourceCount(for: .xianxia, in: [source]) == 1)

        // Page 1 fetch
        vm.updateCategory(.xianxia, sources: [source])
        try await waitUntil { !vm.isUpdating }
        #expect(vm.snapshot(for: .xianxia)?.currentPage == 1)
        #expect(vm.snapshot(for: .xianxia)?.books.map(\.name) == ["第一页古书"])

        // Dig Page 2 merges new book and marks it as latestBatchBookIDs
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

        let reloaded = RecommendationViewModel(store: store, aggregator: aggregator)
        reloaded.loadCachedSnapshot(for: .xianxia)
        #expect(reloaded.snapshot(for: .xianxia)?.currentPage == 2)
        #expect(reloaded.userState.dismissedBooks.count == 1)
        #expect(reloaded.userState.seenBookIDs.contains(page2Book.id))
        #expect(reloaded.userState.hideShelfBooks == false)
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

        // After cold reload (empty memory cache), book1 still opens goodSource directly from persisted resolvedOrigins
        let coldVM = RecommendationViewModel(store: store)
        coldVM.loadCachedIndexIfNeeded()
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
        if urlStr.contains("p=2") {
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
        let json = #"{"books":[{"name":"长相思","author":"桐华","url":"/book/1"}]}"#
        return .init(data: Data(json.utf8), statusCode: 200, headers: [:], finalURL: request.url!)
    }
}
