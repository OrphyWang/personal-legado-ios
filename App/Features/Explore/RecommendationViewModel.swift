import Foundation
import SwiftUI
#if SWIFT_PACKAGE
import LegadoCore
#endif

@MainActor
final class RecommendationViewModel: ObservableObject {
    @Published private(set) var index: RecommendationIndex = .init()
    @Published private(set) var snapshots: [String: RecommendationCategorySnapshot] = [:]
    @Published private(set) var userState: RecommendationUserState = .init()
    @Published private(set) var activeCategoryID: String?
    @Published private(set) var activeFetchPage = 1
    @Published private(set) var isUpdatingAll = false
    @Published private(set) var progressCompleted = 0
    @Published private(set) var progressTotal = 0
    @Published private(set) var progressSucceeded = 0
    @Published private(set) var allCategoriesCompleted = 0
    @Published private(set) var allCategoriesTotal = 0
    @Published var noticeMessage: String?
    @Published var errorMessage: String?
    @Published var lastDismissedRecord: DismissedBookRecord?

    struct CachedResolvedBook {
        let book: Book
        let source: BookSource
        let chapters: [BookChapter]
    }

    enum OpeningPlan {
        case preloaded(book: Book, source: BookSource, chapters: [BookChapter])
        case direct(searchBook: SearchBook, source: BookSource, fallbacks: [SearchBook])
        case autoMatchFreeSource(searchBook: SearchBook, placeholderSource: BookSource)
    }

    private let store: RecommendationSnapshotStore
    private let aggregator: RecommendationAggregator
    private var updateTask: Task<Void, Never>?
    private var hasLoadedIndex = false
    private var cachedSourceSignature = ""
    private var cachedSourceCounts: [String: Int] = [:]
    private var cachedPaginatedSourceCounts: [String: Int] = [:]
    private var sessionResolvedCache: [String: CachedResolvedBook] = [:]

    var isUpdating: Bool {
        activeCategoryID != nil || isUpdatingAll
    }

    init(
        store: RecommendationSnapshotStore = .live(),
        aggregator: RecommendationAggregator = .init()
    ) {
        self.store = store
        self.aggregator = aggregator
    }

    static func live() -> RecommendationViewModel {
        RecommendationViewModel(
            store: .live(),
            aggregator: RecommendationAggregator(
                exploreService: .init(),
                jinjiangProvider: JinjiangRankingProvider()
            )
        )
    }

    deinit {
        updateTask?.cancel()
    }

    /// Reads cached recommendation index and user preferences from disk only. Never triggers network requests.
    func loadCachedIndexIfNeeded() {
        guard !hasLoadedIndex else { return }
        hasLoadedIndex = true
        index = store.loadIndex()
        userState = store.loadUserState()
    }

    /// Reads a cached category snapshot from disk only. Never triggers network requests.
    func loadCachedSnapshot(for category: RecommendationCategory) {
        loadCachedIndexIfNeeded()
        if snapshots[category.id] == nil, let stored = store.loadSnapshot(categoryID: category.id) {
            snapshots[category.id] = stored
        }
    }

    func snapshot(for category: RecommendationCategory) -> RecommendationCategorySnapshot? {
        snapshots[category.id]
    }

    func meta(for category: RecommendationCategory) -> RecommendationCategoryMeta? {
        index.categories[category.id]
    }

    func sourceCount(for category: RecommendationCategory, in sources: [BookSource]) -> Int {
        refreshSourceCountCacheIfNeeded(for: sources)
        return cachedSourceCounts[category.id] ?? 0
    }

    func paginatedSourceCount(for category: RecommendationCategory, in sources: [BookSource]) -> Int {
        refreshSourceCountCacheIfNeeded(for: sources)
        return cachedPaginatedSourceCounts[category.id] ?? 0
    }

