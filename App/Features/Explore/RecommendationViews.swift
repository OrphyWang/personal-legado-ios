import SwiftUI
#if SWIFT_PACKAGE
import LegadoCore
#endif

struct RecommendationHomeSection: View {
    var onSelectCategory: (RecommendationCategory) -> Void = { _ in }
    @EnvironmentObject private var sourceLibrary: SourceLibraryModel
    @EnvironmentObject private var recommendations: RecommendationViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            controlCard
            if recommendations.isUpdating {
                progressCard
            } else if let checkpoint = recommendations.pendingCheckpoint,
                      let cat = RecommendationCategory.category(id: checkpoint.categoryID) {
                pausedCheckpointBanner(category: cat, checkpoint: checkpoint)
            }
            if let notice = recommendations.noticeMessage {
                statusBanner(text: notice, isError: false) {
                    recommendations.noticeMessage = nil
                }
            }
            if let error = recommendations.errorMessage {
                statusBanner(text: error, isError: true) {
                    recommendations.errorMessage = nil
                }
            }

            ForEach(RecommendationSection.allCases) { section in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Capsule()
                            .fill(ReadingTheme.ink)
                            .frame(width: 4, height: 16)
                            .accessibilityHidden(true)
                        Text(section.title)
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                    }
                    .padding(.horizontal, 2)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(RecommendationCategory.categories(in: section)) { category in
                            let sourceCount = recommendations.sourceCount(for: category, in: sourceLibrary.sources)
                            let isUpdatingThis = recommendations.activeCategoryID == category.id
                            ZStack(alignment: .topTrailing) {
                                Button {
                                    onSelectCategory(category)
                                } label: {
                                    RecommendationCategoryCard(
                                        category: category,
                                        meta: recommendations.meta(for: category),
                                        availableSourceCount: sourceCount,
                                        hasSourceCountsReady: recommendations.hasSourceCountsReady,
                                        isUpdatingThis: isUpdatingThis
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("recommend.category.\(category.id)")

                                Button {
                                    if isUpdatingThis {
                                        recommendations.cancelUpdate()
                                    } else {
                                        recommendations.updateCategory(category, sources: sourceLibrary.sources)
                                    }
                                } label: {
                                    Image(systemName: isUpdatingThis ? "stop.fill" : "arrow.clockwise")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(isUpdatingThis ? .white : ReadingTheme.ink.opacity(0.75))
                                        .frame(width: 26, height: 26)
                                        .background(
                                            isUpdatingThis ? Color.red.opacity(0.88) : ReadingTheme.groupedCanvas,
                                            in: Circle()
                                        )
                                }
                                .buttonStyle(.plain)
                                .disabled(!isUpdatingThis && (recommendations.isUpdating || (recommendations.hasSourceCountsReady && sourceCount == 0 && OfficialRankingPlatform.supportedPlatforms(for: category).isEmpty)))
                                .opacity((!isUpdatingThis && (recommendations.isUpdating || (recommendations.hasSourceCountsReady && sourceCount == 0 && OfficialRankingPlatform.supportedPlatforms(for: category).isEmpty))) ? 0.35 : 1)
                                .padding(9)
                                .accessibilityLabel(isUpdatingThis ? "停止更新\(category.title)" : "更新\(category.title)")
                                .accessibilityIdentifier(isUpdatingThis ? "recommend.stopCard.\(category.id)" : "recommend.updateCard.\(category.id)")
                            }
                        }
                    }
                }
            }
        }
        .task {
            await recommendations.prewarmAsync(sources: sourceLibrary.sources)
        }
    }

    private var controlCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("全源聚合推荐")
                    .font(.headline)
                    .foregroundStyle(ReadingTheme.ink)
                if let latest = recommendations.index.latestUpdateAt {
                    Text("上次更新：\(Self.shortDateString(latest)) · 已缓存 \(recommendations.index.totalCachedBooks) 本")
                        .font(.caption)
                        .foregroundStyle(ReadingTheme.ink.opacity(0.6))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                } else {
                    Text("仅手动点击更新，平时秒开本地缓存")
                        .font(.caption)
                        .foregroundStyle(ReadingTheme.ink.opacity(0.6))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if recommendations.isUpdating {
                Button {
                    recommendations.cancelUpdate()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "stop.fill")
                            .font(.caption.weight(.semibold))
                        Text("停止")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color.red.opacity(0.88), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("recommend.stopUpdate")
            } else {
                Button {
                    recommendations.updateAllCategories(sources: sourceLibrary.sources)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.clockwise")
                            .font(.caption.weight(.semibold))
                        Text("更新全部")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(ReadingTheme.onAccent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(ReadingTheme.accentFill, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(sourceLibrary.sources.isEmpty)
                .accessibilityIdentifier("recommend.updateAll")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(ReadingTheme.groupedCanvas)
        }
    }

    private var progressCard: some View {
        let isVerifying = recommendations.updatePhase == .verifyingBooks
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                if let activeID = recommendations.activeCategoryID,
                   let cat = RecommendationCategory.category(id: activeID) {
                    let phaseLabel = isVerifying ? "校验有效源" : (recommendations.activeFetchPage > 1 ? "挖掘第 \(recommendations.activeFetchPage) 页" : "拉取书单")
                    if recommendations.isUpdatingAll {
                        Text("\(phaseLabel)：\(cat.title)（\(recommendations.allCategoriesCompleted + 1)/\(max(recommendations.allCategoriesTotal, 1)) 类）")
                            .font(.footnote.weight(.medium))
                    } else {
                        Text("\(phaseLabel)：\(cat.title)")
                            .font(.footnote.weight(.medium))
                    }
                } else {
                    Text("正在拉取推荐…")
                        .font(.footnote.weight(.medium))
                }
                Spacer()
                if isVerifying {
                    Text("\(recommendations.verifyProcessed)/\(max(recommendations.verifyTotal, 1)) 本")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(recommendations.progressCompleted)/\(max(recommendations.progressTotal, 1)) 源")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            if isVerifying {
                ProgressView(
                    value: Double(min(recommendations.verifyProcessed, max(recommendations.verifyTotal, 1))),
                    total: Double(max(recommendations.verifyTotal, 1))
                )
                .tint(Color.green)
                let timeoutNote = recommendations.verifyTimedOut > 0 ? "（含超时 \(recommendations.verifyTimedOut)）" : ""
                let trippedNote = recommendations.verifyTrippedSources > 0 ? " · 熔断 \(recommendations.verifyTrippedSources) 源" : ""
                Text("已确认 \(recommendations.verifyPassed) 本可读 · 舍弃 \(recommendations.verifyDiscarded) 本\(timeoutNote)\(trippedNote)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                ProgressView(
                    value: Double(min(recommendations.progressCompleted, max(recommendations.progressTotal, 1))),
                    total: Double(max(recommendations.progressTotal, 1))
                )
                .tint(ReadingTheme.accentFill)
                Text("已命中 \(recommendations.progressSucceeded) 个书源，拉取完成后将并发校验可用目录")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ReadingTheme.surface)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        }
    }

    private func pausedCheckpointBanner(category: RecommendationCategory, checkpoint: PendingVerificationCheckpoint) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "pause.circle.fill")
                .foregroundStyle(Color.orange)
                .font(.body)
            VStack(alignment: .leading, spacing: 2) {
                Text(checkpoint.needsRefetchCurrentCategory
                     ? "「\(category.title)」后台暂停（待续拉书单）"
                     : "「\(category.title)」后台暂停（剩余 \(checkpoint.remainingCandidates.count) 本）")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ReadingTheme.ink)
                Text(checkpoint.needsRefetchCurrentCategory
                     ? "已保留队列位置，点击可立即继续拉取并校验"
                     : "已确认 \(checkpoint.verifiedSoFar) 本可读，点击可立即继续校验")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("继续") {
                recommendations.resumeIfPausedForBackground(sources: sourceLibrary.sources)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(ReadingTheme.onAccent)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(ReadingTheme.accentFill, in: Capsule())
            .buttonStyle(.plain)
            .accessibilityIdentifier("recommend.resumeCheckpoint")
            Button {
                recommendations.discardPendingCheckpoint()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(4)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(ReadingTheme.surface)
        }
    }

    private func statusBanner(text: String, isError: Bool, dismiss: @escaping () -> Void) -> some View {
        HStack(spacing: 8) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? Color.orange : Color.green)
                .font(.footnote)
            Text(text)
                .font(.caption)
                .foregroundStyle(ReadingTheme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(4)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(ReadingTheme.surface)
        }
    }

    private static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter
    }()

    static func shortDateString(_ date: Date) -> String {
        shortDateFormatter.string(from: date)
    }
}

