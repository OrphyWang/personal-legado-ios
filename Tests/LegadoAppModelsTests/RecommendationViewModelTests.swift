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
