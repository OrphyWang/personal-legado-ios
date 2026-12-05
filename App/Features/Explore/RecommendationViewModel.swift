import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
#if os(iOS) && canImport(BackgroundTasks)
import BackgroundTasks
#endif
#if SWIFT_PACKAGE
import LegadoCore
#endif

@MainActor
final class RecommendationViewModel: ObservableObject {
    static let backgroundProcessingTaskIdentifier = "com.personal.legado.recommendation.sync"

    @Published private(set) var index: RecommendationIndex = .init()
    @Published private(set) var snapshots: [String: RecommendationCategorySnapshot] = [:]
    @Published private(set) var userState: RecommendationUserState = .init()
    @Published private(set) var pendingCheckpoint: PendingVerificationCheckpoint?
    @Published private(set) var hasSourceCountsReady = false
    @Published private(set) var cachedSourceCounts: [String: Int] = [:]
    @Published private(set) var cachedPaginatedSourceCounts: [String: Int] = [:]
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
    @Published private(set) var verifyTimedOut = 0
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
        let priority: Int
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
        let pausedForBackground: Bool
    }

    private struct ActiveCheckpointContext {
        let categoryID: String
        let page: Int
        let isDigNextPage: Bool
        let remainingCategoryIDs: [String]
        let isUpdatingAll: Bool
        let allCategoriesCompleted: Int
        let allCategoriesTotal: Int
        let attemptedSourceCount: Int
        let succeededSourceCount: Int
        let totalCandidates: Int
        var verifiedSoFar: Int
        var discardedSoFar: Int
        var remainingOrder: [String]
        var remainingByID: [String: RecommendedBook]
    }

    private struct ActiveFetchContext {
        let categoryID: String
        let page: Int
        let isDigNextPage: Bool
        let remainingCategoryIDs: [String]
        let isUpdatingAll: Bool
        let allCategoriesCompleted: Int
        let allCategoriesTotal: Int
    }

    private let store: RecommendationSnapshotStore
    private let aggregator: RecommendationAggregator
    private let verifier: RecommendationSourceVerifier
    private var updateTask: Task<Void, Never>?
    private var activeRunID: UUID?
    private var isPausingForBackground = false
    private var isInBackground = false
    private var backgroundEntryVerifiedCount = 0
    private var activeFetchContext: ActiveFetchContext?
    private var activeCheckpointContext: ActiveCheckpointContext?
    private var activeFlushBeforePause: (@MainActor () -> Void)?
    private var activeBackgroundTaskCompletion: (@MainActor (Bool) -> Void)?
    private var hasLoadedIndex = false
    private var cachedSourceSignature = ""
    private var pendingSourceSignature = ""
    private var sourceCountRefreshTask: Task<Void, Never>?
    private var prewarmTask: Task<Void, Never>?
    private var sessionResolvedCache: [String: CachedResolvedBook] = [:]
    private let maxSessionResolvedCache = 250

    #if canImport(UIKit)
    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid
    #endif

    var isUpdating: Bool {
        activeCategoryID != nil || isUpdatingAll
    }

    var hasPendingCheckpoint: Bool {
        pendingCheckpoint != nil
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
                officialRankings: OfficialRankingSuite.live()
            ),
            verifier: RecommendationSourceVerifier()
        )
    }

    deinit {
        updateTask?.cancel()
        sourceCountRefreshTask?.cancel()
        prewarmTask?.cancel()
    }

    /// Reads cached recommendation index, preferences, and any pending background checkpoint from disk only. Never triggers network requests.
    func loadCachedIndexIfNeeded() {
        guard !hasLoadedIndex else { return }
        hasLoadedIndex = true
        index = store.loadIndex()
        userState = store.loadUserState()
        if let savedCheckpoint = store.loadCheckpoint() {
            if Date().timeIntervalSince(savedCheckpoint.savedAt) < 24 * 3600 {
                pendingCheckpoint = savedCheckpoint
            } else {
                store.clearCheckpoint()
            }
        }
    }

    /// Asynchronously pre-loads disk cache and computes single-pass source counts off the main thread
    /// so tapping the Explore tab renders instantaneously with zero frame drops.
    func prewarmAsync(sources: [BookSource]) async {
        if !hasLoadedIndex {
            let localStore = store
            let loaded = await Task.detached(priority: .userInitiated) {
                let loadedIndex = localStore.loadIndex()
                let loadedState = localStore.loadUserState()
                let loadedCheckpoint = localStore.loadCheckpoint()
                return (loadedIndex, loadedState, loadedCheckpoint)
            }.value
            if !hasLoadedIndex {
                hasLoadedIndex = true
                index = loaded.0
                userState = loaded.1
                if let savedCheckpoint = loaded.2 {
                    if Date().timeIntervalSince(savedCheckpoint.savedAt) < 24 * 3600 {
                        pendingCheckpoint = savedCheckpoint
                    } else {
                        store.clearCheckpoint()
                    }
                }
            }
        }

        let signature = Self.makeSourceSignature(for: sources)
        guard signature != cachedSourceSignature else {
            if !hasSourceCountsReady {
                hasSourceCountsReady = true
            }
            return
        }
        pendingSourceSignature = signature
        let snapshotSources = sources
        let summary = await Task.detached(priority: .userInitiated) {
            RecommendationTaxonomy.sourceSummary(from: snapshotSources)
        }.value
        guard pendingSourceSignature == signature || cachedSourceSignature != signature else { return }
        cachedSourceSignature = signature
        pendingSourceSignature = ""
        cachedSourceCounts = summary.counts
        cachedPaginatedSourceCounts = summary.paginatedCounts
        hasSourceCountsReady = true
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

    /// Pure O(1) lookup safe to call inside SwiftUI `body`; triggers off-main-thread refresh if stale.
    func sourceCount(for category: RecommendationCategory, in sources: [BookSource]) -> Int {
        scheduleSourceCountRefreshIfNeeded(for: sources)
        if category.id == RecommendationCategory.poGB.id {
            return POGBRankingProvider.selectSources(from: sources, limit: 14).count
        }
        let exploreCount = cachedSourceCounts[category.id] ?? 0
        if exploreCount > 0 {
            return exploreCount
        }
        return sources.isEmpty ? 0 : OfficialRankingPlatform.supportedPlatforms(for: category).count
    }

    /// Pure O(1) lookup safe to call inside SwiftUI `body`; triggers off-main-thread refresh if stale.
    func paginatedSourceCount(for category: RecommendationCategory, in sources: [BookSource]) -> Int {
        scheduleSourceCountRefreshIfNeeded(for: sources)
        if category.id == RecommendationCategory.poGB.id {
            return POGBRankingProvider.selectSources(from: sources, limit: 14).count
        }
        return cachedPaginatedSourceCounts[category.id] ?? 0
    }

    func updateCategory(_ category: RecommendationCategory, sources: [BookSource]) {
        cancelRunningTaskForReplacement(clearCheckpoint: true)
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
        if isInBackground {
            beginFreshBackgroundLease()
        }

        updateTask = Task { [weak self] in
            guard let self else { return }
            defer { self.finishRunIfCurrent(runID) }

            let summary = await self.runCategoryPipeline(
                category,
                sources: sources,
                page: 1,
                mergeWith: nil,
                isDigNextPage: false,
                remainingCategoryIDs: [],
                runID: runID
            )
            guard self.activeRunID == runID else { return }
            if summary.pausedForBackground { return }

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
                    let totalChecked = saved.books.count + summary.discardedCount
                    let rate = totalChecked > 0 ? Int((Double(saved.books.count) * 100.0 / Double(totalChecked)).rounded()) : 100
                    self.noticeMessage = "「\(category.title)」更新完成：确认 \(saved.books.count) 本可读（可读率 \(rate)%），已跳过 \(summary.discardedCount) 本暂无免费源"
                } else {
                    self.noticeMessage = "「\(category.title)」更新完成：确认 \(saved.books.count) 本全部有可用目录（可读率 100%）"
                }
            } else if summary.rawCandidateCount > 0 {
                self.errorMessage = "「\(category.title)」拉取到的 \(summary.rawCandidateCount) 本候选均未检出有效目录，已保留上次内容"
            } else {
                self.errorMessage = "「\(category.title)」本次未拉取到有效书籍，已保留上次内容"
            }
        }
    }

    func digNextPage(for category: RecommendationCategory, sources: [BookSource]) {
        cancelRunningTaskForReplacement(clearCheckpoint: true)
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
        if isInBackground {
            beginFreshBackgroundLease()
        }

        updateTask = Task { [weak self] in
            guard let self else { return }
            defer { self.finishRunIfCurrent(runID) }

            let summary = await self.runCategoryPipeline(
                category,
                sources: sources,
                page: nextPage,
                mergeWith: existing,
                isDigNextPage: true,
                remainingCategoryIDs: [],
                runID: runID
            )
            guard self.activeRunID == runID else { return }
            if summary.pausedForBackground { return }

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
        cancelRunningTaskForReplacement(clearCheckpoint: true)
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
        if isInBackground {
            beginFreshBackgroundLease()
        }

        updateTask = Task { [weak self] in
            guard let self else { return }
            var updatedCount = 0
            var totalBooks = 0
            var totalDiscarded = 0
            defer { self.finishRunIfCurrent(runID) }

            for (offset, category) in categories.enumerated() {
                if Task.isCancelled || self.activeRunID != runID { break }
                let remainingIDs = Array(categories.dropFirst(offset + 1).map(\.id))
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
                    isDigNextPage: false,
                    remainingCategoryIDs: remainingIDs,
                    runID: runID
                )
                if let saved = summary.savedSnapshot, !saved.books.isEmpty {
                    updatedCount += 1
                    totalBooks += saved.books.count
                }
                totalDiscarded += summary.discardedCount
                if summary.pausedForBackground { return }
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

    func handleScenePhaseChanged(_ phase: ScenePhase, sources: [BookSource]) {
        switch phase {
        case .active:
            isInBackground = false
            endBackgroundLease()
            cancelScheduledBackgroundProcessing()
            resumeIfPausedForBackground(sources: sources)
        case .background:
            isInBackground = true
            backgroundEntryVerifiedCount = verifyPassed
            if isUpdating {
                beginFreshBackgroundLease()
                persistRollingCheckpointIfActive()
                scheduleBackgroundProcessingIfNeeded()
            } else if pendingCheckpoint != nil || store.loadCheckpoint() != nil {
                scheduleBackgroundProcessingIfNeeded()
            }
        default:
            break
        }
    }

    /// Invoked by iOS `BGProcessingTask` when the OS grants a background execution window.
    func handleBackgroundProcessingTask(
        sources: [BookSource],
        onCompleted: @escaping @MainActor (Bool) -> Void
    ) {
        isInBackground = true
        backgroundEntryVerifiedCount = verifyPassed
        loadCachedIndexIfNeeded()
        guard !isUpdating else {
            activeBackgroundTaskCompletion = onCompleted
            return
        }
        guard !sources.isEmpty, (pendingCheckpoint ?? store.loadCheckpoint()) != nil else {
            onCompleted(true)
            return
        }
        resumeIfPausedForBackground(
            sources: sources,
            triggeredByBackgroundTask: true,
            onBackgroundTaskFinished: onCompleted
        )
    }

    /// Called by iOS right before suspending the app after background grace time expires,
    /// synchronously flushing all verified books and saving the exact remaining queue (both Stage 1 & Stage 2).
    func pauseForBackgroundExpiration() {
        guard isUpdating, !isPausingForBackground else {
            finishBackgroundTaskCompletionIfNeeded(success: true)
            endBackgroundLease()
            return
        }
        isPausingForBackground = true

        // Flush every verified book & source health record to disk BEFORE saving checkpoint or releasing OS lease.
        activeFlushBeforePause?()

        let bgDelta = max(verifyPassed - backgroundEntryVerifiedCount, 0)
        if let checkpoint = buildCurrentCheckpoint(backgroundVerifiedDelta: bgDelta) {
            pendingCheckpoint = checkpoint
            try? store.saveCheckpoint(checkpoint)
            if checkpoint.needsRefetchCurrentCategory {
                noticeMessage = "后台更新已自动暂停，回到应用后将继续拉取并校验"
            } else if bgDelta > 0 {
                noticeMessage = "后台已续跑并保存 \(bgDelta) 本，暂停待续（剩余 \(checkpoint.remainingCandidates.count) 本）"
            } else {
                noticeMessage = "已切到后台并自动暂停（剩余 \(checkpoint.remainingCandidates.count) 本），回到应用后将自动续验"
            }
            scheduleBackgroundProcessingIfNeeded()
        }

        updateTask?.cancel()
        finishBackgroundTaskCompletionIfNeeded(success: true)
        endBackgroundLease()
    }

    func resumeIfPausedForBackground(
        sources: [BookSource],
        triggeredByBackgroundTask: Bool = false,
        onBackgroundTaskFinished: (@MainActor (Bool) -> Void)? = nil
    ) {
        loadCachedIndexIfNeeded()
        guard !isUpdating, !sources.isEmpty else {
            onBackgroundTaskFinished?(true)
            return
        }
        guard let checkpoint = pendingCheckpoint ?? store.loadCheckpoint() else {
            onBackgroundTaskFinished?(true)
            return
        }
        guard Date().timeIntervalSince(checkpoint.savedAt) < 24 * 3600 else {
            discardPendingCheckpoint()
            onBackgroundTaskFinished?(true)
            return
        }
        guard let category = RecommendationCategory.category(id: checkpoint.categoryID) else {
            discardPendingCheckpoint()
            onBackgroundTaskFinished?(true)
            return
        }

        pendingCheckpoint = nil
        store.clearCheckpoint()
        loadCachedSnapshot(for: category)
        if !triggeredByBackgroundTask {
            if checkpoint.needsRefetchCurrentCategory {
                noticeMessage = "已回到前台，自动继续更新「\(category.title)」…"
            } else if checkpoint.backgroundVerifiedCount > 0 {
                noticeMessage = "后台已续跑并保存 \(checkpoint.backgroundVerifiedCount) 本，正在继续校验「\(category.title)」剩余 \(checkpoint.remainingCandidates.count) 本…"
            } else {
                noticeMessage = "已回到前台，自动继续校验「\(category.title)」剩余 \(checkpoint.remainingCandidates.count) 本…"
            }
        }
        errorMessage = nil

        let runID = UUID()
        activeRunID = runID
        activeBackgroundTaskCompletion = onBackgroundTaskFinished
        isPausingForBackground = false
        isUpdatingAll = checkpoint.isUpdatingAll
        allCategoriesCompleted = checkpoint.allCategoriesCompleted
        allCategoriesTotal = checkpoint.allCategoriesTotal
        activeCategoryID = category.id
        activeFetchPage = checkpoint.page
        updatePhase = checkpoint.needsRefetchCurrentCategory ? .fetchingSources : .verifyingBooks
        progressCompleted = checkpoint.attemptedSourceCount
        progressTotal = max(checkpoint.attemptedSourceCount, sourceCount(for: category, in: sources))
        progressSucceeded = checkpoint.succeededSourceCount
        verifyProcessed = checkpoint.verifiedSoFar + checkpoint.discardedSoFar
        verifyTotal = max(checkpoint.totalCandidates, checkpoint.remainingCandidates.count)
        verifyPassed = checkpoint.verifiedSoFar
        verifyDiscarded = checkpoint.discardedSoFar
        verifyTrippedSources = 0
        if isInBackground && !triggeredByBackgroundTask {
            beginFreshBackgroundLease()
        }

        updateTask = Task { [weak self] in
            guard let self else { return }
            defer { self.finishRunIfCurrent(runID) }

            let existingSnap = self.snapshots[category.id]
            let resumedSummary: VerificationRunSummary
            if checkpoint.needsRefetchCurrentCategory || (checkpoint.remainingCandidates.isEmpty && !checkpoint.remainingCategoryIDs.isEmpty) {
                resumedSummary = await self.runCategoryPipeline(
                    category,
                    sources: sources,
                    page: checkpoint.page,
                    mergeWith: checkpoint.isDigNextPage ? existingSnap : nil,
                    isDigNextPage: checkpoint.isDigNextPage,
                    remainingCategoryIDs: checkpoint.remainingCategoryIDs,
                    runID: runID
                )
            } else {
                resumedSummary = await self.runVerificationStage(
                    category: category,
                    sources: sources,
                    page: checkpoint.page,
                    candidatesToVerify: checkpoint.remainingCandidates,
                    baseExisting: existingSnap,
                    isDigNextPage: checkpoint.isDigNextPage,
                    remainingCategoryIDs: checkpoint.remainingCategoryIDs,
                    attemptedSourceCount: checkpoint.attemptedSourceCount,
                    succeededSourceCount: checkpoint.succeededSourceCount,
                    totalCandidates: checkpoint.totalCandidates,
                    verifiedOffset: checkpoint.verifiedSoFar,
                    discardedOffset: checkpoint.discardedSoFar,
                    runID: runID
                )
            }
            guard self.activeRunID == runID else { return }
            if resumedSummary.pausedForBackground { return }

            if resumedSummary.wasCancelled {
                if let saved = resumedSummary.savedSnapshot, !saved.books.isEmpty {
                    self.noticeMessage = "已停止更新：保留 \(saved.books.count) 本确认可读书籍"
                } else {
                    self.noticeMessage = "已停止更新，保留上次推荐内容"
                }
                return
            }

            if checkpoint.isUpdatingAll && !checkpoint.remainingCategoryIDs.isEmpty {
                self.allCategoriesCompleted += 1
                var updatedCount = (resumedSummary.savedSnapshot?.books.isEmpty == false) ? 1 : 0
                var totalBooks = resumedSummary.savedSnapshot?.books.count ?? 0
                for (offset, nextID) in checkpoint.remainingCategoryIDs.enumerated() {
                    if Task.isCancelled || self.activeRunID != runID { break }
                    guard let nextCat = RecommendationCategory.category(id: nextID) else { continue }
                    let restIDs = Array(checkpoint.remainingCategoryIDs.dropFirst(offset + 1))
                    self.activeCategoryID = nextCat.id
                    self.updatePhase = .fetchingSources
                    self.progressCompleted = 0
                    self.progressTotal = self.sourceCount(for: nextCat, in: sources)
                    self.progressSucceeded = 0
                    self.resetVerificationCounters()

                    let nextSummary = await self.runCategoryPipeline(
                        nextCat,
                        sources: sources,
                        page: 1,
                        mergeWith: nil,
                        isDigNextPage: false,
                        remainingCategoryIDs: restIDs,
                        runID: runID
                    )
                    if let saved = nextSummary.savedSnapshot, !saved.books.isEmpty {
                        updatedCount += 1
                        totalBooks += saved.books.count
                    }
                    if nextSummary.pausedForBackground { return }
                    if nextSummary.wasCancelled || Task.isCancelled || self.activeRunID != runID { break }
                    self.allCategoriesCompleted += 1
                }
                guard self.activeRunID == runID else { return }
                if !Task.isCancelled, updatedCount > 0 {
                    if let marked = try? self.store.markFullUpdate(at: Date()) {
                        self.index = marked
                    }
                    self.noticeMessage = "全部分类续验完成：确认 \(totalBooks) 本可读书籍"
                }
                return
            }

            if let saved = resumedSummary.savedSnapshot, !saved.books.isEmpty {
                self.noticeMessage = "「\(category.title)」续验完成：共确认 \(saved.books.count) 本可读，舍弃 \(resumedSummary.discardedCount) 本无源"
            }
        }
    }

    func discardPendingCheckpoint() {
        pendingCheckpoint = nil
        store.clearCheckpoint()
        cancelScheduledBackgroundProcessing()
    }

    func cancelUpdate() {
        isPausingForBackground = false
        discardPendingCheckpoint()
        guard let task = updateTask else {
            isUpdatingAll = false
            activeCategoryID = nil
            updatePhase = .idle
            activeFetchContext = nil
            activeCheckpointContext = nil
            activeFlushBeforePause = nil
            finishBackgroundTaskCompletionIfNeeded(success: true)
            endBackgroundLease()
            return
        }
        task.cancel()
    }

    private func cancelRunningTaskForReplacement(clearCheckpoint: Bool) {
        isPausingForBackground = false
        if clearCheckpoint {
            discardPendingCheckpoint()
        }
        activeRunID = nil
        activeFetchContext = nil
        activeCheckpointContext = nil
        activeFlushBeforePause = nil
        updateTask?.cancel()
        updateTask = nil
        isUpdatingAll = false
        activeCategoryID = nil
        updatePhase = .idle
        finishBackgroundTaskCompletionIfNeeded(success: true)
        endBackgroundLease()
    }

    private func finishRunIfCurrent(_ runID: UUID) {
        guard activeRunID == runID else { return }
        activeRunID = nil
        isPausingForBackground = false
        activeFetchContext = nil
        activeCheckpointContext = nil
        activeFlushBeforePause = nil
        isUpdatingAll = false
        activeCategoryID = nil
        updatePhase = .idle
        updateTask = nil
        finishBackgroundTaskCompletionIfNeeded(success: true)
        endBackgroundLease()
    }

    private func finishBackgroundTaskCompletionIfNeeded(success: Bool) {
        if let completion = activeBackgroundTaskCompletion {
            activeBackgroundTaskCompletion = nil
            completion(success)
        }
    }

    private func buildCurrentCheckpoint(backgroundVerifiedDelta: Int) -> PendingVerificationCheckpoint? {
        if let ctx = activeCheckpointContext {
            let remaining = ctx.remainingOrder.compactMap { ctx.remainingByID[$0] }
            guard !remaining.isEmpty || !ctx.remainingCategoryIDs.isEmpty else { return nil }
            return PendingVerificationCheckpoint(
                categoryID: ctx.categoryID,
                page: ctx.page,
                isDigNextPage: ctx.isDigNextPage,
                remainingCategoryIDs: ctx.remainingCategoryIDs,
                isUpdatingAll: ctx.isUpdatingAll,
                allCategoriesCompleted: ctx.allCategoriesCompleted,
                allCategoriesTotal: ctx.allCategoriesTotal,
                remainingCandidates: remaining,
                attemptedSourceCount: ctx.attemptedSourceCount,
                succeededSourceCount: ctx.succeededSourceCount,
                totalCandidates: ctx.totalCandidates,
                verifiedSoFar: ctx.verifiedSoFar,
                discardedSoFar: ctx.discardedSoFar,
                needsRefetchCurrentCategory: false,
                backgroundVerifiedCount: backgroundVerifiedDelta,
                savedAt: Date()
            )
        }
        if let fetchCtx = activeFetchContext {
            return PendingVerificationCheckpoint(
                categoryID: fetchCtx.categoryID,
                page: fetchCtx.page,
                isDigNextPage: fetchCtx.isDigNextPage,
                remainingCategoryIDs: fetchCtx.remainingCategoryIDs,
                isUpdatingAll: fetchCtx.isUpdatingAll,
                allCategoriesCompleted: fetchCtx.allCategoriesCompleted,
                allCategoriesTotal: fetchCtx.allCategoriesTotal,
                remainingCandidates: [],
                attemptedSourceCount: 0,
                succeededSourceCount: 0,
                totalCandidates: 0,
                verifiedSoFar: 0,
                discardedSoFar: 0,
                needsRefetchCurrentCategory: true,
                backgroundVerifiedCount: backgroundVerifiedDelta,
                savedAt: Date()
            )
        }
        return nil
    }

    private func persistRollingCheckpointIfActive() {
        let bgDelta = max(verifyPassed - backgroundEntryVerifiedCount, 0)
        if let checkpoint = buildCurrentCheckpoint(backgroundVerifiedDelta: bgDelta) {
            try? store.saveCheckpoint(checkpoint)
        }
    }

    private func beginFreshBackgroundLease() {
        #if canImport(UIKit)
        endBackgroundLease()
        backgroundTaskID = UIApplication.shared.beginBackgroundTask(withName: "RecommendationVerification") { [weak self] in
            Task { @MainActor [weak self] in
                self?.pauseForBackgroundExpiration()
            }
        }
        #endif
    }

    private func endBackgroundLease() {
        #if canImport(UIKit)
        guard backgroundTaskID != .invalid else { return }
        let id = backgroundTaskID
        backgroundTaskID = .invalid
        UIApplication.shared.endBackgroundTask(id)
        #endif
    }

    private func scheduleBackgroundProcessingIfNeeded() {
        #if os(iOS) && canImport(BackgroundTasks)
        let request = BGProcessingTaskRequest(identifier: Self.backgroundProcessingTaskIdentifier)
        request.requiresNetworkConnectivity = true
        request.requiresExternalPower = false
        request.earliestBeginDate = Date(timeIntervalSinceNow: 60)
        try? BGTaskScheduler.shared.submit(request)
        #endif
    }

    private func cancelScheduledBackgroundProcessing() {
        #if os(iOS) && canImport(BackgroundTasks)
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: Self.backgroundProcessingTaskIdentifier)
        #endif
    }

    private func resetVerificationCounters() {
        verifyProcessed = 0
        verifyTotal = 0
        verifyPassed = 0
        verifyDiscarded = 0
        verifyTimedOut = 0
        verifyTrippedSources = 0
    }

    private func runCategoryPipeline(
        _ category: RecommendationCategory,
        sources: [BookSource],
        page: Int,
        mergeWith existing: RecommendationCategorySnapshot?,
        isDigNextPage: Bool,
        remainingCategoryIDs: [String],
        runID: UUID
    ) async -> VerificationRunSummary {
        let categoryID = category.id
        activeFetchContext = ActiveFetchContext(
            categoryID: categoryID,
            page: page,
            isDigNextPage: isDigNextPage,
            remainingCategoryIDs: remainingCategoryIDs,
            isUpdatingAll: isUpdatingAll,
            allCategoriesCompleted: allCategoriesCompleted,
            allCategoriesTotal: allCategoriesTotal
        )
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
            activeFetchContext = nil
            return VerificationRunSummary(
                savedSnapshot: nil,
                newlyVerifiedCount: 0,
                discardedCount: 0,
                rawCandidateCount: rawSnapshot.books.count,
                wasCancelled: true,
                pausedForBackground: isPausingForBackground
            )
        }
        guard !rawSnapshot.books.isEmpty else {
            activeFetchContext = nil
            return VerificationRunSummary(
                savedSnapshot: nil,
                newlyVerifiedCount: 0,
                discardedCount: 0,
                rawCandidateCount: 0,
                wasCancelled: false,
                pausedForBackground: false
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
                    incoming: overlapSnap,
                    preferIncomingPrimary: false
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
                    wasCancelled: false,
                    pausedForBackground: false
                )
            }
            return VerificationRunSummary(
                savedSnapshot: nil,
                newlyVerifiedCount: 0,
                discardedCount: 0,
                rawCandidateCount: rawSnapshot.books.count,
                wasCancelled: false,
                pausedForBackground: false
            )
        }

        return await runVerificationStage(
            category: category,
            sources: sources,
            page: page,
            candidatesToVerify: candidatesToVerify,
            baseExisting: baseExisting,
            isDigNextPage: isDigNextPage,
            remainingCategoryIDs: remainingCategoryIDs,
            attemptedSourceCount: rawSnapshot.attemptedSourceCount,
            succeededSourceCount: rawSnapshot.succeededSourceCount,
            totalCandidates: candidatesToVerify.count,
            verifiedOffset: 0,
            discardedOffset: 0,
            runID: runID
        )
    }

    private func runVerificationStage(
        category: RecommendationCategory,
        sources: [BookSource],
        page: Int,
        candidatesToVerify: [RecommendedBook],
        baseExisting: RecommendationCategorySnapshot?,
        isDigNextPage: Bool,
        remainingCategoryIDs: [String],
        attemptedSourceCount: Int,
        succeededSourceCount: Int,
        totalCandidates: Int,
        verifiedOffset: Int,
        discardedOffset: Int,
        runID: UUID
    ) async -> VerificationRunSummary {
        let categoryID = category.id
        updatePhase = .verifyingBooks
        verifyProcessed = verifiedOffset + discardedOffset
        verifyTotal = max(totalCandidates, verifiedOffset + discardedOffset + candidatesToVerify.count)
        verifyPassed = verifiedOffset
        verifyDiscarded = discardedOffset
        verifyTimedOut = 0
        verifyTrippedSources = 0

        activeFetchContext = nil
        activeCheckpointContext = ActiveCheckpointContext(
            categoryID: categoryID,
            page: page,
            isDigNextPage: isDigNextPage,
            remainingCategoryIDs: remainingCategoryIDs,
            isUpdatingAll: isUpdatingAll,
            allCategoriesCompleted: allCategoriesCompleted,
            allCategoriesTotal: allCategoriesTotal,
            attemptedSourceCount: attemptedSourceCount,
            succeededSourceCount: succeededSourceCount,
            totalCandidates: verifyTotal,
            verifiedSoFar: verifiedOffset,
            discardedSoFar: discardedOffset,
            remainingOrder: candidatesToVerify.map(\.id),
            remainingByID: Dictionary(candidatesToVerify.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        )

        let stream = verifier.verifyBooksStream(
            categoryID: categoryID,
            candidates: candidatesToVerify,
            sources: sources,
            resolvedOrigins: userState.resolvedOrigins,
            sourceHealth: userState.sourceHealth,
            completedSources: attemptedSourceCount,
            totalSources: max(progressTotal, attemptedSourceCount),
            succeededSources: succeededSourceCount
        )

        var verifiedBatch: [RecommendedBook] = []
        verifiedBatch.reserveCapacity(min(candidatesToVerify.count, 256))
        var discardedInBatch = 0
        var timedOutInBatch = 0
        var pendingResolvedOrigins: [String: ResolvedBookOrigin] = [:]
        var succeededSourcesDelta: [String: Int] = [:]
        var failedSourcesDelta: [String: Int] = [:]
        var lastUIFlush = Date.distantPast
        var lastDiskPersistAt = Date.distantPast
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
            for (url, count) in succeededSourcesDelta where !OfficialRankingPlatform.isVirtualSourceURL(url) {
                var health = updated.sourceHealth[url] ?? SourceHealthRecord()
                health.successes += count
                health.lastSucceededAt = now
                updated.sourceHealth[url] = health
            }
            for (url, count) in failedSourcesDelta where !OfficialRankingPlatform.isVirtualSourceURL(url) {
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
                attemptedSourceCount: attemptedSourceCount,
                succeededSourceCount: succeededSourceCount,
                currentPage: page,
                latestBatchBookIDs: Set(sortedVerified.map(\.id))
            )
            let targetSnapshot: RecommendationCategorySnapshot
            if let base = baseExisting {
                targetSnapshot = RecommendationAggregator.mergeSnapshots(
                    existing: base,
                    incoming: incomingSnap,
                    preferIncomingPrimary: true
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
                    lastDiskPersistAt = now
                }
                flushHealthAndOrigins()
            }
            lastUIFlush = now
            return targetSnapshot
        }

        activeFlushBeforePause = {
            if !verifiedBatch.isEmpty {
                _ = flushVerifiedSnapshot(persistToDisk: true)
            } else {
                flushHealthAndOrigins()
            }
        }
        defer { activeFlushBeforePause = nil }

        for await event in stream {
            if Task.isCancelled || activeRunID != runID { break }
            switch event {
            case .verified(let item):
                verifiedBatch.append(item.recommendedBook)
                activeCheckpointContext?.remainingByID.removeValue(forKey: item.recommendedBook.id)
                activeCheckpointContext?.verifiedSoFar = verifiedOffset + verifiedBatch.count

                if !item.usedCache {
                    if let resolvedBook = item.resolvedBook {
                        if item.isCompleteTOC && !item.chapters.isEmpty {
                            storeSessionResolved(
                                bookID: item.recommendedBook.id,
                                book: resolvedBook,
                                source: item.source,
                                chapters: item.chapters,
                                priority: item.recommendedBook.recommendCount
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
                let persistBatchThreshold = isInBackground ? 8 : 25
                let persistTimeThreshold: TimeInterval = isInBackground ? 3.0 : 12.0
                let shouldPersist = (verifiedBatch.count - lastDiskPersistCount >= persistBatchThreshold)
                    || (verifiedBatch.count > lastDiskPersistCount && now.timeIntervalSince(lastDiskPersistAt) >= persistTimeThreshold)
                let shouldFlushUI = verifiedBatch.count <= 5
                    || shouldPersist
                    || now.timeIntervalSince(lastUIFlush) >= 1.0
                if shouldFlushUI {
                    _ = flushVerifiedSnapshot(persistToDisk: shouldPersist)
                    if shouldPersist && isInBackground {
                        persistRollingCheckpointIfActive()
                    }
                }

            case .discarded(let bookID, let failedURLs, let timedOut):
                discardedInBatch += 1
                if timedOut { timedOutInBatch += 1 }
                activeCheckpointContext?.remainingByID.removeValue(forKey: bookID)
                activeCheckpointContext?.discardedSoFar = discardedOffset + discardedInBatch
                for url in failedURLs {
                    failedSourcesDelta[url, default: 0] += 1
                }

            case .progress(let progress):
                let now = Date()
                let isMilestone = progress.processedBooks == progress.totalCandidates
                    || progress.verifiedBooks <= 5
                    || now.timeIntervalSince(lastProgressFlush) >= 0.25
                if isMilestone, activeRunID == runID {
                    verifyProcessed = verifiedOffset + discardedOffset + progress.processedBooks
                    verifyTotal = max(totalCandidates, verifiedOffset + discardedOffset + progress.totalCandidates)
                    verifyPassed = verifiedOffset + progress.verifiedBooks
                    verifyDiscarded = discardedOffset + progress.discardedBooks
                    verifyTimedOut = progress.timedOutBooks
                    verifyTrippedSources = progress.trippedSources
                    lastProgressFlush = now
                }
            }
        }

        let paused = isPausingForBackground
        let cancelled = Task.isCancelled || activeRunID != runID
        let totalDiscarded = discardedOffset + discardedInBatch
        if activeRunID == runID {
            verifyDiscarded = totalDiscarded
            verifyTimedOut = timedOutInBatch
            verifyPassed = verifiedOffset + verifiedBatch.count
        }
        activeCheckpointContext = nil

        if !verifiedBatch.isEmpty {
            let finalSnap = flushVerifiedSnapshot(persistToDisk: true)
            return VerificationRunSummary(
                savedSnapshot: finalSnap,
                newlyVerifiedCount: verifiedBatch.count,
                discardedCount: totalDiscarded,
                rawCandidateCount: candidatesToVerify.count,
                wasCancelled: cancelled,
                pausedForBackground: paused
            )
        }

        if !paused {
            flushHealthAndOrigins()
        }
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
                    discardedCount: totalDiscarded,
                    rawCandidateCount: candidatesToVerify.count,
                    wasCancelled: false,
                    pausedForBackground: false
                )
            }
        }

        return VerificationRunSummary(
            savedSnapshot: baseExisting,
            newlyVerifiedCount: 0,
            discardedCount: totalDiscarded,
            rawCandidateCount: candidatesToVerify.count,
            wasCancelled: cancelled,
            pausedForBackground: paused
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

    func clearStaleSourceHealth() {
        loadCachedIndexIfNeeded()
        var updated = userState
        updated.sourceHealth.removeAll()
        // Drop cached origins pointing at removed login-gated or flaky hosts so they cleanly re-verify onto free sources.
        updated.resolvedOrigins = updated.resolvedOrigins.filter { _, origin in
            let url = origin.sourceURL.lowercased()
            return !url.contains("mulides-pyfq.ms.show") && !url.contains("xiifan.com")
        }
        persistUserState(updated)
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

    private func storeSessionResolved(
        bookID: String,
        book: Book,
        source: BookSource,
        chapters: [BookChapter],
        priority: Int
    ) {
        guard !chapters.isEmpty else { return }
        if let existing = sessionResolvedCache[bookID] {
            sessionResolvedCache[bookID] = CachedResolvedBook(
                book: book,
                source: source,
                chapters: chapters,
                priority: max(existing.priority, priority)
            )
            return
        }
        if sessionResolvedCache.count >= maxSessionResolvedCache {
            if let lowest = sessionResolvedCache.min(by: { $0.value.priority < $1.value.priority }),
               priority > lowest.value.priority {
                sessionResolvedCache.removeValue(forKey: lowest.key)
            } else {
                return
            }
        }
        sessionResolvedCache[bookID] = CachedResolvedBook(
            book: book,
            source: source,
            chapters: chapters,
            priority: priority
        )
    }

    /// True ONLY when the book's full chapter list is genuinely preloaded in memory for 0-second instant open.
    func hasCachedResolution(for book: RecommendedBook) -> Bool {
        if let cached = sessionResolvedCache[book.id], !cached.chapters.isEmpty {
            return true
        }
        return false
    }

    func recordResolvedBook(bookID: String, book: Book, source: BookSource, chapters: [BookChapter]) {
        guard !chapters.isEmpty else { return }
        loadCachedIndexIfNeeded()
        // User-opened books get pinned priority so they are never evicted by background verification.
        storeSessionResolved(bookID: bookID, book: book, source: source, chapters: chapters, priority: Int.max)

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
        guard !OfficialRankingPlatform.isVirtualSourceURL(sourceURL) else { return }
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
        let healthMap = userState.sourceHealth
        let now = Date()

        // Prefer a verified non-paginated primaryOrigin over an older paginated resolvedOrigin cache entry.
        let primaryIsHealthySinglePage: Bool = {
            guard !OfficialRankingPlatform.isVirtualSourceURL(book.primaryOrigin.sourceURL),
                  let primarySource = enabledByURL[book.primaryOrigin.sourceURL],
                  !RecommendationSourceVerifier.hasPaginatedTOC(primarySource) else { return false }
            return (healthMap[book.primaryOrigin.sourceURL]?.priorityScore(now: now) ?? 0) >= 0
        }()

        if primaryIsHealthySinglePage,
           let saved = userState.resolvedOrigins[book.id],
           saved.sourceURL != book.primaryOrigin.sourceURL,
           let savedSource = enabledByURL[saved.sourceURL],
           RecommendationSourceVerifier.hasPaginatedTOC(savedSource),
           let primarySource = enabledByURL[book.primaryOrigin.sourceURL],
           seenSourceURLs.insert(primarySource.bookSourceUrl).inserted {
            orderedCandidates.append((book.toSearchBook(using: book.primaryOrigin), primarySource))
        }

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

        let realOrigins = ([book.primaryOrigin] + book.candidateOrigins)
            .filter { !OfficialRankingPlatform.isVirtualSourceURL($0.sourceURL) }
            .sorted { lhs, rhs in
                let lPaginated = enabledByURL[lhs.sourceURL].map(RecommendationSourceVerifier.hasPaginatedTOC) ?? true
                let rPaginated = enabledByURL[rhs.sourceURL].map(RecommendationSourceVerifier.hasPaginatedTOC) ?? true
                if lPaginated != rPaginated { return !lPaginated }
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

        let placeholder = OfficialRankingPlatform.from(virtualSourceURL: book.primaryOrigin.sourceURL)?.virtualSource()
            ?? JinjiangRankingProvider.virtualSource()
        return .autoMatchFreeSource(
            searchBook: book.toSearchBook(using: book.primaryOrigin),
            placeholderSource: placeholder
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

    private static func makeSourceSignature(for sources: [BookSource]) -> String {
        let enabledExploreCount = sources.reduce(into: 0) { count, source in
            if source.enabled && source.enabledExplore { count += 1 }
        }
        return "\(sources.count)-\(enabledExploreCount)-\(sources.first?.id ?? "")-\(sources.last?.id ?? "")"
    }

    private func scheduleSourceCountRefreshIfNeeded(for sources: [BookSource]) {
        guard !sources.isEmpty else { return }
        let signature = Self.makeSourceSignature(for: sources)
        guard signature != cachedSourceSignature, signature != pendingSourceSignature else { return }
        // Tiny source lists (e.g. unit tests or minimal setups) compute in <1ms synchronously;
        // large libraries (e.g. 285 bundled sources) always compute off the main thread.
        if sources.count <= 20 {
            let summary = RecommendationTaxonomy.sourceSummary(from: sources)
            cachedSourceSignature = signature
            pendingSourceSignature = ""
            cachedSourceCounts = summary.counts
            cachedPaginatedSourceCounts = summary.paginatedCounts
            hasSourceCountsReady = true
            return
        }
        pendingSourceSignature = signature
        let snapshotSources = sources
        sourceCountRefreshTask?.cancel()
        sourceCountRefreshTask = Task { [weak self] in
            let summary = await Task.detached(priority: .userInitiated) {
                RecommendationTaxonomy.sourceSummary(from: snapshotSources)
            }.value
            guard !Task.isCancelled, let self, self.pendingSourceSignature == signature else { return }
            self.cachedSourceSignature = signature
            self.pendingSourceSignature = ""
            self.cachedSourceCounts = summary.counts
            self.cachedPaginatedSourceCounts = summary.paginatedCounts
            self.hasSourceCountsReady = true
        }
    }
}
