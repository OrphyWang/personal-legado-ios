import SwiftUI
#if SWIFT_PACKAGE
import LegadoCore
#endif

struct RecommendationHomeSection: View {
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
                            NavigationLink {
                                RecommendationCategoryDetailView(category: category)
                            } label: {
                                RecommendationCategoryCard(
                                    category: category,
                                    meta: recommendations.meta(for: category),
                                    availableSourceCount: recommendations.sourceCount(for: category, in: sourceLibrary.sources),
                                    isUpdatingThis: recommendations.activeCategoryID == category.id
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("recommend.category.\(category.id)")
                        }
                    }
                }
            }
        }
        .task {
            recommendations.loadCachedIndexIfNeeded()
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
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if let activeID = recommendations.activeCategoryID,
                   let cat = RecommendationCategory.category(id: activeID) {
                    if recommendations.isUpdatingAll {
                        Text("正在更新：\(cat.title)（\(recommendations.allCategoriesCompleted + 1)/\(max(recommendations.allCategoriesTotal, 1)) 类）")
                            .font(.footnote.weight(.medium))
                    } else {
                        Text("正在更新：\(cat.title)")
                            .font(.footnote.weight(.medium))
                    }
                } else {
                    Text("正在拉取推荐…")
                        .font(.footnote.weight(.medium))
                }
                Spacer()
                Text("\(recommendations.progressCompleted)/\(max(recommendations.progressTotal, 1)) 源")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(
                value: Double(min(recommendations.progressCompleted, max(recommendations.progressTotal, 1))),
                total: Double(max(recommendations.progressTotal, 1))
            )
            .tint(ReadingTheme.accentFill)
            Text("已成功解析 \(recommendations.progressSucceeded) 个书源，完成后将自动去重保存")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ReadingTheme.surface)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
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

    static func shortDateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: date)
    }
}