    func updateCategory(_ category: RecommendationCategory, sources: [BookSource]) {
        cancelUpdate()
        loadCachedSnapshot(for: category)
        noticeMessage = nil
        errorMessage = nil
        activeCategoryID = category.id
        activeFetchPage = 1
        isUpdatingAll = false
        progressCompleted = 0
        progressTotal = sourceCount(for: category, in: sources)
        progressSucceeded = 0

        let aggregator = self.aggregator
        let store = self.store
        let reportProgress: @Sendable (RecommendationProgress) -> Void = { [weak self] progress in
            guard let model = self else { return }
            Task { @MainActor in
                guard model.activeCategoryID == category.id else { return }
                model.progressCompleted = progress.completedSources
                model.progressTotal = progress.totalSources
                model.progressSucceeded = progress.succeededSources
            }
        }
        updateTask = Task { [weak self] in
            let snapshot = await aggregator.fetchCategory(category, sources: sources, page: 1, onProgress: reportProgress)
            guard let self else { return }
            defer {
                if self.activeCategoryID == category.id {
                    self.activeCategoryID = nil
                }
                self.updateTask = nil
            }
            guard !Task.isCancelled else {
                self.noticeMessage = "已停止更新，保留上次推荐内容"
                return
            }
            if snapshot.books.isEmpty {
                self.errorMessage = "「\(category.title)」本次未拉取到有效书籍，已保留上次内容"
                return
            }
            do {
                let updatedIndex = try store.saveSnapshot(snapshot)
                self.snapshots[category.id] = snapshot
                self.index = updatedIndex
                self.noticeMessage = "「\(category.title)」已更新：\(snapshot.succeededSourceCount) 源聚合 \(snapshot.books.count) 本"
            } catch {
                self.errorMessage = "保存推荐缓存失败：\(error.localizedDescription)"
            }
        }
    }

    func digNextPage(for category: RecommendationCategory, sources: [BookSource]) {
        cancelUpdate()
        loadCachedSnapshot(for: category)
        let existing = snapshots[category.id]
        let nextPage = max((existing?.currentPage ?? 0) + 1, 2)

        noticeMessage = nil
        errorMessage = nil
        activeCategoryID = category.id
        activeFetchPage = nextPage
        isUpdatingAll = false
        progressCompleted = 0
        let paginatedCount = paginatedSourceCount(for: category, in: sources)
        progressTotal = paginatedCount > 0 ? paginatedCount : sourceCount(for: category, in: sources)
        progressSucceeded = 0

        let aggregator = self.aggregator
        let store = self.store
        let reportProgress: @Sendable (RecommendationProgress) -> Void = { [weak self] progress in
            guard let model = self else { return }
            Task { @MainActor in
                guard model.activeCategoryID == category.id else { return }
                model.progressCompleted = progress.completedSources
                model.progressTotal = progress.totalSources
                model.progressSucceeded = progress.succeededSources
            }
        }
        updateTask = Task { [weak self] in
            let incoming = await aggregator.fetchCategory(
                category,
                sources: sources,
                page: nextPage,
                onProgress: reportProgress
            )
            guard let self else { return }
            defer {
                if self.activeCategoryID == category.id {
                    self.activeCategoryID = nil
                }
                self.updateTask = nil
            }
            guard !Task.isCancelled else {
                self.noticeMessage = "已停止挖掘，保留当前推荐内容"
                return
            }
            if incoming.books.isEmpty {
                self.errorMessage = "「\(category.title)」第 \(nextPage) 页未拉取到新书，可重置回第 1 页或稍后重试"
                return
            }

            let finalSnapshot: RecommendationCategorySnapshot
            let newlyAddedCount: Int
            if let existing {
                let merged = RecommendationAggregator.mergeSnapshots(existing: existing, incoming: incoming)
                finalSnapshot = merged.merged
                newlyAddedCount = merged.newlyAddedIDs.count
            } else {
                finalSnapshot = RecommendationCategorySnapshot(
                    categoryID: incoming.categoryID,
                    updatedAt: incoming.updatedAt,
                    books: incoming.books,
                    attemptedSourceCount: incoming.attemptedSourceCount,
                    succeededSourceCount: incoming.succeededSourceCount,
                    currentPage: nextPage,
                    latestBatchBookIDs: Set(incoming.books.map(\.id))
                )
                newlyAddedCount = incoming.books.count
            }

            do {
                let updatedIndex = try store.saveSnapshot(finalSnapshot)
                self.snapshots[category.id] = finalSnapshot
                self.index = updatedIndex
                if newlyAddedCount > 0 {
                    self.noticeMessage = "「\(category.title)」已挖至第 \(nextPage) 页：新增 \(newlyAddedCount) 本新书（累计 \(finalSnapshot.books.count) 本）"
                } else {
                    self.noticeMessage = "「\(category.title)」第 \(nextPage) 页暂无更多新书，可继续挖下一页或切换「随机漫游」"
                }
            } catch {
                self.errorMessage = "保存翻页结果失败：\(error.localizedDescription)"
            }
        }
    }

