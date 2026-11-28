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
    @Published private(set) var updatePhase: RecommendationUpdatePhase = .idle
    @Published private(set) var isUpdatingAll = false
    @Published private(set) var progressCompleted = 0
    @Published private(set) var progressTotal = 0
    @Published private(set) var progressSucceeded = 0
    @Published private(set) var verifyProcessed = 0
    @Published private(set) var verifyTotal = 0
    @Published private(set) var verifyPassed = 0
    @Published private(set) var verifyDiscarded = 0
    @Published private(set) var verifyTrippedSources = 0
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

    private struct VerificationRunSummary {
        let savedSnapshot: RecommendationCategorySnapshot?
        let newlyVerifiedCount: Int
        let discardedCount: Int
        let rawCandidateCount: Int
        let wasCancelled: Bool
    }

    private let store: RecommendationSnapshotStore
    private let aggregator: RecommendationAggregator
    private let verifier: RecommendationSourceVerifier
    private var updateTask: Task<Void, Never>?
    private var activeRunID: UUID?
    private var hasLoadedIndex = false
    private var cachedSourceSignature = ""
    private var cachedSourceCounts: [String: Int] = [:]
    private var cachedPaginatedSourceCounts: [String: Int] = [:]
    private var sessionResolvedCache: [String: CachedResolvedBook] = [:]
    private var sessionResolvedOrder: [String] = []
    private let maxSessionResolvedCache = 400

    var isUpdating: Bool {
        activeCategoryID != nil || isUpdatingAll
    }

    init(
        store: RecommendationSnapshotStore = .live(),
        aggregator: RecommendationAggregator = .init(),
        verifier: RecommendationSourceVerifier = .init()
    ) {
        self.store = store
        self.aggregator = aggregator
        self.verifier = verifier
    }

    static func live() -> RecommendationViewModel {
        RecommendationViewModel(
            store: .live(),
            aggregator: RecommendationAggregator(
                exploreService: .init(),
                jinjiangProvider: JinjiangRankingProvider()
            ),
            verifier: RecommendationSourceVerifier()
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
        cancelRunningTaskForReplacement()
        loadCachedSnapshot(for: category)
        noticeMessage = nil
        errorMessage = nil
        isUpdatingAll = false
        let runID = UUID()
        activeRunID = runID
        activeCategoryID = category.id
        activeFetchPage = 1
        updatePhase = .fetchingSources
        progressCompleted = 0
        progressTotal = sourceCount(for: category, in: sources)
        progressSucceeded = 0
        resetVerificationCounters()

        updateTask = Task { [weak self] in
            guard let self else { return }
            defer { self.finishRunIfCurrent(runID) }

            let summary = await self.runCategoryPipeline(
                category,
                sources: sources,
                page: 1,
                mergeWith: nil,
                runID: runID
            )
            guard self.activeRunID == runID else { return }

            if summary.wasCancelled {
                if let saved = summary.savedSnapshot, !saved.books.isEmpty {
                    self.noticeMessage = "已停止更新：保留 \(saved.books.count) 本确认可读书籍（已舍弃 \(summary.discardedCount) 本无源）"
                } else {
                    self.noticeMessage = "已停止更新，保留上次推荐内容"
                }
                return
            }

            if let saved = summary.savedSnapshot, !saved.books.isEmpty {
                if summary.discardedCount > 0 {
                    self.noticeMessage = "「\(category.title)」更新完成：确认 \(saved.books.count) 本可读，舍弃 \(summary.discardedCount) 本无源"
                } else {
                    self.noticeMessage = "「\(category.title)」更新完成：确认 \(saved.books.count) 本全部有可用目录"
                }
            } else if summary.rawCandidateCount > 0 {
                self.errorMessage = "「\(category.title)」拉取到的 \(summary.rawCandidateCount) 本候选均未检出有效目录，已保留上次内容"
            } else {
                self.errorMessage = "「\(category.title)」本次未拉取到有效书籍，已保留上次内容"
            }
        }
    }

    func digNextPage(for category: RecommendationCategory, sources: [BookSource]) {
        cancelRunningTaskForReplacement()
        loadCachedSnapshot(for: category)
        let existing = snapshots[category.id]
        let nextPage = max((existing?.currentPage ?? 0) + 1, 2)

        noticeMessage = nil
        errorMessage = nil
        isUpdatingAll = false
        let runID = UUID()
        activeRunID = runID
        activeCategoryID = category.id
        activeFetchPage = nextPage
        updatePhase = .fetchingSources
        progressCompleted = 0
        let paginatedCount = paginatedSourceCount(for: category, in: sources)
        progressTotal = paginatedCount > 0 ? paginatedCount : sourceCount(for: category, in: sources)
        progressSucceeded = 0
        resetVerificationCounters()

        updateTask = Task { [weak self] in
            guard let self else { return }
            defer { self.finishRunIfCurrent(runID) }

            let summary = await self.runCategoryPipeline(
                category,
                sources: sources,
                page: nextPage,
                mergeWith: existing,
                runID: runID
            )
            guard self.activeRunID == runID else { return }

            if summary.wasCancelled {
                if summary.newlyVerifiedCount > 0, let saved = summary.savedSnapshot {
                    self.noticeMessage = "已停止挖掘：已保留新增的 \(summary.newlyVerifiedCount) 本可读新书（累计 \(saved.books.count) 本）"
                } else {
                    self.noticeMessage = "已停止挖掘，保留当前推荐内容"
                }
                return
            }

            guard let saved = summary.savedSnapshot else {
                self.errorMessage = "「\(category.title)」第 \(nextPage) 页未拉取到有效新书，可重置回第 1 页或稍后重试"
                return
            }
            if summary.newlyVerifiedCount > 0 {
                let discardedSuffix = summary.discardedCount > 0 ? "，舍弃 \(summary.discardedCount) 本无源" : ""
                self.noticeMessage = "「\(category.title)」已挖至第 \(nextPage) 页：新增 \(summary.newlyVerifiedCount) 本可读新书\(discardedSuffix)（累计 \(saved.books.count) 本）"
            } else {
                self.noticeMessage = "「\(category.title)」第 \(nextPage) 页暂无更多可读新书，可继续挖下一页或切换「随机漫游」"
            }
        }
    }

    func updateAllCategories(sources: [BookSource]) {
        cancelRunningTaskForReplacement()
        loadCachedIndexIfNeeded()
        noticeMessage = nil
        errorMessage = nil
        let categories = RecommendationCategory.allCategories
        let runID = UUID()
        activeRunID = runID
        isUpdatingAll = true
        activeFetchPage = 1
        updatePhase = .fetchingSources
        allCategoriesCompleted = 0
        allCategoriesTotal = categories.count

        updateTask = Task { [weak self] in
            guard let self else { return }
            var updatedCount = 0
            var totalBooks = 0
            var totalDiscarded = 0
            defer { self.finishRunIfCurrent(runID) }

            for category in categories {
                if Task.isCancelled || self.activeRunID != runID { break }
                self.activeCategoryID = category.id
                self.updatePhase = .fetchingSources
                self.progressCompleted = 0
                self.progressTotal = self.sourceCount(for: category, in: sources)
                self.progressSucceeded = 0
                self.resetVerificationCounters()

                let summary = await self.runCategoryPipeline(
                    category,
                    sources: sources,
                    page: 1,
                    mergeWith: nil,
                    runID: runID
                )
                if let saved = summary.savedSnapshot, !saved.books.isEmpty {
                    updatedCount += 1
                    totalBooks += saved.books.count
                }
                totalDiscarded += summary.discardedCount
                if summary.wasCancelled || Task.isCancelled || self.activeRunID != runID {
                    break
                }
                self.allCategoriesCompleted += 1
            }

            guard self.activeRunID == runID else { return }

            if Task.isCancelled {
                if updatedCount > 0 {
                    self.noticeMessage = "已停止更新：已保存 \(updatedCount) 个大类共 \(totalBooks) 本确认可读书籍"
                } else {
                    self.noticeMessage = "已停止更新，保留上次推荐内容"
                }
                return
            }

            if updatedCount > 0 {
                if let marked = try? self.store.markFullUpdate(at: Date()) {
                    self.index = marked
                }
                let discardSuffix = totalDiscarded > 0 ? "，舍弃 \(totalDiscarded) 本无源" : ""
                self.noticeMessage = "全部分类更新完成：刷新 \(updatedCount) 个大类，确认 \(totalBooks) 本可读\(discardSuffix)"
            } else {
                self.errorMessage = "未能拉取到确认可读的推荐数据，已保留上次缓存内容"
            }
        }
    }

    func cancelUpdate() {
        guard let task = updateTask else {
            isUpdatingAll = false
            activeCategoryID = nil
            updatePhase = .idle
            return
        }
        task.cancel()
    }

    private func cancelRunningTaskForReplacement() {
        activeRunID = nil
        updateTask?.cancel()
        updateTask = nil
        isUpdatingAll = false
        activeCategoryID = nil
        updatePhase = .idle
    }

    private func finishRunIfCurrent(_ runID: UUID) {
        guard activeRunID == runID else { return }
        activeRunID = nil
        isUpdatingAll = false
        activeCategoryID = nil
        updatePhase = .idle
        updateTask = nil
    }

    private func resetVerificationCounters() {
        verifyProcessed = 0
        verifyTotal = 0
        verifyPassed = 0
        verifyDiscarded = 0
        verifyTrippedSources = 0
    }

    private func runCategoryPipeline(
        _ category: RecommendationCategory,
        sources: [BookSource],
        page: Int,
        mergeWith existing: RecommendationCategorySnapshot?,
        runID: UUID
    ) async -> VerificationRunSummary {
        let categoryID = category.id
        let reportProgress: @Sendable (RecommendationProgress) -> Void = { [weak self] progress in
            guard let model = self else { return }
            Task { @MainActor in
                guard model.activeRunID == runID, model.activeCategoryID == categoryID else { return }
                model.progressCompleted = progress.completedSources
                model.progressTotal = progress.totalSources
                model.progressSucceeded = progress.succeededSources
            }
        }

        let rawSnapshot = await aggregator.fetchCategory(
            category,
            sources: sources,
            page: page,
            onProgress: reportProgress
        )
        if Task.isCancelled || activeRunID != runID {
            return VerificationRunSummary(
                savedSnapshot: nil,
                newlyVerifiedCount: 0,
                discardedCount: 0,
                rawCandidateCount: rawSnapshot.books.count,
                wasCancelled: true
            )
        }
        guard !rawSnapshot.books.isEmpty else {
            return VerificationRunSummary(
                savedSnapshot: nil,
                newlyVerifiedCount: 0,
                discardedCount: 0,
                rawCandidateCount: 0,
                wasCancelled: false
            )
        }

        // For deep pagination (page >= 2), merge already-existing verified books immediately at 0 network cost
        // and only verify brand-new candidates from the incoming page.
        var baseExisting = existing
        let candidatesToVerify: [RecommendedBook]
        if let existing {
            let existingIDs = Set(existing.books.map(\.id))
            let overlap = rawSnapshot.books.filter { existingIDs.contains($0.id) }
            if !overlap.isEmpty {
                let overlapSnap = RecommendationCategorySnapshot(
                    categoryID: categoryID,
                    updatedAt: rawSnapshot.updatedAt,
                    books: overlap,
                    attemptedSourceCount: rawSnapshot.attemptedSourceCount,
                    succeededSourceCount: rawSnapshot.succeededSourceCount,
                    currentPage: page,
                    latestBatchBookIDs: []
                )
                baseExisting = RecommendationAggregator.mergeSnapshots(
                    existing: existing,
                    incoming: overlapSnap
                ).merged
            }
            candidatesToVerify = rawSnapshot.books.filter { !existingIDs.contains($0.id) }
        } else {
            candidatesToVerify = rawSnapshot.books
        }

        if candidatesToVerify.isEmpty {
            if var base = baseExisting {
                base.currentPage = max(base.currentPage, page)
                base.updatedAt = Date()
                if let updatedIndex = try? store.saveSnapshot(base) {
                    snapshots[categoryID] = base
                    index = updatedIndex
                }
                return VerificationRunSummary(
                    savedSnapshot: base,
                    newlyVerifiedCount: 0,
                    discardedCount: 0,
                    rawCandidateCount: rawSnapshot.books.count,
                    wasCancelled: false
                )
            }
            return VerificationRunSummary(
                savedSnapshot: nil,
                newlyVerifiedCount: 0,
                discardedCount: 0,
                rawCandidateCount: rawSnapshot.books.count,
                wasCancelled: false
            )
        }

        updatePhase = .verifyingBooks
        verifyProcessed = 0
        verifyTotal = candidatesToVerify.count
        verifyPassed = 0
        verifyDiscarded = 0
        verifyTrippedSources = 0

        let stream = verifier.verifyBooksStream(
            categoryID: categoryID,
            candidates: candidatesToVerify,
            sources: sources,
            resolvedOrigins: userState.resolvedOrigins,
            sourceHealth: userState.sourceHealth,
            completedSources: rawSnapshot.attemptedSourceCount,
            totalSources: max(progressTotal, rawSnapshot.attemptedSourceCount),
            succeededSources: rawSnapshot.succeededSourceCount
        )

        var verifiedBatch: [RecommendedBook] = []
        verifiedBatch.reserveCapacity(min(candidatesToVerify.count, 256))
        var discardedCount = 0
        var pendingResolvedOrigins: [String: ResolvedBookOrigin] = [:]
        var succeededSourcesDelta: [String: Int] = [:]
        var failedSourcesDelta: [String: Int] = [:]
        var lastUIFlush = Date.distantPast
        var lastProgressFlush = Date.distantPast
        var lastDiskPersistCount = 0
        var latestSavedSnapshot: RecommendationCategorySnapshot?

        func flushHealthAndOrigins() {
            guard !pendingResolvedOrigins.isEmpty || !succeededSourcesDelta.isEmpty || !failedSourcesDelta.isEmpty else {
                return
            }
            var updated = userState
            let now = Date()
            for (bookID, origin) in pendingResolvedOrigins {
                updated.resolvedOrigins[bookID] = origin
            }
            for (url, count) in succeededSourcesDelta where url != JinjiangRankingProvider.virtualSourceURL {
                var health = updated.sourceHealth[url] ?? SourceHealthRecord()
                health.successes += count
                health.lastSucceededAt = now
                updated.sourceHealth[url] = health
            }
            for (url, count) in failedSourcesDelta where url != JinjiangRankingProvider.virtualSourceURL {
                var health = updated.sourceHealth[url] ?? SourceHealthRecord()
                health.failures += count
                health.lastFailedAt = now
                updated.sourceHealth[url] = health
            }
            pendingResolvedOrigins.removeAll(keepingCapacity: true)
            succeededSourcesDelta.removeAll(keepingCapacity: true)
            failedSourcesDelta.removeAll(keepingCapacity: true)
            persistUserState(updated)
        }

        func flushVerifiedSnapshot(persistToDisk: Bool) -> RecommendationCategorySnapshot? {
            guard !verifiedBatch.isEmpty else { return latestSavedSnapshot }
            let now = Date()
            let sortedVerified = Self.sortRecommendedBooks(verifiedBatch)
            let incomingSnap = RecommendationCategorySnapshot(
                categoryID: categoryID,
                updatedAt: now,
                books: sortedVerified,
                attemptedSourceCount: rawSnapshot.attemptedSourceCount,
                succeededSourceCount: rawSnapshot.succeededSourceCount,
                currentPage: page,
                latestBatchBookIDs: Set(sortedVerified.map(\.id))
            )
            let targetSnapshot: RecommendationCategorySnapshot
            if let base = baseExisting {
                targetSnapshot = RecommendationAggregator.mergeSnapshots(
                    existing: base,
                    incoming: incomingSnap
                ).merged
            } else {
                targetSnapshot = incomingSnap
            }

            if activeRunID == runID {
                snapshots[categoryID] = targetSnapshot
            }
            if persistToDisk {
                if let updatedIndex = try? store.saveSnapshot(targetSnapshot) {
                    if activeRunID == runID {
                        index = updatedIndex
                    }
                    latestSavedSnapshot = targetSnapshot
                    lastDiskPersistCount = verifiedBatch.count
                }
                flushHealthAndOrigins()
            }
            lastUIFlush = now
            return targetSnapshot
        }

        for await event in stream {
            if Task.isCancelled || activeRunID != runID { break }
            switch event {
            case .verified(let item):
                verifiedBatch.append(item.recommendedBook)
                if !item.usedCache {
                    if let resolvedBook = item.resolvedBook {
                        if item.isCompleteTOC && !item.chapters.isEmpty {
                            storeSessionResolved(
                                bookID: item.recommendedBook.id,
                                book: resolvedBook,
                                source: item.source,
                                chapters: item.chapters
                            )
                        }
                        pendingResolvedOrigins[item.recommendedBook.id] = ResolvedBookOrigin(
                            sourceURL: item.source.bookSourceUrl,
                            sourceName: item.source.bookSourceName,
                            bookURL: resolvedBook.bookUrl,
                            tocURL: resolvedBook.tocUrl,
                            updatedAt: Date()
                        )
                    }
                    succeededSourcesDelta[item.source.bookSourceUrl, default: 0] += 1
                }
                let now = Date()
                let shouldPersist = verifiedBatch.count - lastDiskPersistCount >= 25
                let shouldFlushUI = verifiedBatch.count <= 5
                    || shouldPersist
                    || now.timeIntervalSince(lastUIFlush) >= 0.45
                if shouldFlushUI {
                    _ = flushVerifiedSnapshot(persistToDisk: shouldPersist)
                }

            case .discarded(_, let failedURLs):
                discardedCount += 1
                for url in failedURLs {
                    failedSourcesDelta[url, default: 0] += 1
                }

            case .progress(let progress):
                let now = Date()
                let isMilestone = progress.processedBooks == progress.totalCandidates
                    || progress.verifiedBooks <= 5
                    || now.timeIntervalSince(lastProgressFlush) >= 0.15
                if isMilestone, activeRunID == runID {
                    verifyProcessed = progress.processedBooks
                    verifyTotal = progress.totalCandidates
                    verifyPassed = progress.verifiedBooks
                    verifyDiscarded = progress.discardedBooks
                    verifyTrippedSources = progress.trippedSources
                    lastProgressFlush = now
                }
            }
        }

        let cancelled = Task.isCancelled || activeRunID != runID
        if activeRunID == runID {
            verifyDiscarded = discardedCount
            verifyPassed = verifiedBatch.count
        }
        if !verifiedBatch.isEmpty {
            let finalSnap = flushVerifiedSnapshot(persistToDisk: true)
            return VerificationRunSummary(
                savedSnapshot: finalSnap,
                newlyVerifiedCount: verifiedBatch.count,
                discardedCount: discardedCount,
                rawCandidateCount: rawSnapshot.books.count,
                wasCancelled: cancelled
            )
        }

        flushHealthAndOrigins()
        if !cancelled, var base = baseExisting {
            base.currentPage = max(base.currentPage, page)
            base.updatedAt = Date()
            if let updatedIndex = try? store.saveSnapshot(base) {
                if activeRunID == runID {
                    snapshots[categoryID] = base
                    index = updatedIndex
                }
                return VerificationRunSummary(
                    savedSnapshot: base,
                    newlyVerifiedCount: 0,
                    discardedCount: discardedCount,
                    rawCandidateCount: rawSnapshot.books.count,
                    wasCancelled: false
                )
            }
        }

        return VerificationRunSummary(
            savedSnapshot: nil,
            newlyVerifiedCount: 0,
            discardedCount: discardedCount,
            rawCandidateCount: rawSnapshot.books.count,
            wasCancelled: cancelled
        )
    }

    private static func sortRecommendedBooks(_ books: [RecommendedBook]) -> [RecommendedBook] {
        books.sorted { lhs, rhs in
            if lhs.recommendCount != rhs.recommendCount {
                return lhs.recommendCount > rhs.recommendCount
            }
            let lhsRichness = (lhs.coverURL != nil ? 2 : 0) + (lhs.intro != nil ? 1 : 0) + (!lhs.author.isEmpty ? 1 : 0)
            let rhsRichness = (rhs.coverURL != nil ? 2 : 0) + (rhs.intro != nil ? 1 : 0) + (!rhs.author.isEmpty ? 1 : 0)
            if lhsRichness != rhsRichness {
                return lhsRichness > rhsRichness
            }
            return lhs.sourceOrder < rhs.sourceOrder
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

    func markBookUnavailable(bookID: String, inCategoryID categoryID: String) {
        loadCachedIndexIfNeeded()
        sessionResolvedCache.removeValue(forKey: bookID)
        sessionResolvedOrder.removeAll { $0 == bookID }

        var updatedState = userState
        if updatedState.resolvedOrigins.removeValue(forKey: bookID) != nil {
            persistUserState(updatedState)
        }

        guard var snap = snapshots[categoryID] else { return }
        let before = snap.books.count
        snap.books.removeAll { $0.id == bookID }
        guard snap.books.count != before else { return }
        snap.updatedAt = Date()
        snapshots[categoryID] = snap
        if let updatedIndex = try? store.saveSnapshot(snap) {
            index = updatedIndex
        }
    }

    private func persistUserState(_ updated: RecommendationUserState) {
        userState = updated
        try? store.saveUserState(updated)
    }

    private func storeSessionResolved(bookID: String, book: Book, source: BookSource, chapters: [BookChapter]) {
        guard !chapters.isEmpty else { return }
        if sessionResolvedCache[bookID] == nil {
            sessionResolvedOrder.append(bookID)
        }
        sessionResolvedCache[bookID] = CachedResolvedBook(book: book, source: source, chapters: chapters)
        while sessionResolvedOrder.count > maxSessionResolvedCache {
            let evicted = sessionResolvedOrder.removeFirst()
            sessionResolvedCache.removeValue(forKey: evicted)
        }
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
        storeSessionResolved(bookID: bookID, book: book, source: source, chapters: chapters)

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