private struct RecommendationCategoryCard: View {
    let category: RecommendationCategory
    let meta: RecommendationCategoryMeta?
    let availableSourceCount: Int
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
                    Text("\(availableSourceCount) 源支持")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                if isUpdatingThis {
                    ProgressView()
                        .scaleEffect(0.75)
                }
            }

            if let meta, meta.bookCount > 0 {
                Text("已聚合 \(meta.bookCount) 本 · \(RecommendationHomeSection.shortDateString(meta.updatedAt))")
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
    enum SortMode: String, CaseIterable {
        case hot = "多源热推"
        case order = "默认顺序"
    }

    enum StatusFilter: String, CaseIterable {
        case all = "全部状态"
        case serializing = "连载"
        case completed = "完本"
    }

    let category: RecommendationCategory
    @EnvironmentObject private var sourceLibrary: SourceLibraryModel
    @EnvironmentObject private var recommendations: RecommendationViewModel
    @State private var statusFilter: StatusFilter = .all
    @State private var onlyMultiSource = false
    @State private var sortMode: SortMode = .hot
    @State private var filterText = ""

    private var snapshot: RecommendationCategorySnapshot? {
        recommendations.snapshot(for: category)
    }

    private var isUpdatingThis: Bool {
        recommendations.activeCategoryID == category.id
    }

    private var availableSourcesCount: Int {
        recommendations.sourceCount(for: category, in: sourceLibrary.sources)
    }

    private var serializingCount: Int {
        (snapshot?.books ?? []).filter { $0.serialStatus == .serializing }.count
    }

    private var completedCount: Int {
        (snapshot?.books ?? []).filter { $0.serialStatus == .completed }.count
    }

    private var displayedBooks: [RecommendedBook] {
        var list = snapshot?.books ?? []
        switch statusFilter {
        case .all:
            break
        case .serializing:
            list = list.filter { $0.serialStatus == .serializing }
        case .completed:
            list = list.filter { $0.serialStatus == .completed }
        }
        if onlyMultiSource {
            list = list.filter { $0.recommendCount >= 2 }
        }
        let query = filterText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(query)
                    || $0.author.localizedCaseInsensitiveContains(query)
            }
        }
        if sortMode == .order {
            list.sort {
                if $0.sourceOrder != $1.sourceOrder { return $0.sourceOrder < $1.sourceOrder }
                return $0.recommendCount > $1.recommendCount
            }
        }
        return list
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                summaryBar
                    .padding(.bottom, 12)

                if isUpdatingThis {
                    detailProgressCard
                        .padding(.bottom, 12)
                }

                if let error = recommendations.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .padding(.bottom, 10)
                }

                if let snap = snapshot, !snap.books.isEmpty {
                    filterAndSortBar(totalCount: snap.books.count)
                        .padding(.bottom, 8)
                    if snap.books.count > 8 {
                        localSearchBar
                            .padding(.bottom, 8)
                    }

                    if displayedBooks.isEmpty {
                        ReadingUnavailableView(
                            "没有符合筛选条件的书籍",
                            systemImage: "line.3.horizontal.decrease.circle",
                            description: Text("试试切换「全部」状态、关闭「仅看多源」或清空筛选关键词。")
                        )
                        .padding(.vertical, 40)
                    } else {
                        ForEach(displayedBooks) { book in
                            NavigationLink {
                                if let target = recommendations.resolveOpeningTarget(for: book, in: sourceLibrary.sources) {
                                    BookDetailView(searchBook: target.searchBook, source: target.source)
                                } else {
                                    SearchView(initialKeyword: book.name)
                                }
                            } label: {
                                RecommendationBookRow(book: book)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else if !isUpdatingThis {
                    emptyPrompt
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(ReadingTheme.canvas)
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if isUpdatingThis {
                    Button("停止") {
                        recommendations.cancelUpdate()
                    }
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("recommend.stopCategory")
                } else {
                    Button {
                        recommendations.updateCategory(category, sources: sourceLibrary.sources)
                    } label: {
                        Label("更新本类", systemImage: "arrow.clockwise")
                            .labelStyle(.titleAndIcon)
                            .font(.subheadline.weight(.semibold))
                    }
                    .disabled(availableSourcesCount == 0 || recommendations.isUpdating)
                    .accessibilityIdentifier("recommend.updateCategory")
                }
            }
        }
        .task {
            recommendations.loadCachedSnapshot(for: category)
        }
    }

    private var summaryBar: some View {
        HStack {
            if let snap = snapshot {
                VStack(alignment: .leading, spacing: 3) {
                    Text("上次更新：\(RecommendationHomeSection.shortDateString(snap.updatedAt))")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ReadingTheme.ink.opacity(0.75))
                    Text("共聚合 \(snap.books.count) 本 · 来自 \(snap.succeededSourceCount)/\(snap.attemptedSourceCount) 个书源（非自动刷新）")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    Text("尚未拉取「\(category.title)」推荐")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ReadingTheme.ink.opacity(0.75))
                    Text("当前启用书源中共有 \(availableSourcesCount) 个支持本分类")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(ReadingTheme.groupedCanvas, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var detailProgressCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("正在并发拉取「\(category.title)」…")
                    .font(.footnote.weight(.medium))
                Spacer()
                Text("\(recommendations.progressCompleted)/\(max(recommendations.progressTotal, 1)) 源")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(
                value: Double(min(recommendations.progressCompleted, max(recommendations.progressTotal, 1))),
                total: Double(max(recommendations.progressTotal, 1))
            )
            .tint(ReadingTheme.accentFill)
            Text("已命中 \(recommendations.progressSucceeded) 个有效书源，正在聚合去重")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(ReadingTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func filterAndSortBar(totalCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    statusChip(title: "全部 (\(totalCount))", target: .all, id: "recommend.filter.all")
                    statusChip(title: "连载 (\(serializingCount))", target: .serializing, id: "recommend.filter.serializing")
                    statusChip(title: "完本 (\(completedCount))", target: .completed, id: "recommend.filter.completed")
                }
            }

            HStack(spacing: 8) {
                Button {
                    onlyMultiSource.toggle()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: onlyMultiSource ? "checkmark.circle.fill" : "flame")
                            .font(.caption2)
                        Text("仅看多源力推 (≥2源)")
                            .font(.caption.weight(.medium))
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(
                        onlyMultiSource ? Color.orange.opacity(0.16) : ReadingTheme.groupedCanvas,
                        in: Capsule()
                    )
                    .foregroundStyle(onlyMultiSource ? Color.orange : ReadingTheme.ink)
                }
                .buttonStyle(.plain)

                Spacer()

                Menu {
                    ForEach(SortMode.allCases, id: \.self) { mode in
                        Button {
                            sortMode = mode
                        } label: {
                            if sortMode == mode {
                                Label(mode.rawValue, systemImage: "checkmark")
                            } else {
                                Text(mode.rawValue)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text(sortMode.rawValue)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(ReadingTheme.groupedCanvas, in: Capsule())
                }
            }
        }
    }

    private func statusChip(title: String, target: StatusFilter, id: String) -> some View {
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

    private var emptyPrompt: some View {
        VStack(spacing: 14) {
            Image(systemName: category.systemImage)
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(ReadingTheme.ink.opacity(0.65))
                .padding(.top, 36)
            Text("暂无「\(category.title)」缓存推荐")
                .font(.headline)
            Text("本页不会自动联网刷新。点击下方按钮，将并发拉取 \(availableSourcesCount) 个支持本分类的书源并自动聚合去重。")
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
            .disabled(availableSourcesCount == 0 || recommendations.isUpdating)
            .accessibilityIdentifier("recommend.updateCategoryCTA")
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RecommendationBookRow: View {
    let book: RecommendedBook

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            BookCoverArtwork(title: book.name, author: book.author, remoteURL: book.coverURL, width: 54, height: 76)
            VStack(alignment: .leading, spacing: 5) {
                Text(book.name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(ReadingTheme.ink)
                    .lineLimit(2)

                HStack(spacing: 6) {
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

                    Text(book.primaryOrigin.sourceName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Rectangle().fill(ReadingTheme.separator).frame(height: 0.5)
                .padding(.leading, 67)
        }
    }
}