    func dismissBook(_ book: RecommendedBook) {
        loadCachedIndexIfNeeded()
        guard !userState.dismissedBooks.contains(where: { $0.id == book.id }) else { return }
        let record = DismissedBookRecord(book: book)
        var updated = userState
        updated.dismissedBooks.insert(record, at: 0)
        persistUserState(updated)
        lastDismissedRecord = record
    }

    func undoLastDismiss() {
        guard let record = lastDismissedRecord else { return }
        restoreDismissedBook(id: record.id)
        lastDismissedRecord = nil
    }

    func restoreDismissedBook(id: String) {
        loadCachedIndexIfNeeded()
        var updated = userState
        updated.dismissedBooks.removeAll { $0.id == id }
        persistUserState(updated)
        if lastDismissedRecord?.id == id {
            lastDismissedRecord = nil
        }
    }

    func clearAllDismissedBooks() {
        loadCachedIndexIfNeeded()
        var updated = userState
        updated.dismissedBooks.removeAll()
        persistUserState(updated)
        lastDismissedRecord = nil
        noticeMessage = "已恢复全部被屏蔽的书籍"
    }

    func markBooksAsSeen(_ books: [RecommendedBook]) {
        loadCachedIndexIfNeeded()
        guard !books.isEmpty else { return }
        var updated = userState
        var added = 0
        for book in books where updated.seenBookIDs.insert(book.id).inserted {
            added += 1
        }
        persistUserState(updated)
        noticeMessage = added > 0
            ? "已将 \(added) 本标记为已浏览，未看过的书将自动靠前"
            : "当前批次已全部在浏览记录中"
    }

    func clearSeenHistory() {
        loadCachedIndexIfNeeded()
        var updated = userState
        updated.seenBookIDs.removeAll()
        persistUserState(updated)
        noticeMessage = "已清空浏览降权记录"
    }

    func setHideShelfBooks(_ hide: Bool) {
        loadCachedIndexIfNeeded()
        guard userState.hideShelfBooks != hide else { return }
        var updated = userState
        updated.hideShelfBooks = hide
        persistUserState(updated)
    }

    private func persistUserState(_ updated: RecommendationUserState) {
        userState = updated
        try? store.saveUserState(updated)
    }

