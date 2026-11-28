import Foundation
import SwiftUI
#if SWIFT_PACKAGE
import LegadoCore
#endif

@MainActor
final class RecommendationViewModel: ObservableObject {
    @Published private(set) var index: RecommendationIndex = .init()
    @Published private(set) var snapshots: [String: RecommendationCategorySnapshot] = [:]
    @Published private(set) var activeCategoryID: String?
    @Published private(set) var isUpdatingAll = false
    @Published private(set) var progressCompleted = 0
    @Published private(set) var progressTotal = 0
    @Published private(set) var progressSucceeded = 0
    @Published private(set) var allCategoriesCompleted = 0
    @Published private(set) var allCategoriesTotal = 0
    @Published var noticeMessage: String?
    @Published var errorMessage: String?

    private let store: RecommendationSnapshotStore
    private let aggregator: RecommendationAggregator
    private var updateTask: Task<Void, Never>?
    private var hasLoadedIndex = false
    private var cachedSourceSignature = ""
    private var cachedSourceCounts: [String: Int] = [:]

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
        RecommendationViewModel(store: .live(), aggregator: .init())
    }

    deinit {
        updateTask?.cancel()
    }

    /// Reads cached recommendation index from disk only. Never triggers network requests.
    func loadCachedIndexIfNeeded() {
        guard !hasLoadedIndex else { return }
        hasLoadedIndex = true
        index = store.loadIndex()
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

    func updateCategory(_ category: RecommendationCategory, sources: [BookSource]) {
        cancelUpdate()
        loadCachedSnapshot(for: category)
        noticeMessage = nil
        errorMessage = nil
        activeCategoryID = category.id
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
            let snapshot = await aggregator.fetchCategory(category, sources: sources, onProgress: reportProgress)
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

    func updateAllCategories(sources: [BookSource]) {
        cancelUpdate()
        loadCachedIndexIfNeeded()
        noticeMessage = nil
        errorMessage = nil
        let categories = RecommendationCategory.allCategories
        isUpdatingAll = true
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

    func resolveOpeningTarget(
        for book: RecommendedBook,
        in sources: [BookSource]
    ) -> (searchBook: SearchBook, source: BookSource)? {
        let enabledByURL = Dictionary(
            sources.filter(\.enabled).map { ($0.bookSourceUrl, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let orderedOrigins = [book.primaryOrigin] + book.candidateOrigins.filter {
            $0.sourceURL != book.primaryOrigin.sourceURL
        }
        for origin in orderedOrigins {
            if let source = enabledByURL[origin.sourceURL] {
                return (book.toSearchBook(using: origin), source)
            }
        }
        return nil
    }

    private func refreshSourceCountCacheIfNeeded(for sources: [BookSource]) {
        let signature = "\(sources.count)-\(sources.filter { $0.enabled && $0.enabledExplore }.count)-\(sources.first?.id ?? "")-\(sources.last?.id ?? "")"
        guard signature != cachedSourceSignature else { return }
        cachedSourceSignature = signature
        cachedSourceCounts = RecommendationTaxonomy.sourceCounts(from: sources)
    }
}