private struct RecommendationCategoryCard: View {
    let category: RecommendationCategory
    let meta: RecommendationCategoryMeta?
    let availableSourceCount: Int
    var hasSourceCountsReady = true
    let isUpdatingThis: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: category.systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ReadingTheme.ink)
                    .frame(width: 32, height: 32)
                    .background(ReadingTheme.groupedCanvas, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ReadingTheme.ink)
                        .lineLimit(1)
                    let badgeSummary = OfficialRankingPlatform.cardBadgeSummary(for: category)
                    let countSubtitle: String = if category.id == RecommendationCategory.poGB.id {
                        availableSourceCount > 0 ? "PO/GB专榜 · \(availableSourceCount) 源" : "PO/GB专榜"
                    } else if let badgeSummary {
                        category.id == RecommendationCategory.danmei.id
                            ? "\(badgeSummary) · 含BL补充"
                            : "\(badgeSummary) · 实时新榜"
                    } else if !hasSourceCountsReady && availableSourceCount == 0 {
                        "多源聚合"
                    } else {
                        "\(availableSourceCount) 源支持"
                    }
                    Text(countSubtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.trailing, 28)

            if let meta, meta.bookCount > 0 {
                let pageTag = meta.currentPage > 1 ? " · 第\(meta.currentPage)页" : ""
                Text("可读 \(meta.bookCount) 本\(pageTag) · \(RecommendationHomeSection.shortDateString(meta.updatedAt))")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(ReadingTheme.ink.opacity(0.7))
                    .lineLimit(1)
                if !meta.previewTitles.isEmpty {
                    Text(meta.previewTitles.joined(separator: " / "))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            } else {
                Text(category.subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text("未更新 · 点进查看")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ReadingTheme.surface)
                .shadow(color: .black.opacity(0.035), radius: 10, y: 5)
        }
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct RecommendationCategoryDetailView: View {
    private struct FeedInputSignature: Equatable {
        let snapshotUpdatedAt: Date?
        let snapshotCount: Int
        let snapshotPage: Int
        let dismissedCount: Int
        let seenCount: Int
        let resolvedCount: Int
        let hideShelfBooks: Bool
        let shelfCount: Int
        let statusFilter: RecommendationStatusFilter
        let wordCountFilter: RecommendationWordCountFilter
        let onlyMultiSource: Bool
        let onlyNewBatch: Bool
        let selectedPlatform: OfficialRankingPlatform?
        let query: String
        let sortMode: RecommendationSortMode
        let shuffleSeed: UInt64
    }

    let category: RecommendationCategory
    @EnvironmentObject private var sourceLibrary: SourceLibraryModel
    @EnvironmentObject private var bookLibrary: BookLibraryModel
    @EnvironmentObject private var recommendations: RecommendationViewModel
    @State private var statusFilter: RecommendationStatusFilter = .all
    @State private var wordCountFilter: RecommendationWordCountFilter = .all
    @State private var onlyMultiSource = false
    @State private var onlyNewBatch = false
    @State private var selectedPlatform: OfficialRankingPlatform? = nil
    @State private var sortMode: RecommendationSortMode = .hot
    @State private var shuffleSeed: UInt64 = 1
    @State private var filterText = ""
    @State private var showsDismissedManager = false
    @State private var selectedBook: RecommendedBook?
    @State private var cachedShelfSignature = ""
    @State private var cachedAffinity: RecommendationAffinityProfile = .empty
    @State private var cachedFeed: RecommendationFeedResult = .empty
    @State private var lastEvaluatedSignature: FeedInputSignature?

    private var snapshot: RecommendationCategorySnapshot? {
        recommendations.snapshot(for: category)
    }

    private var isUpdatingThis: Bool {
        recommendations.activeCategoryID == category.id
    }

    private var availableSourcesCount: Int {
        recommendations.sourceCount(for: category, in: sourceLibrary.sources)
    }

    private var canUpdateCategory: Bool {
        if category.id == RecommendationCategory.poGB.id {
            return availableSourcesCount > 0
        }
        return !OfficialRankingPlatform.supportedPlatforms(for: category).isEmpty || availableSourcesCount > 0
    }

    private var feedSignature: FeedInputSignature {
        FeedInputSignature(
            snapshotUpdatedAt: snapshot?.updatedAt,
            snapshotCount: snapshot?.books.count ?? 0,
            snapshotPage: snapshot?.currentPage ?? 1,
            dismissedCount: recommendations.userState.dismissedBooks.count,
            seenCount: recommendations.userState.seenBookIDs.count,
            resolvedCount: recommendations.userState.resolvedOrigins.count,
            hideShelfBooks: recommendations.userState.hideShelfBooks,
            shelfCount: bookLibrary.books.count,
            statusFilter: statusFilter,
            wordCountFilter: wordCountFilter,
            onlyMultiSource: onlyMultiSource,
            onlyNewBatch: onlyNewBatch,
            selectedPlatform: selectedPlatform,
            query: filterText,
            sortMode: sortMode,
            shuffleSeed: shuffleSeed
        )
    }

    private func recomputeFeedIfNeeded(force: Bool = false) {
        let sig = feedSignature
        if !force, lastEvaluatedSignature == sig { return }
        lastEvaluatedSignature = sig

        let shelfSig = "\(bookLibrary.books.count)-\(bookLibrary.books.first?.bookUrl ?? "")-\(bookLibrary.books.last?.bookUrl ?? "")"
        if shelfSig != cachedShelfSignature {
            cachedShelfSignature = shelfSig
            cachedAffinity = RecommendationAffinityProfile.build(from: bookLibrary.books)
        }

        let snap = snapshot
        cachedFeed = RecommendationFeedEngine.evaluate(
            books: snap?.books ?? [],
            newlyDiscoveredIDs: snap?.latestBatchBookIDs ?? [],
            userState: recommendations.userState,
            affinity: cachedAffinity,
            statusFilter: statusFilter,
            wordCountFilter: wordCountFilter,
            onlyMultiSource: onlyMultiSource,
            onlyNewBatch: onlyNewBatch,
            platformFilter: selectedPlatform,
            query: filterText,
            sortMode: sortMode,
            shuffleSeed: shuffleSeed
        )
    }

    var body: some View {
        let result = cachedFeed
        let firstItemID = result.items.first?.id
        List {
            Section {
                summaryBar(result: result)
                    .padding(.top, 10)
                    .padding(.bottom, 10)

                if isUpdatingThis {
                    detailProgressCard
                        .padding(.bottom, 10)
                }

                if let dismissed = recommendations.lastDismissedRecord {
                    undoDismissBanner(record: dismissed)
                        .padding(.bottom, 8)
                }

                if let notice = recommendations.noticeMessage {
                    inlineBanner(text: notice, isError: false) {
                        recommendations.noticeMessage = nil
                    }
                    .padding(.bottom, 8)
                }

                if let error = recommendations.errorMessage {
                    inlineBanner(text: error, isError: true) {
                        recommendations.errorMessage = nil
                    }
                    .padding(.bottom, 8)
                }

                if let snap = snapshot, !snap.books.isEmpty {
                    filterAndSortBar(result: result)
                        .padding(.bottom, 8)
                    if snap.books.count > 8 {
                        localSearchBar
                            .padding(.bottom, 6)
                    }
                }
            }
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            .listRowBackground(ReadingTheme.canvas)

            if let snap = snapshot, !snap.books.isEmpty {
                if result.items.isEmpty {
                    emptyFilteredPrompt(result: result)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        .listRowBackground(ReadingTheme.canvas)
                } else {
                    ForEach(result.items) { item in
                        let isFirst = item.id == firstItemID
                        HStack(alignment: .top, spacing: 6) {
                            Button {
                                selectedBook = item.book
                            } label: {
                                RecommendationBookRow(
                                    item: item,
                                    isCachedFastOpen: recommendations.hasCachedResolution(for: item.book),
                                    preferFemaleBadgeOrder: category.section == .femaleAndRomance
                                )
                                .equatable()
                            }
                            .buttonStyle(.plain)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityIdentifier(isFirst ? "recommend.book.0" : "recommend.book.\(item.id)")

                            VStack(spacing: 12) {
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        recommendations.dismissBook(item.book)
                                    }
                                } label: {
                                    Image(systemName: "eye.slash")
                                        .font(.system(size: 13))
                                        .foregroundStyle(.secondary.opacity(0.75))
                                        .frame(width: 28, height: 28)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("不感兴趣：\(item.displayTitle)")
                                .accessibilityIdentifier(isFirst ? "recommend.dismiss.0" : "recommend.dismiss.\(item.id)")
                            }
                            .padding(.top, 16)
                        }
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(ReadingTheme.separator).frame(height: 0.5)
                                .padding(.leading, 67)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        .listRowBackground(ReadingTheme.canvas)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    recommendations.dismissBook(item.book)
                                }
                            } label: {
                                Label("不感兴趣", systemImage: "eye.slash")
                            }
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    recommendations.dismissBook(item.book)
                                }
                            } label: {
                                Label("不感兴趣（永久隐藏）", systemImage: "eye.slash")
                            }
                            Button {
                                recommendations.markBooksAsSeen([item.book])
                            } label: {
                                Label("标记已浏览（沉底降权）", systemImage: "checkmark.circle")
                            }
                        }
                    }
                }
            } else if !isUpdatingThis {
                emptyPrompt
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                    .listRowBackground(ReadingTheme.canvas)
            }
        }
        .listStyle(.plain)
        .readingScrollContentBackgroundHidden()
        .background(ReadingTheme.canvas)
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
        .readingNavigationDestination(isPresented: Binding(
            get: { selectedBook != nil },
            set: { if !$0 { selectedBook = nil } }
        )) {
            if let selectedBook {
                recommendationDestination(for: selectedBook)
            }
        }
        .onAppear {
            recommendations.loadCachedSnapshot(for: category)
            recomputeFeedIfNeeded()
        }
        .task(id: feedSignature) {
            recomputeFeedIfNeeded()
        }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if isUpdatingThis {
                    Button {
                        recommendations.cancelUpdate()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "stop.fill")
                                .font(.caption2)
                            Text("停止")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundStyle(.red)
                    }
                    .accessibilityIdentifier("recommend.stopCategory")
                } else {
                    Button {
                        onlyNewBatch = false
                        recommendations.updateCategory(category, sources: sourceLibrary.sources)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise")
                                .font(.caption.weight(.semibold))
                            Text("更新")
                                .font(.subheadline.weight(.medium))
                        }
                    }
                    .disabled(!canUpdateCategory || recommendations.isUpdating)
                    .accessibilityLabel("更新\(category.title)")
                    .accessibilityIdentifier("recommend.updateCategory")

                    Menu {
                        if let snap = snapshot, !snap.books.isEmpty {
                            Button {
                                onlyNewBatch = false
                                recommendations.digNextPage(for: category, sources: sourceLibrary.sources)
                            } label: {
                                Label(
                                    "挖下一页新书（第 \(snap.currentPage + 1) 页）",
                                    systemImage: "arrow.down.circle"
                                )
                            }
                            .disabled(!canUpdateCategory || recommendations.isUpdating)
                        }

                        Button {
                            onlyNewBatch = false
                            recommendations.updateCategory(category, sources: sourceLibrary.sources)
                        } label: {
                            Label(
                                snapshot == nil ? "更新本类（第 1 页）" : "重新更新本类（第 1 页）",
                                systemImage: "arrow.clockwise"
                            )
                        }
                        .disabled(!canUpdateCategory || recommendations.isUpdating)

                        if !result.items.isEmpty {
                            Divider()
                            Button {
                                let batch = Array(result.items.prefix(20).map(\.book))
                                recommendations.markBooksAsSeen(batch)
                            } label: {
                                Label("标记当前前 20 本已看过（沉底）", systemImage: "checkmark.circle")
                            }
                        }

                        if !recommendations.userState.seenBookIDs.isEmpty {
                            Button {
                                recommendations.clearSeenHistory()
                            } label: {
                                Label(
                                    "清空已浏览记录（\(recommendations.userState.seenBookIDs.count) 本）",
                                    systemImage: "arrow.uturn.backward"
                                )
                            }
                        }

                        Divider()
                        Button {
                            showsDismissedManager = true
                        } label: {
                            Label(
                                "管理已屏蔽书籍（\(recommendations.userState.dismissedBooks.count) 本）",
                                systemImage: "eye.slash"
                            )
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.body.weight(.medium))
                    }
                    .accessibilityLabel("更多推荐操作")
                    .accessibilityIdentifier("recommend.moreMenu")
                }
            }
        }
        .sheet(isPresented: $showsDismissedManager) {
            DismissedBooksManagementSheet()
                .environmentObject(recommendations)
        }
        .task {
            recommendations.loadCachedSnapshot(for: category)
            if bookLibrary.books.isEmpty {
                await bookLibrary.load()
            }
        }
    }

    private func summaryBar(result: RecommendationFeedResult) -> some View {
        HStack(spacing: 10) {
            if let snap = snapshot {
                VStack(alignment: .leading, spacing: 3) {
                    Text("上次更新：\(RecommendationHomeSection.shortDateString(snap.updatedAt)) · 已挖第 \(snap.currentPage) 页")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ReadingTheme.ink.opacity(0.78))
                        .lineLimit(1)
                    if result.hiddenShelfCount > 0 || result.hiddenDismissedCount > 0 {
                        Text("已确认可读 \(snap.books.count) 本 · \(snap.succeededSourceCount)/\(snap.attemptedSourceCount) 源 · 已过滤书架 \(result.hiddenShelfCount) / 屏蔽 \(result.hiddenDismissedCount)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } else {
                        Text("已确认可读 \(snap.books.count) 本 · 来自 \(snap.succeededSourceCount)/\(snap.attemptedSourceCount) 个书源")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if !isUpdatingThis {
                    Button {
                        onlyNewBatch = false
                        recommendations.digNextPage(for: category, sources: sourceLibrary.sources)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.caption)
                            Text("挖第\(snap.currentPage + 1)页")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(ReadingTheme.onAccent)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(ReadingTheme.accentFill, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canUpdateCategory || recommendations.isUpdating)
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityIdentifier("recommend.digNextPage")
                }
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    Text("尚未拉取「\(category.title)」推荐")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ReadingTheme.ink.opacity(0.75))
                    if category.id == RecommendationCategory.poGB.id {
                        Text("从 PO/御书屋等 \(availableSourcesCount) 个精选书源严格筛选 GB / 女攻 / 第四爱作品")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } else {
                        let summary = OfficialRankingPlatform.cardBadgeSummary(for: category) ?? "主流官方榜单"
                        Text("实时拉取 \(summary) 近半年~一年新榜，并从 \(sourceLibrary.sources.count) 个优选免费源匹配可读目录")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(ReadingTheme.groupedCanvas, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var detailProgressCard: some View {
        let isVerifying = recommendations.updatePhase == .verifyingBooks
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                if isVerifying {
                    Text("正在校验有效书源（边验边显）")
                        .font(.footnote.weight(.medium))
                } else if recommendations.activeFetchPage > 1 {
                    Text("正在挖掘「\(category.title)」第 \(recommendations.activeFetchPage) 页书单…")
                        .font(.footnote.weight(.medium))
                } else {
                    Text("正在拉取「\(category.title)」书单…")
                        .font(.footnote.weight(.medium))
                }
                Spacer()
                if isVerifying {
                    Text("\(recommendations.verifyProcessed)/\(max(recommendations.verifyTotal, 1)) 本")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(recommendations.progressCompleted)/\(max(recommendations.progressTotal, 1)) 源")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Button {
                    recommendations.cancelUpdate()
                } label: {
                    Text("停止")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.88), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("recommend.stopCategoryInline")
            }

            if isVerifying {
                ProgressView(
                    value: Double(min(recommendations.verifyProcessed, max(recommendations.verifyTotal, 1))),
                    total: Double(max(recommendations.verifyTotal, 1))
                )
                .tint(Color.green)
                HStack(spacing: 6) {
                    Text("已确认 \(recommendations.verifyPassed) 本可读")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.green)
                    let timeoutDetail = recommendations.verifyTimedOut > 0 ? "（超时 \(recommendations.verifyTimedOut)）" : ""
                    Text("· 舍弃 \(recommendations.verifyDiscarded) 本\(timeoutDetail)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    if recommendations.verifyTrippedSources > 0 {
                        Text("· 熔断 \(recommendations.verifyTrippedSources) 源")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                    Spacer(minLength: 0)
                }
                Text("持续自动校验中，已确认书籍实时入榜，随时停止将完整保留当前结果")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            } else {
                ProgressView(
                    value: Double(min(recommendations.progressCompleted, max(recommendations.progressTotal, 1))),
                    total: Double(max(recommendations.progressTotal, 1))
                )
                .tint(ReadingTheme.accentFill)
                Text("已命中 \(recommendations.progressSucceeded) 个书源，即将并发校验可用目录（无源内容自动舍弃）")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(ReadingTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func undoDismissBanner(record: DismissedBookRecord) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "eye.slash.fill")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("已屏蔽《\(record.name)》")
                .font(.caption)
                .foregroundStyle(ReadingTheme.ink)
                .lineLimit(1)
            Spacer()
            Button("撤销") {
                withAnimation(.easeInOut(duration: 0.2)) {
                    recommendations.undoLastDismiss()
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(ReadingTheme.accent)
            .accessibilityIdentifier("recommend.undoDismiss")
            Button {
                recommendations.lastDismissedRecord = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(4)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(ReadingTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func inlineBanner(text: String, isError: Bool, dismiss: @escaping () -> Void) -> some View {
        HStack(spacing: 8) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? Color.orange : Color.green)
                .font(.footnote)
            Text(text)
                .font(.caption)
                .foregroundStyle(ReadingTheme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(4)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(ReadingTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func filterAndSortBar(result: RecommendationFeedResult) -> some View {
        let activePlatforms = OfficialRankingPlatform.displayOrder(for: category).filter { result.count(for: $0) > 0 }
        return VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    statusChip(title: "全部 (\(result.visiblePoolCount))", target: .all, id: "recommend.filter.all")
                    ForEach(activePlatforms) { platform in
                        let count = result.count(for: platform)
                        let isSelected = selectedPlatform == platform
                        let tint = Self.platformAccentColor(for: platform)
                        Button {
                            selectedPlatform = isSelected ? nil : platform
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: Self.platformSymbolName(for: platform))
                                    .font(.caption2)
                                Text("\(platform.badgeTitle) (\(count))")
                                    .font(.caption.weight(.medium))
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(
                                isSelected ? tint.opacity(0.18) : ReadingTheme.groupedCanvas,
                                in: Capsule()
                            )
                            .foregroundStyle(isSelected ? tint : ReadingTheme.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier(platform.accessibilityFilterID)
                    }
                    statusChip(title: "连载 (\(result.serializingCount))", target: .serializing, id: "recommend.filter.serializing")
                    statusChip(title: "完本 (\(result.completedCount))", target: .completed, id: "recommend.filter.completed")

                    Menu {
                        ForEach(RecommendationWordCountFilter.allCases, id: \.self) { option in
                            Button {
                                wordCountFilter = option
                            } label: {
                                if wordCountFilter == option {
                                    Label(option.rawValue, systemImage: "checkmark")
                                } else {
                                    Text(option.rawValue)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(wordCountFilter.rawValue)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 9, weight: .semibold))
                        }
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(
                            wordCountFilter == .all ? ReadingTheme.groupedCanvas : ReadingTheme.accentFill,
                            in: Capsule()
                        )
                        .foregroundStyle(wordCountFilter == .all ? ReadingTheme.ink : ReadingTheme.onAccent)
                    }
                    .accessibilityIdentifier("recommend.filter.wordCount")

                    if result.newBatchCount > 0 {
                        Button {
                            onlyNewBatch.toggle()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "sparkles")
                                    .font(.caption2)
                                Text("本批新书 (\(result.newBatchCount))")
                                    .font(.caption.weight(.medium))
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(
                                onlyNewBatch ? Color.teal.opacity(0.18) : ReadingTheme.groupedCanvas,
                                in: Capsule()
                            )
                            .foregroundStyle(onlyNewBatch ? Color.teal : ReadingTheme.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("recommend.filter.newBatch")
                    }
                }
            }

            HStack(spacing: 8) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        Button {
                            sortMode = .shuffle
                            shuffleSeed &+= 1
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "shuffle")
                                    .font(.caption2)
                                Text("换一批")
                                    .font(.caption.weight(.medium))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                sortMode == .shuffle ? Color.indigo.opacity(0.16) : ReadingTheme.groupedCanvas,
                                in: Capsule()
                            )
                            .foregroundStyle(sortMode == .shuffle ? Color.indigo : ReadingTheme.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("recommend.shuffle")

                        Button {
                            recommendations.setHideShelfBooks(!recommendations.userState.hideShelfBooks)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: recommendations.userState.hideShelfBooks ? "checkmark.circle.fill" : "books.vertical")
                                    .font(.caption2)
                                Text("隐藏书架")
                                    .font(.caption.weight(.medium))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                recommendations.userState.hideShelfBooks ? Color.green.opacity(0.14) : ReadingTheme.groupedCanvas,
                                in: Capsule()
                            )
                            .foregroundStyle(recommendations.userState.hideShelfBooks ? Color.green : ReadingTheme.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("recommend.filter.hideShelf")

                        Button {
                            onlyMultiSource.toggle()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: onlyMultiSource ? "checkmark.circle.fill" : "flame")
                                    .font(.caption2)
                                Text("多源力推")
                                    .font(.caption.weight(.medium))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                onlyMultiSource ? Color.orange.opacity(0.16) : ReadingTheme.groupedCanvas,
                                in: Capsule()
                            )
                            .foregroundStyle(onlyMultiSource ? Color.orange : ReadingTheme.ink)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("recommend.filter.multiSource")
                    }
                }

                Menu {
                    ForEach(RecommendationSortMode.allCases, id: \.self) { mode in
                        Button {
                            sortMode = mode
                            if mode == .shuffle {
                                shuffleSeed &+= 1
                            }
                        } label: {
                            if sortMode == mode {
                                Label(mode.rawValue, systemImage: "checkmark")
                            } else {
                                Label(mode.rawValue, systemImage: mode.systemImage)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text((selectedPlatform != nil && sortMode == .hot) ? "官方榜序" : sortMode.rawValue)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(ReadingTheme.groupedCanvas, in: Capsule())
                }
                .fixedSize(horizontal: true, vertical: false)
                .accessibilityIdentifier("recommend.sortMenu")
            }
        }
    }

    private func statusChip(title: String, target: RecommendationStatusFilter, id: String) -> some View {
        Button {
            statusFilter = target
        } label: {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    statusFilter == target ? ReadingTheme.accentFill : ReadingTheme.groupedCanvas,
                    in: Capsule()
                )
                .foregroundStyle(statusFilter == target ? ReadingTheme.onAccent : ReadingTheme.ink)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    private var localSearchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("在当前结果中筛选书名或作者", text: $filterText)
                .font(.subheadline)
            if !filterText.isEmpty {
                Button {
                    filterText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(ReadingTheme.groupedCanvas, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private static func platformAccentColor(for platform: OfficialRankingPlatform) -> Color {
        switch platform {
        case .qidian: return .red
        case .qqReading: return .blue
        case .fanqie: return .orange
        case .jinjiang: return .pink
        case .weRead: return .teal
        }
    }

    private static func platformSymbolName(for platform: OfficialRankingPlatform) -> String {
        switch platform {
        case .qidian: return "flame.fill"
        case .qqReading: return "book.fill"
        case .fanqie: return "flame.circle.fill"
        case .jinjiang: return "crown.fill"
        case .weRead: return "sparkles"
        }
    }

    private func emptyFilteredPrompt(result: RecommendationFeedResult) -> some View {
        let hasActiveFilters = selectedPlatform != nil
            || statusFilter != .all
            || wordCountFilter != .all
            || onlyMultiSource
            || onlyNewBatch
            || !filterText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return VStack(spacing: 12) {
            ReadingUnavailableView(
                "没有符合筛选条件的书籍",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("试试切换「全部」状态、放宽榜单/字数/多源条件，或点击「挖下一页」拉取更多新书。")
            )
            if hasActiveFilters {
                Button {
                    selectedPlatform = nil
                    statusFilter = .all
                    wordCountFilter = .all
                    onlyMultiSource = false
                    onlyNewBatch = false
                    filterText = ""
                } label: {
                    Label("清空筛选条件", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(ReadingTheme.ink)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(ReadingTheme.groupedCanvas, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            if let snap = snapshot {
                Button {
                    onlyNewBatch = false
                    recommendations.digNextPage(for: category, sources: sourceLibrary.sources)
                } label: {
                    Label("挖掘第 \(snap.currentPage + 1) 页新书", systemImage: "arrow.down.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ReadingTheme.onAccent)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(ReadingTheme.accentFill, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!canUpdateCategory || recommendations.isUpdating)
            }
        }
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func recommendationDestination(for book: RecommendedBook) -> some View {
        let bookID = book.id
        let onResolved: @MainActor (Book, BookSource, [BookChapter]) -> Void = { resolvedBook, resolvedSource, chapters in
            recommendations.recordResolvedBook(
                bookID: bookID,
                book: resolvedBook,
                source: resolvedSource,
                chapters: chapters
            )
        }
        let onFailed: @MainActor (String) -> Void = { failedSourceURL in
            recommendations.recordSourceFailure(sourceURL: failedSourceURL)
        }
        let categoryID = category.id
        let onAllFailed: @MainActor () -> Void = {
            recommendations.markBookUnavailable(bookID: bookID, inCategoryID: categoryID)
        }
        switch recommendations.openingPlan(for: book, in: sourceLibrary.sources) {
        case .preloaded(let cachedBook, let source, let chapters):
            BookDetailView(
                preloadedBook: cachedBook,
                source: source,
                chapters: chapters,
                onResolved: onResolved,
                onPrimarySourceFailed: onFailed,
                onAllSourcesFailed: onAllFailed
            )
        case .direct(let searchBook, let source, let fallbacks):
            BookDetailView(
                searchBook: searchBook,
                source: source,
                fallbackCandidates: fallbacks,
                timeoutCap: 8,
                onResolved: onResolved,
                onPrimarySourceFailed: onFailed,
                onAllSourcesFailed: onAllFailed
            )
        case .autoMatchFreeSource(let searchBook, let placeholder):
            BookDetailView(
                searchBook: searchBook,
                source: placeholder,
                fallbackCandidates: [],
                timeoutCap: 8,
                startDirectlyWithSourceSearch: true,
                onResolved: onResolved,
                onPrimarySourceFailed: onFailed,
                onAllSourcesFailed: onAllFailed
            )
        }
    }

    private var emptyPrompt: some View {
        VStack(spacing: 14) {
            Image(systemName: category.systemImage)
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(ReadingTheme.ink.opacity(0.65))
                .padding(.top, 36)
            Text("暂无「\(category.title)」缓存推荐")
                .font(.headline)
            Text(category.id == RecommendationCategory.poGB.id
                 ? "本页不会自动联网刷新。点击下方按钮，将从 PO/御书屋等精选书源检索并严格过滤仅保留 GB / 女攻 / 第四爱可读书籍。"
                 : "本页不会自动联网刷新。点击下方按钮，将直接拉取 \(OfficialRankingPlatform.cardBadgeSummary(for: category) ?? "主流官方榜单") 近半年~一年新热书单并自动匹配最快可读源。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
            Button {
                recommendations.updateCategory(category, sources: sourceLibrary.sources)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                    Text("立即更新本类")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(ReadingTheme.onAccent)
                .padding(.horizontal, 22)
                .padding(.vertical, 11)
                .background(ReadingTheme.accentFill, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!canUpdateCategory || recommendations.isUpdating)
            .accessibilityIdentifier("recommend.updateCategoryCTA")
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RecommendationBookRow: View, Equatable {
    let item: RecommendationFeedResult.Item
    var isCachedFastOpen = false
    var preferFemaleBadgeOrder = false

    private var book: RecommendedBook { item.book }

    private static func badgeColor(for platform: OfficialRankingPlatform) -> Color {
        switch platform {
        case .qidian: return .red
        case .qqReading: return .blue
        case .fanqie: return .orange
        case .jinjiang: return .pink
        case .weRead: return .teal
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            BookCoverArtwork(title: item.displayTitle, author: book.author, remoteURL: book.coverURL, width: 54, height: 76)
            VStack(alignment: .leading, spacing: 5) {
                Text(item.displayTitle)
                    .font(.body.weight(.medium))
                    .foregroundStyle(item.isSeen ? ReadingTheme.ink.opacity(0.62) : ReadingTheme.ink)
                    .lineLimit(2)

                let rankedPlatforms = book.orderedRankedPlatforms(preferringFemaleOrder: preferFemaleBadgeOrder)
                if !rankedPlatforms.isEmpty {
                    HStack(spacing: 5) {
                        ForEach(rankedPlatforms) { platform in
                            let tint = Self.badgeColor(for: platform)
                            let badgeLabel: String = {
                                if let rank = book.officialRank(for: platform), rank <= 100 {
                                    return "\(platform.shortName) #\(rank)"
                                }
                                return platform.badgeTitle
                            }()
                            Text(badgeLabel)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(tint)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(tint.opacity(0.14), in: Capsule())
                                .fixedSize(horizontal: true, vertical: false)
                        }
                    }
                }

                HStack(spacing: 5) {
                    if isCachedFastOpen {
                        Text("秒开")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color.green)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.14), in: Capsule())
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    if item.isNewBatch {
                        Text("新发现")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color.teal)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.teal.opacity(0.14), in: Capsule())
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    if let affinityBadge = item.affinity.badgeTitle {
                        let isAuthor = item.affinity.isSameAuthor
                        Text(affinityBadge)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(isAuthor ? Color.purple : Color.indigo)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background((isAuthor ? Color.purple : Color.indigo).opacity(0.14), in: Capsule())
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    if item.isSeen {
                        Text("已浏览")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(ReadingTheme.groupedCanvas, in: Capsule())
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    Text(book.author.isEmpty ? "未知作者" : book.author)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    if let kind = book.kind, !kind.isEmpty {
                        Text("· \(kind)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                if let intro = book.intro, !intro.isEmpty {
                    Text(intro)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                } else if let latest = book.latestChapterTitle, !latest.isEmpty {
                    Text("最新：\(latest)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 6) {
                    HStack(spacing: 3) {
                        if book.recommendCount >= 2 {
                            Image(systemName: "flame.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                        }
                        Text("\(book.recommendCount) 源推荐")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(book.recommendCount >= 2 ? Color.orange : .secondary)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(
                        (book.recommendCount >= 2 ? Color.orange.opacity(0.12) : ReadingTheme.groupedCanvas),
                        in: Capsule()
                    )
                    .fixedSize(horizontal: true, vertical: false)

                    if book.serialStatus != .unknown {
                        let isDone = book.serialStatus == .completed
                        Text(book.serialStatus.displayTitle)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(isDone ? Color.green : Color.blue)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background((isDone ? Color.green : Color.blue).opacity(0.12), in: Capsule())
                            .fixedSize(horizontal: true, vertical: false)
                    }

                    if let wc = book.wordCount, !wc.isEmpty {
                        Text(wc)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(ReadingTheme.groupedCanvas, in: Capsule())
                            .fixedSize(horizontal: true, vertical: false)
                    }

                    let virtualPlatform = OfficialRankingPlatform.from(virtualSourceURL: book.primaryOrigin.sourceURL)
                    Text(virtualPlatform.map { "\($0.displayName)原榜 · 自动匹配免费源" }
                         ?? book.primaryOrigin.sourceName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

private struct DismissedBooksManagementSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var recommendations: RecommendationViewModel

    var body: some View {
        ReadingNavigationStack {
            Group {
                if recommendations.userState.dismissedBooks.isEmpty {
                    ReadingUnavailableView(
                        "暂无已屏蔽的书籍",
                        systemImage: "eye",
                        description: Text("在分类推荐列表点击书籍右侧屏蔽图标或长按「不感兴趣」后，会集中显示在这里，随时可恢复。")
                    )
                } else {
                    List {
                        Section {
                            ForEach(recommendations.userState.dismissedBooks) { record in
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(record.name)
                                            .font(.subheadline.weight(.medium))
                                        Text(record.author.isEmpty ? "未知作者" : record.author)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button("恢复") {
                                        recommendations.restoreDismissedBook(id: record.id)
                                    }
                                    .font(.caption.weight(.semibold))
                                    .buttonStyle(.bordered)
                                }
                            }
                        } header: {
                            Text("已屏蔽 \(recommendations.userState.dismissedBooks.count) 本（跨所有大类与刷新永久隐藏）")
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("已屏蔽书籍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !recommendations.userState.dismissedBooks.isEmpty {
                        Button("全部恢复") {
                            recommendations.clearAllDismissedBooks()
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