    func updateAllCategories(sources: [BookSource]) {
        cancelUpdate()
        loadCachedIndexIfNeeded()
        noticeMessage = nil
        errorMessage = nil
        let categories = RecommendationCategory.allCategories
        isUpdatingAll = true
        activeFetchPage = 1
        allCategoriesCompleted = 0
        allCategoriesTotal = categories.count

        let aggregator = self.aggregator
        let store = self.store
        updateTask = Task { [weak self] in
            guard let self else { return }
            var updatedCount = 0
            var totalBooks = 0
            defer {
                self.isUpdatingAll = false
                self.activeCategoryID = nil
                self.updateTask = nil
            }

            for category in categories {
                if Task.isCancelled { break }
                self.activeCategoryID = category.id
                self.progressCompleted = 0
                self.progressTotal = self.sourceCount(for: category, in: sources)
                self.progressSucceeded = 0

                let categoryID = category.id
                let reportProgress: @Sendable (RecommendationProgress) -> Void = { [weak self] progress in
                    guard let model = self else { return }
                    Task { @MainActor in
                        guard model.activeCategoryID == categoryID else { return }
                        model.progressCompleted = progress.completedSources
                        model.progressTotal = progress.totalSources
                        model.progressSucceeded = progress.succeededSources
                    }
                }
                let snapshot = await aggregator.fetchCategory(category, sources: sources, onProgress: reportProgress)
                if Task.isCancelled { break }
                if !snapshot.books.isEmpty, let newIndex = try? store.saveSnapshot(snapshot) {
                    self.snapshots[category.id] = snapshot
                    self.index = newIndex
                    updatedCount += 1
                    totalBooks += snapshot.books.count
                }
                self.allCategoriesCompleted += 1
            }

            if Task.isCancelled {
                if updatedCount > 0 {
                    self.noticeMessage = "已停止更新：已完成 \(updatedCount) 个大类并自动保存"
                } else {
                    self.noticeMessage = "已停止更新，保留上次推荐内容"
                }
                return
            }

            if updatedCount > 0 {
                if let marked = try? store.markFullUpdate(at: Date()) {
                    self.index = marked
                }
                self.noticeMessage = "全部分类更新完成：刷新 \(updatedCount) 个大类，共聚合 \(totalBooks) 本"
            } else {
                self.errorMessage = "未能拉取到新的推荐数据，已保留上次缓存内容"
            }
        }
    }

    func cancelUpdate() {
        updateTask?.cancel()
        updateTask = nil
        isUpdatingAll = false
        activeCategoryID = nil
    }

    func hasCachedResolution(for book: RecommendedBook) -> Bool {
        if let cached = sessionResolvedCache[book.id], !cached.chapters.isEmpty {
            return true
        }
        return userState.resolvedOrigins[book.id] != nil
    }

    func recordResolvedBook(bookID: String, book: Book, source: BookSource, chapters: [BookChapter]) {
        guard !chapters.isEmpty else { return }
        loadCachedIndexIfNeeded()
        sessionResolvedCache[bookID] = CachedResolvedBook(book: book, source: source, chapters: chapters)

        var updated = userState
        updated.resolvedOrigins[bookID] = ResolvedBookOrigin(
            sourceURL: source.bookSourceUrl,
            sourceName: source.bookSourceName,
            bookURL: book.bookUrl,
            tocURL: book.tocUrl,
            updatedAt: Date()
        )
        var health = updated.sourceHealth[source.bookSourceUrl] ?? SourceHealthRecord()
        health.successes += 1
        health.lastSucceededAt = Date()
        updated.sourceHealth[source.bookSourceUrl] = health
        persistUserState(updated)
    }

    func recordSourceFailure(sourceURL: String) {
        guard sourceURL != JinjiangRankingProvider.virtualSourceURL else { return }
        loadCachedIndexIfNeeded()
        var updated = userState
        var health = updated.sourceHealth[sourceURL] ?? SourceHealthRecord()
        health.failures += 1
        health.lastFailedAt = Date()
        updated.sourceHealth[sourceURL] = health
        persistUserState(updated)
    }

    func openingPlan(
        for book: RecommendedBook,
        in sources: [BookSource]
    ) -> OpeningPlan {
        let enabledByURL = Dictionary(
            sources.filter(\.enabled).map { ($0.bookSourceUrl, $0) },
            uniquingKeysWith: { first, _ in first }
        )

        if let cached = sessionResolvedCache[book.id],
           !cached.chapters.isEmpty,
           let liveSource = enabledByURL[cached.source.bookSourceUrl] {
            return .preloaded(book: cached.book, source: liveSource, chapters: cached.chapters)
        }

        var orderedCandidates: [(searchBook: SearchBook, source: BookSource)] = []
        var seenSourceURLs = Set<String>()

        if let saved = userState.resolvedOrigins[book.id],
           let liveSource = enabledByURL[saved.sourceURL],
           seenSourceURLs.insert(saved.sourceURL).inserted {
            let origin = RecommendationOrigin(
                sourceURL: saved.sourceURL,
                sourceName: liveSource.bookSourceName,
                bookURL: saved.bookURL,
                kindTitle: book.primaryOrigin.kindTitle
            )
            var search = book.toSearchBook(using: origin)
            if !saved.tocURL.isEmpty { search.tocURL = saved.tocURL }
            orderedCandidates.append((search, liveSource))
        }

        let healthMap = userState.sourceHealth
        let now = Date()
        let realOrigins = ([book.primaryOrigin] + book.candidateOrigins)
            .filter { $0.sourceURL != JinjiangRankingProvider.virtualSourceURL }
            .sorted { lhs, rhs in
                let lh = healthMap[lhs.sourceURL]?.priorityScore(now: now) ?? 0
                let rh = healthMap[rhs.sourceURL]?.priorityScore(now: now) ?? 0
                if lh != rh { return lh > rh }
                let lo = enabledByURL[lhs.sourceURL]?.customOrder ?? Int.max
                let ro = enabledByURL[rhs.sourceURL]?.customOrder ?? Int.max
                return lo < ro
            }

        for origin in realOrigins where seenSourceURLs.insert(origin.sourceURL).inserted {
            if let source = enabledByURL[origin.sourceURL] {
                orderedCandidates.append((book.toSearchBook(using: origin), source))
            }
        }

        if let first = orderedCandidates.first {
            return .direct(
                searchBook: first.searchBook,
                source: first.source,
                fallbacks: Array(orderedCandidates.dropFirst().map(\.searchBook))
            )
        }

        return .autoMatchFreeSource(
            searchBook: book.toSearchBook(using: book.primaryOrigin),
            placeholderSource: JinjiangRankingProvider.virtualSource()
        )
    }

    func resolveOpeningTarget(
        for book: RecommendedBook,
        in sources: [BookSource]
    ) -> (searchBook: SearchBook, source: BookSource, fallbacks: [SearchBook])? {
        switch openingPlan(for: book, in: sources) {
        case .preloaded(let cachedBook, let source, _):
            let origin = RecommendationOrigin(
                sourceURL: source.bookSourceUrl,
                sourceName: source.bookSourceName,
                bookURL: cachedBook.bookUrl,
                kindTitle: book.primaryOrigin.kindTitle
            )
            return (book.toSearchBook(using: origin), source, [])
        case .direct(let searchBook, let source, let fallbacks):
            return (searchBook, source, fallbacks)
        case .autoMatchFreeSource:
            return nil
        }
    }

    private func refreshSourceCountCacheIfNeeded(for sources: [BookSource]) {
        let signature = "\(sources.count)-\(sources.filter { $0.enabled && $0.enabledExplore }.count)-\(sources.first?.id ?? "")-\(sources.last?.id ?? "")"
        guard signature != cachedSourceSignature else { return }
        cachedSourceSignature = signature
        cachedSourceCounts = RecommendationTaxonomy.sourceCounts(from: sources)
        var paginated: [String: Int] = [:]
        for category in RecommendationCategory.allCategories {
            paginated[category.id] = RecommendationTaxonomy
                .matchedEntries(for: category, from: sources)
                .filter(\.supportsPagination)
                .count
        }
        cachedPaginatedSourceCounts = paginated
    }
}
