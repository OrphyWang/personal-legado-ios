import Foundation

public enum RecommendationSection: String, CaseIterable, Identifiable, Codable, Sendable {
    case rankings = "rankings"
    case maleAndGeneral = "male_general"
    case femaleAndRomance = "female_romance"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .rankings: return "榜单与精选"
        case .maleAndGeneral: return "综合与男频"
        case .femaleAndRomance: return "女频与纯爱"
        }
    }
}

public struct RecommendationCategory: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let systemImage: String
    public let section: RecommendationSection

    public init(id: String, title: String, subtitle: String, systemImage: String, section: RecommendationSection) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.section = section
    }

    public static let rankings = RecommendationCategory(
        id: "rankings",
        title: "热门榜单",
        subtitle: "排行 · 点击 · 人气热推",
        systemImage: "flame.fill",
        section: .rankings
    )
    public static let completed = RecommendationCategory(
        id: "completed",
        title: "完本全本",
        subtitle: "已完结好书一次读完",
        systemImage: "checkmark.seal.fill",
        section: .rankings
    )
    public static let xuanhuan = RecommendationCategory(
        id: "xuanhuan",
        title: "玄幻奇幻",
        subtitle: "玄幻 · 奇幻 · 异界魔法",
        systemImage: "sparkles",
        section: .maleAndGeneral
    )
    public static let xianxia = RecommendationCategory(
        id: "xianxia",
        title: "武侠仙侠",
        subtitle: "武侠 · 仙侠 · 修真问道",
        systemImage: "bolt.fill",
        section: .maleAndGeneral
    )
    public static let urban = RecommendationCategory(
        id: "urban",
        title: "都市职场",
        subtitle: "都市 · 职场 · 现实生活",
        systemImage: "building.2.fill",
        section: .maleAndGeneral
    )
    public static let history = RecommendationCategory(
        id: "history",
        title: "历史军事",
        subtitle: "历史 · 军事 · 架空战争",
        systemImage: "shield.lefthalf.filled",
        section: .maleAndGeneral
    )
    public static let scifi = RecommendationCategory(
        id: "scifi",
        title: "科幻未来",
        subtitle: "科幻 · 星际 · 末世机甲",
        systemImage: "atom",
        section: .maleAndGeneral
    )
    public static let gaming = RecommendationCategory(
        id: "gaming",
        title: "网游竞技",
        subtitle: "网游 · 游戏 · 体育竞技",
        systemImage: "gamecontroller.fill",
        section: .maleAndGeneral
    )
    public static let mystery = RecommendationCategory(
        id: "mystery",
        title: "悬疑灵异",
        subtitle: "悬疑 · 灵异 · 恐怖推理",
        systemImage: "eye.fill",
        section: .maleAndGeneral
    )
    public static let lightnovel = RecommendationCategory(
        id: "lightnovel",
        title: "轻小说同人",
        subtitle: "轻小说 · 二次元 · 同人",
        systemImage: "books.vertical.fill",
        section: .maleAndGeneral
    )
    public static let ancientRomance = RecommendationCategory(
        id: "ancient_romance",
        title: "古代言情",
        subtitle: "古言 · 穿越 · 种田宫斗",
        systemImage: "crown.fill",
        section: .femaleAndRomance
    )
    public static let modernRomance = RecommendationCategory(
        id: "modern_romance",
        title: "现代言情",
        subtitle: "现言 · 都市言情 · 总裁甜宠",
        systemImage: "heart.fill",
        section: .femaleAndRomance
    )
    public static let danmei = RecommendationCategory(
        id: "danmei",
        title: "纯爱耽美",
        subtitle: "纯爱 · 耽美 · BL 同人",
        systemImage: "heart.text.square.fill",
        section: .femaleAndRomance
    )
    public static let youthRomance = RecommendationCategory(
        id: "youth_romance",
        title: "浪漫青春",
        subtitle: "青春 · 校园 · 幻想快穿",
        systemImage: "leaf.fill",
        section: .femaleAndRomance
    )
    public static let baihe = RecommendationCategory(
        id: "baihe",
        title: "百合",
        subtitle: "百合 · GL 题材",
        systemImage: "rosette",
        section: .femaleAndRomance
    )

    public static let allCategories: [RecommendationCategory] = [
        rankings, completed,
        xuanhuan, xianxia, urban, history, scifi, gaming, mystery, lightnovel,
        ancientRomance, modernRomance, danmei, youthRomance, baihe
    ]

    public static func categories(in section: RecommendationSection) -> [RecommendationCategory] {
        allCategories.filter { $0.section == section }
    }

    public static func category(id: String) -> RecommendationCategory? {
        allCategories.first { $0.id == id }
    }
}

public struct RecommendationOrigin: Codable, Equatable, Hashable, Sendable {
    public var sourceURL: String
    public var sourceName: String
    public var bookURL: String
    public var kindTitle: String

    public init(sourceURL: String, sourceName: String, bookURL: String, kindTitle: String) {
        self.sourceURL = sourceURL
        self.sourceName = sourceName
        self.bookURL = bookURL
        self.kindTitle = kindTitle
    }
}

public enum RecommendationBookStatus: String, CaseIterable, Codable, Equatable, Hashable, Sendable {
    case serializing = "serializing"
    case completed = "completed"
    case unknown = "unknown"

    public var displayTitle: String {
        switch self {
        case .serializing: return "连载"
        case .completed: return "完结"
        case .unknown: return "未知"
        }
    }
}

public struct RecommendedBook: Identifiable, Codable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var author: String
    public var coverURL: String?
    public var intro: String?
    public var kind: String?
    public var latestChapterTitle: String?
    public var wordCount: String?
    public var serialStatus: RecommendationBookStatus
    public var primaryOrigin: RecommendationOrigin
    public var candidateOrigins: [RecommendationOrigin]
    public var sourceOrder: Int

    public init(
        id: String,
        name: String,
        author: String,
        coverURL: String? = nil,
        intro: String? = nil,
        kind: String? = nil,
        latestChapterTitle: String? = nil,
        wordCount: String? = nil,
        serialStatus: RecommendationBookStatus = .unknown,
        primaryOrigin: RecommendationOrigin,
        candidateOrigins: [RecommendationOrigin],
        sourceOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.author = author
        self.coverURL = coverURL
        self.intro = intro
        self.kind = kind
        self.latestChapterTitle = latestChapterTitle
        self.wordCount = wordCount
        self.serialStatus = serialStatus
        self.primaryOrigin = primaryOrigin
        self.candidateOrigins = candidateOrigins
        self.sourceOrder = sourceOrder
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, author, coverURL, intro, kind, latestChapterTitle, wordCount, serialStatus
        case primaryOrigin, candidateOrigins, sourceOrder
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        author = try c.decode(String.self, forKey: .author)
        coverURL = try c.decodeIfPresent(String.self, forKey: .coverURL)
        intro = try c.decodeIfPresent(String.self, forKey: .intro)
        kind = try c.decodeIfPresent(String.self, forKey: .kind)
        latestChapterTitle = try c.decodeIfPresent(String.self, forKey: .latestChapterTitle)
        wordCount = try c.decodeIfPresent(String.self, forKey: .wordCount)
        serialStatus = try c.decodeIfPresent(RecommendationBookStatus.self, forKey: .serialStatus) ?? .unknown
        primaryOrigin = try c.decode(RecommendationOrigin.self, forKey: .primaryOrigin)
        candidateOrigins = try c.decode([RecommendationOrigin].self, forKey: .candidateOrigins)
        sourceOrder = try c.decodeIfPresent(Int.self, forKey: .sourceOrder) ?? 0
    }

    public var recommendCount: Int {
        max(candidateOrigins.count, 1)
    }

    public func toSearchBook(using origin: RecommendationOrigin? = nil) -> SearchBook {
        let selected = origin ?? primaryOrigin
        var book = SearchBook(
            bookURL: selected.bookURL,
            origin: selected.sourceURL,
            originName: selected.sourceName,
            type: 0,
            name: name,
            author: author
        )
        book.coverURL = coverURL
        book.intro = intro
        book.kind = kind
        book.wordCount = wordCount
        book.latestChapterTitle = latestChapterTitle
        book.originOrder = sourceOrder
        book.origins = Set(candidateOrigins.map(\.sourceURL))
        return book
    }
}

public struct RecommendationCategoryMeta: Codable, Equatable, Sendable {
    public var categoryID: String
    public var updatedAt: Date
    public var bookCount: Int
    public var attemptedSourceCount: Int
    public var succeededSourceCount: Int
    public var previewTitles: [String]

    public init(
        categoryID: String,
        updatedAt: Date,
        bookCount: Int,
        attemptedSourceCount: Int,
        succeededSourceCount: Int,
        previewTitles: [String]
    ) {
        self.categoryID = categoryID
        self.updatedAt = updatedAt
        self.bookCount = bookCount
        self.attemptedSourceCount = attemptedSourceCount
        self.succeededSourceCount = succeededSourceCount
        self.previewTitles = previewTitles
    }
}

public struct RecommendationCategorySnapshot: Codable, Equatable, Sendable {
    public var categoryID: String
    public var updatedAt: Date
    public var books: [RecommendedBook]
    public var attemptedSourceCount: Int
    public var succeededSourceCount: Int

    public init(
        categoryID: String,
        updatedAt: Date,
        books: [RecommendedBook],
        attemptedSourceCount: Int,
        succeededSourceCount: Int
    ) {
        self.categoryID = categoryID
        self.updatedAt = updatedAt
        self.books = books
        self.attemptedSourceCount = attemptedSourceCount
        self.succeededSourceCount = succeededSourceCount
    }

    public var meta: RecommendationCategoryMeta {
        RecommendationCategoryMeta(
            categoryID: categoryID,
            updatedAt: updatedAt,
            bookCount: books.count,
            attemptedSourceCount: attemptedSourceCount,
            succeededSourceCount: succeededSourceCount,
            previewTitles: Array(books.prefix(3).map(\.name))
        )
    }
}

public struct RecommendationIndex: Codable, Equatable, Sendable {
    public var lastFullUpdateAt: Date?
    public var categories: [String: RecommendationCategoryMeta]

    public init(lastFullUpdateAt: Date? = nil, categories: [String: RecommendationCategoryMeta] = [:]) {
        self.lastFullUpdateAt = lastFullUpdateAt
        self.categories = categories
    }

    public var totalCachedBooks: Int {
        categories.values.reduce(0) { $0 + $1.bookCount }
    }

    public var latestUpdateAt: Date? {
        let dates = categories.values.map(\.updatedAt) + (lastFullUpdateAt.map { [$0] } ?? [])
        return dates.max()
    }
}

public struct RecommendationSourceEntry: Sendable, Equatable {
    public let source: BookSource
    public let kind: ExploreKind
    public let specificity: Int

    public init(source: BookSource, kind: ExploreKind, specificity: Int) {
        self.source = source
        self.kind = kind
        self.specificity = specificity
    }
}

public enum RecommendationTaxonomy {
    private static let excludedKeywords = [
        "首页", "高辣", "情欲", "肉文", "成人", "18+", "🔞",
        "字数", "入库", "下载", "书单", "公告", "帮助", "留言",
        "最近更新", "最新更新", "最新入库", "全部小说", "全部书库"
    ]

    public struct Classification: Equatable, Sendable {
        public let category: RecommendationCategory
        public let specificity: Int
    }

    public static func classify(rawTitle: String) -> Classification? {
        let trimmed = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 24 else { return nil }
        let compact = trimmed
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "　", with: "")
            .replacingOccurrences(of: "ｇｌ", with: "gl")
            .replacingOccurrences(of: "ｂｌ", with: "bl")
        if excludedKeywords.contains(where: { compact.contains($0) }) {
            return nil
        }

        // 1. Baihe / GL (most specific female subgenre)
        if compact.contains("百合") || compact == "gl" || compact.hasPrefix("gl") || compact.hasSuffix("gl") {
            let score = compact == "百合" || compact == "百合小说" ? 3 : 2
            return Classification(category: .baihe, specificity: score)
        }

        // 2. Danmei / Pure Love / BL (must take priority over ancient/modern/campus/fanfic)
        if compact.contains("耽美") || compact.contains("纯爱") || compact == "bl"
            || compact.contains("bl小说") || compact.contains("同性")
            || compact.contains("主攻") || compact.contains("主受") {
            let score = (compact == "耽美" || compact == "纯爱" || compact == "耽美·纯爱" || compact == "耽美小说") ? 3 : 2
            return Classification(category: .danmei, specificity: score)
        }

        // 3. Completed novels
        if compact.contains("完本") || compact.contains("全本") || compact.contains("完结") {
            let score = (compact == "完本" || compact == "全本" || compact == "完结") ? 3 : 2
            return Classification(category: .completed, specificity: score)
        }

        // 4. Rankings / Charts
        let rankingKeywords = [
            "总点击榜", "周点击榜", "月点击榜", "日点击榜",
            "总推荐榜", "周推荐榜", "月推荐榜", "总收藏榜",
            "总榜", "周榜", "月榜", "日榜", "排行", "榜单",
            "人气榜", "热搜", "新书榜", "点击榜", "推荐榜", "收藏榜", "热门", "好评", "评分"
        ]
        if rankingKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "总榜" || compact == "总点击榜" || compact == "周榜" || compact == "月榜" || compact == "排行") ? 3 : 2
            return Classification(category: .rankings, specificity: score)
        }

        // 5. Youth / Campus / Fantasy Romance / Quick Transmigration
        let youthKeywords = [
            "浪漫青春", "青春校园", "校园言情", "校园", "青春", "罗曼",
            "幻想言情", "幻言", "幻想奇缘", "仙侠奇缘", "幻情", "快穿", "穿书", "魔幻情缘"
        ]
        if youthKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "浪漫青春" || compact == "校园" || compact == "青春" || compact == "幻想言情") ? 3 : 2
            return Classification(category: .youthRomance, specificity: score)
        }

        // 6. Modern Romance (prioritized before Urban male so "都市言情" lands here)
        let modernRomanceSpecific = [
            "现代言情", "现言", "都市言情", "总裁", "豪门", "甜宠",
            "高干", "娱乐圈", "婚恋", "职场言情", "现代都市言情"
        ]
        if modernRomanceSpecific.contains(where: { compact.contains($0) }) {
            let score = (compact == "现代言情" || compact == "都市言情" || compact == "现言") ? 3 : 2
            return Classification(category: .modernRomance, specificity: score)
        }

        // 7. History / Military check before Ancient Romance so "历史穿越"/"历史军事" stay in History
        if compact.contains("军事") || (compact.contains("历史") && !compact.contains("言情") && !compact.contains("古言")) {
            let score = (compact == "历史" || compact == "历史军事" || compact == "军事") ? 3 : 2
            return Classification(category: .history, specificity: score)
        }

        // 8. Ancient Romance / Transmigration / Farming / Palace
        let ancientRomanceKeywords = [
            "古代言情", "古言", "宫斗", "宅斗", "种田", "女尊",
            "穿越重生", "穿越架空", "穿越", "重生", "古风", "古代"
        ]
        if ancientRomanceKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "古代言情" || compact == "古言" || compact == "穿越" || compact == "穿越重生") ? 3 : 2
            return Classification(category: .ancientRomance, specificity: score)
        }

        // 9. Light Novel / ACG / Fanfiction
        let lightNovelKeywords = ["轻小说", "二次元", "同人", "动漫", "衍生", "宅文"]
        if lightNovelKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "轻小说" || compact == "二次元" || compact == "同人") ? 3 : 2
            return Classification(category: .lightnovel, specificity: score)
        }

        // 10. Mystery / Supernatural / Horror
        let mysteryKeywords = ["悬疑", "灵异", "恐怖", "推理", "惊悚", "侦探", "诡异"]
        if mysteryKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "悬疑" || compact == "灵异" || compact == "恐怖灵异" || compact == "悬疑灵异") ? 3 : 2
            return Classification(category: .mystery, specificity: score)
        }

        // 11. Sci-Fi / Future / Apocalypse
        let scifiKeywords = ["科幻", "未来", "星际", "末世", "机甲"]
        if scifiKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "科幻" || compact == "科幻小说" || compact == "科幻未来") ? 3 : 2
            return Classification(category: .scifi, specificity: score)
        }

        // 12. Gaming / Esports / Sports
        let gamingKeywords = ["网游", "游戏", "竞技", "体育", "电竞"]
        if gamingKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "网游" || compact == "网游竞技" || compact == "游戏竞技" || compact == "游戏") ? 3 : 2
            return Classification(category: .gaming, specificity: score)
        }

        // 13. Wuxia / Xianxia / Cultivation
        let xianxiaKeywords = ["武侠", "仙侠", "修真", "修仙"]
        if xianxiaKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "武侠" || compact == "仙侠" || compact == "武侠仙侠" || compact == "修真" || compact == "武侠修真") ? 3 : 2
            return Classification(category: .xianxia, specificity: score)
        }

        // 14. Xuanhuan / Fantasy
        let xuanhuanKeywords = ["玄幻", "奇幻", "魔幻", "异界"]
        if xuanhuanKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "玄幻" || compact == "玄幻奇幻" || compact == "玄幻小说" || compact == "奇幻") ? 3 : 2
            return Classification(category: .xuanhuan, specificity: score)
        }

        // 15. Remaining History / Alternate History
        if compact.contains("架空") || compact.contains("战争") {
            return Classification(category: .history, specificity: 2)
        }

        // 16. Urban / Realistic / Career
        let urbanKeywords = ["都市", "职场", "现实", "生活", "官场", "商战"]
        if urbanKeywords.contains(where: { compact.contains($0) }) {
            let score = (compact == "都市" || compact == "都市小说" || compact == "都市生活") ? 3 : 2
            return Classification(category: .urban, specificity: score)
        }

        // 17. Generic Female / Romance fallback (lower specificity so explicit modernRomance wins per-source)
        if compact.contains("言情") || compact.contains("女生") || compact.contains("女频") {
            return Classification(category: .modernRomance, specificity: 1)
        }

        return nil
    }

    public static func staticKinds(for source: BookSource) -> [ExploreKind] {
        guard let raw = source.exploreUrl?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else { return [] }
        let lower = raw.lowercased()
        if lower.hasPrefix("@js:") || lower.hasPrefix("<js>") || lower.contains("<js>") {
            return []
        }
        if raw.hasPrefix("[") {
            if let decoded = try? JSONDecoder().decode([ExploreKind].self, from: Data(raw.utf8)) {
                return decoded.filter { $0.navigableURL != nil }
            }
            if let object = try? JSONSerialization.jsonObject(with: Data(raw.utf8), options: [.fragmentsAllowed, .json5Allowed]),
               let normalized = try? JSONEncoder().encode(JSONValue.bridge(object)),
               let decoded = try? JSONDecoder().decode([ExploreKind].self, from: normalized) {
                return decoded.filter { $0.navigableURL != nil }
            }
            return []
        }
        return raw
            .replacingOccurrences(of: "&&", with: "\n")
            .split(whereSeparator: { $0.isNewline })
            .compactMap { line in
                let text = String(line)
                guard let range = text.range(of: "::") else { return nil }
                let title = String(text[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                let url = String(text[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                guard !title.isEmpty, !url.isEmpty else { return nil }
                return ExploreKind(title: title, url: url)
            }
    }

    public static func matchedEntries(
        for category: RecommendationCategory,
        from sources: [BookSource]
    ) -> [RecommendationSourceEntry] {
        var result: [RecommendationSourceEntry] = []
        let eligible = sources.filter {
            $0.enabled
                && $0.enabledExplore
                && $0.bookSourceType == 0
                && $0.bookSourceUrl != LocalBookstoreCatalog.sourceURL
        }.sorted {
            if $0.customOrder != $1.customOrder { return $0.customOrder < $1.customOrder }
            return $0.bookSourceName.localizedStandardCompare($1.bookSourceName) == .orderedAscending
        }

        for source in eligible {
            let kinds = staticKinds(for: source)
            var best: RecommendationSourceEntry?
            for kind in kinds {
                guard let classification = classify(rawTitle: kind.title),
                      classification.category.id == category.id else { continue }
                let candidate = RecommendationSourceEntry(
                    source: source,
                    kind: kind,
                    specificity: classification.specificity
                )
                if let current = best {
                    if candidate.specificity > current.specificity {
                        best = candidate
                    }
                } else {
                    best = candidate
                }
            }
            if let best {
                result.append(best)
            }
        }
        return result
    }

    public static func sourceCounts(from sources: [BookSource]) -> [String: Int] {
        var counts: [String: Int] = [:]
        for category in RecommendationCategory.allCategories {
            counts[category.id] = 0
        }
        let eligible = sources.filter {
            $0.enabled
                && $0.enabledExplore
                && $0.bookSourceType == 0
                && $0.bookSourceUrl != LocalBookstoreCatalog.sourceURL
        }
        for source in eligible {
            var matchedForSource = Set<String>()
            for kind in staticKinds(for: source) {
                if let cat = classify(rawTitle: kind.title)?.category.id {
                    matchedForSource.insert(cat)
                }
            }
            for catID in matchedForSource {
                counts[catID, default: 0] += 1
            }
        }
        return counts
    }
}

public struct RecommendationSnapshotStore: Sendable {
    public let directoryURL: URL

    public init(directoryURL: URL) {
        self.directoryURL = directoryURL
    }

    public static func live() -> RecommendationSnapshotStore {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Legado", isDirectory: true)
            .appendingPathComponent("recommendations", isDirectory: true)
        return RecommendationSnapshotStore(directoryURL: base)
    }

    private var indexURL: URL {
        directoryURL.appendingPathComponent("index.json")
    }

    private func snapshotURL(for categoryID: String) -> URL {
        directoryURL.appendingPathComponent("\(categoryID).json")
    }

    public func loadIndex() -> RecommendationIndex {
        guard let data = try? Data(contentsOf: indexURL) else { return .init() }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode(RecommendationIndex.self, from: data)) ?? .init()
    }

    public func loadSnapshot(categoryID: String) -> RecommendationCategorySnapshot? {
        guard let data = try? Data(contentsOf: snapshotURL(for: categoryID)) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(RecommendationCategorySnapshot.self, from: data)
    }

    @discardableResult
    public func saveSnapshot(
        _ snapshot: RecommendationCategorySnapshot,
        markFullUpdateAt: Date? = nil
    ) throws -> RecommendationIndex {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(snapshot)
        try writeAtomically(data, to: snapshotURL(for: snapshot.categoryID))

        var index = loadIndex()
        index.categories[snapshot.categoryID] = snapshot.meta
        if let markFullUpdateAt {
            index.lastFullUpdateAt = markFullUpdateAt
        }
        let indexData = try encoder.encode(index)
        try writeAtomically(indexData, to: indexURL)
        return index
    }

    public func markFullUpdate(at date: Date) throws -> RecommendationIndex {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        var index = loadIndex()
        index.lastFullUpdateAt = date
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let indexData = try encoder.encode(index)
        try writeAtomically(indexData, to: indexURL)
        return index
    }

    private func writeAtomically(_ data: Data, to destination: URL) throws {
        let temp = destination.appendingPathExtension("tmp.\(UUID().uuidString)")
        try data.write(to: temp, options: .atomic)
        if FileManager.default.fileExists(atPath: destination.path) {
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: temp)
        } else {
            try FileManager.default.moveItem(at: temp, to: destination)
        }
    }
}

public struct RecommendationProgress: Sendable, Equatable {
    public let categoryID: String
    public let completedSources: Int
    public let totalSources: Int
    public let succeededSources: Int

    public init(categoryID: String, completedSources: Int, totalSources: Int, succeededSources: Int) {
        self.categoryID = categoryID
        self.completedSources = completedSources
        self.totalSources = totalSources
        self.succeededSources = succeededSources
    }
}

public struct RecommendationAggregator: Sendable {
    private let exploreService: BookExploreService
    private let maxConcurrent: Int
    private let perSourceTimeout: TimeInterval
    private let hardDeadline: TimeInterval

    public init(
        exploreService: BookExploreService = .init(),
        maxConcurrent: Int = 48,
        perSourceTimeout: TimeInterval = 5.0,
        hardDeadline: TimeInterval = 7.0
    ) {
        self.exploreService = exploreService
        self.maxConcurrent = max(maxConcurrent, 1)
        self.perSourceTimeout = perSourceTimeout
        self.hardDeadline = hardDeadline
    }

    public func fetchCategory(
        _ category: RecommendationCategory,
        sources: [BookSource],
        onProgress: (@Sendable (RecommendationProgress) -> Void)? = nil
    ) async -> RecommendationCategorySnapshot {
        let entries = RecommendationTaxonomy.matchedEntries(for: category, from: sources)
        let total = entries.count
        guard total > 0 else {
            return RecommendationCategorySnapshot(
                categoryID: category.id,
                updatedAt: Date(),
                books: [],
                attemptedSourceCount: 0,
                succeededSourceCount: 0
            )
        }

        let concurrency = min(maxConcurrent, total)
        var completed = 0
        var succeeded = 0
        var collected: [(entry: RecommendationSourceEntry, books: [SearchBook])] = []
        collected.reserveCapacity(total)

        await withTaskGroup(of: (RecommendationSourceEntry, [SearchBook]).self) { group in
            var nextIndex = 0

            func enqueueNext() {
                guard !Task.isCancelled, nextIndex < entries.count else { return }
                let entry = entries[nextIndex]
                nextIndex += 1
                group.addTask {
                    let books = await fetchEntryWithDeadline(entry)
                    return (entry, books)
                }
            }

            for _ in 0..<concurrency {
                enqueueNext()
            }

            while let (entry, books) = await group.next() {
                completed += 1
                if !books.isEmpty {
                    succeeded += 1
                    collected.append((entry, books))
                }
                onProgress?(RecommendationProgress(
                    categoryID: category.id,
                    completedSources: completed,
                    totalSources: total,
                    succeededSources: succeeded
                ))
                if Task.isCancelled {
                    group.cancelAll()
                    break
                }
                enqueueNext()
            }
        }

        let merged = Self.aggregate(collected: collected)
        return RecommendationCategorySnapshot(
            categoryID: category.id,
            updatedAt: Date(),
            books: merged,
            attemptedSourceCount: completed,
            succeededSourceCount: succeeded
        )
    }

    private func fetchEntryWithDeadline(_ entry: RecommendationSourceEntry) async -> [SearchBook] {
        let service = exploreService
        let timeout = perSourceTimeout
        let deadline = hardDeadline
        return await withTaskGroup(of: [SearchBook]?.self) { group in
            group.addTask {
                let outcome = await service.explore(
                    source: entry.source,
                    kind: entry.kind,
                    page: 1,
                    timeoutLimit: timeout
                )
                return outcome.books
            }
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(deadline * 1_000_000_000))
                return nil
            }
            let first = await group.next() ?? nil
            group.cancelAll()
            return first ?? []
        }
    }

    public static func aggregate(
        collected: [(entry: RecommendationSourceEntry, books: [SearchBook])]
    ) -> [RecommendedBook] {
        struct Bucket {
            var id: String
            var name: String
            var author: String
            var normalizedName: String
            var normalizedAuthor: String
            var coverURL: String?
            var intro: String?
            var kind: String?
            var latestChapterTitle: String?
            var wordCount: String?
            var wordCountEstimate: Double
            var completedVotes: Int
            var serializingVotes: Int
            var primaryOrigin: RecommendationOrigin
            var originsBySource: [String: RecommendationOrigin]
            var bestOrder: Int

            var resolvedStatus: RecommendationBookStatus {
                if completedVotes == 0 && serializingVotes == 0 { return .unknown }
                return completedVotes >= serializingVotes ? .completed : .serializing
            }
        }

        var buckets: [String: Bucket] = [:]
        var bucketOrder: [String] = []

        for (entry, rawBooks) in collected {
            let sourceURL = entry.source.bookSourceUrl
            let sourceName = entry.source.bookSourceName
            let order = entry.source.customOrder

            for book in rawBooks {
                let cleanName = cleanDisplayTitle(book.name)
                let cleanAuthor = cleanDisplayAuthor(book.author)
                guard !isInvalidRecommendationTitle(cleanName, author: cleanAuthor) else { continue }

                let normName = normalizedToken(cleanName)
                guard !normName.isEmpty else { continue }
                let normAuthor = normalizedToken(cleanAuthor)
                let key = "\(normName)\u{0}\(normAuthor)"

                let origin = RecommendationOrigin(
                    sourceURL: sourceURL,
                    sourceName: sourceName,
                    bookURL: book.bookURL,
                    kindTitle: entry.kind.title
                )
                let candidateCover = validCoverURL(book.coverURL)
                let candidateIntro = validIntro(book.intro)
                let candidateChapter = book.latestChapterTitle?.trimmingCharacters(in: .whitespacesAndNewlines)
                let candidateKind = book.kind?.trimmingCharacters(in: .whitespacesAndNewlines)
                let parsedWordCount = extractWordCount(
                    rawWordCount: book.wordCount,
                    kind: candidateKind,
                    intro: candidateIntro
                )
                let parsedStatus = extractSerialStatus(
                    kind: candidateKind,
                    intro: candidateIntro,
                    latestChapter: candidateChapter,
                    kindTitle: entry.kind.title
                )
                let compVote = parsedStatus == .completed ? 1 : 0
                let serVote = parsedStatus == .serializing ? 1 : 0

                if var existing = buckets[key] {
                    let isNewSource = existing.originsBySource[sourceURL] == nil
                    if isNewSource {
                        existing.originsBySource[sourceURL] = origin
                        existing.completedVotes += compVote
                        existing.serializingVotes += serVote
                    }
                    if existing.coverURL == nil, let candidateCover {
                        existing.coverURL = candidateCover
                    }
                    if let candidateIntro, candidateIntro.count > (existing.intro?.count ?? 0) {
                        existing.intro = candidateIntro
                    }
                    if (existing.latestChapterTitle?.isEmpty ?? true), let candidateChapter, !candidateChapter.isEmpty {
                        existing.latestChapterTitle = candidateChapter
                    }
                    if (existing.kind?.isEmpty ?? true), let candidateKind, !candidateKind.isEmpty {
                        existing.kind = candidateKind
                    }
                    if let wc = parsedWordCount, wc.estimate > existing.wordCountEstimate {
                        existing.wordCount = wc.display
                        existing.wordCountEstimate = wc.estimate
                    }
                    if order < existing.bestOrder {
                        existing.bestOrder = order
                        existing.primaryOrigin = origin
                    }
                    buckets[key] = existing
                } else {
                    buckets[key] = Bucket(
                        id: key,
                        name: cleanName,
                        author: cleanAuthor,
                        normalizedName: normName,
                        normalizedAuthor: normAuthor,
                        coverURL: candidateCover,
                        intro: candidateIntro,
                        kind: candidateKind?.isEmpty == true ? nil : candidateKind,
                        latestChapterTitle: candidateChapter?.isEmpty == true ? nil : candidateChapter,
                        wordCount: parsedWordCount?.display,
                        wordCountEstimate: parsedWordCount?.estimate ?? 0,
                        completedVotes: compVote,
                        serializingVotes: serVote,
                        primaryOrigin: origin,
                        originsBySource: [sourceURL: origin],
                        bestOrder: order
                    )
                    bucketOrder.append(key)
                }
            }
        }

        // Fold empty-author entries into unambiguous single authored book with identical normalized title.
        var authoredKeysByName: [String: [String]] = [:]
        for key in bucketOrder {
            guard let bucket = buckets[key], !bucket.normalizedAuthor.isEmpty else { continue }
            authoredKeysByName[bucket.normalizedName, default: []].append(key)
        }
        var foldedKeys = Set<String>()
        for key in bucketOrder {
            guard let orphan = buckets[key], orphan.normalizedAuthor.isEmpty,
                  let candidates = authoredKeysByName[orphan.normalizedName],
                  candidates.count == 1,
                  var target = buckets[candidates[0]] else { continue }
            for (srcURL, origin) in orphan.originsBySource where target.originsBySource[srcURL] == nil {
                target.originsBySource[srcURL] = origin
            }
            target.completedVotes += orphan.completedVotes
            target.serializingVotes += orphan.serializingVotes
            if target.coverURL == nil { target.coverURL = orphan.coverURL }
            if let intro = orphan.intro, intro.count > (target.intro?.count ?? 0) {
                target.intro = intro
            }
            if target.latestChapterTitle == nil { target.latestChapterTitle = orphan.latestChapterTitle }
            if orphan.wordCountEstimate > target.wordCountEstimate {
                target.wordCount = orphan.wordCount
                target.wordCountEstimate = orphan.wordCountEstimate
            }
            buckets[candidates[0]] = target
            foldedKeys.insert(key)
        }

        let results: [RecommendedBook] = bucketOrder.compactMap { key in
            guard !foldedKeys.contains(key), let bucket = buckets[key] else { return nil }
            var origins = Array(bucket.originsBySource.values)
            origins.sort { lhs, rhs in
                if lhs.sourceURL == bucket.primaryOrigin.sourceURL { return true }
                if rhs.sourceURL == bucket.primaryOrigin.sourceURL { return false }
                return lhs.sourceName.localizedStandardCompare(rhs.sourceName) == .orderedAscending
            }
            return RecommendedBook(
                id: bucket.id,
                name: bucket.name,
                author: bucket.author,
                coverURL: bucket.coverURL,
                intro: bucket.intro,
                kind: bucket.kind,
                latestChapterTitle: bucket.latestChapterTitle,
                wordCount: bucket.wordCount,
                serialStatus: bucket.resolvedStatus,
                primaryOrigin: bucket.primaryOrigin,
                candidateOrigins: origins,
                sourceOrder: bucket.bestOrder
            )
        }

        return results.sorted { lhs, rhs in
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

    public static func extractSerialStatus(
        kind: String?,
        intro: String?,
        latestChapter: String?,
        kindTitle: String
    ) -> RecommendationBookStatus {
        let primaryText = [kind, kindTitle].compactMap { $0 }.joined(separator: " ")
        let introText = intro ?? ""
        let chapterText = latestChapter ?? ""

        let completedMarkers = ["已完结", "完结", "完本", "全本", "已完成"]
        let serialMarkers = ["连载中", "连载", "更新中", "新书上传"]

        if completedMarkers.contains(where: { primaryText.contains($0) }) {
            return .completed
        }
        if serialMarkers.contains(where: { primaryText.contains($0) }) {
            return .serializing
        }
        if introText.contains("状态：完") || introText.contains("状态:完")
            || introText.contains("已完结") || introText.contains("已完本")
            || chapterText.contains("大结局") || chapterText.contains("完本感言")
            || chapterText.contains("全书完") || chapterText.contains("终章") {
            return .completed
        }
        if introText.contains("状态：连载") || introText.contains("状态:连载") || introText.contains("连载中") {
            return .serializing
        }
        return .unknown
    }

    public static func extractWordCount(
        rawWordCount: String?,
        kind: String?,
        intro: String?
    ) -> (display: String, estimate: Double)? {
        if let raw = rawWordCount?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
            if let parsed = parseWordCountString(raw) {
                return parsed
            }
        }
        if let kind = kind?.trimmingCharacters(in: .whitespacesAndNewlines), !kind.isEmpty {
            if let parsed = findEmbeddedWordCount(in: kind, allowBareWan: true) {
                return parsed
            }
        }
        if let intro = intro?.trimmingCharacters(in: .whitespacesAndNewlines), !intro.isEmpty {
            if let parsed = findEmbeddedWordCount(in: intro, allowBareWan: false) {
                return parsed
            }
        }
        return nil
    }

    private static func parseWordCountString(_ raw: String) -> (display: String, estimate: Double)? {
        let cleaned = raw
            .replacingOccurrences(of: "字数：", with: "")
            .replacingOccurrences(of: "字数:", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }

        if let wan = firstMatch(#"(\d+(?:\.\d+)?)\s*万"#, in: cleaned), let value = Double(wan), value > 0 {
            let formatted = value.truncatingRemainder(dividingBy: 1) == 0
                ? "\(Int(value))万字"
                : String(format: "%.1f万字", value)
            return (formatted, value * 10_000)
        }
        if let pure = firstMatch(#"^(\d+)(?:字)?$"#, in: cleaned), let count = Double(pure), count >= 1_000 {
            if count >= 10_000 {
                return (formatWanCount(count), count)
            }
            return ("\(Int(count))字", count)
        }
        return findEmbeddedWordCount(in: cleaned, allowBareWan: true)
    }

    private static func findEmbeddedWordCount(in text: String, allowBareWan: Bool) -> (display: String, estimate: Double)? {
        let wanPattern = allowBareWan
            ? #"(\d+(?:\.\d+)?)\s*万\s*字?"#
            : #"(?:字数[:：]?\s*(\d+(?:\.\d+)?)\s*万|(\d+(?:\.\d+)?)\s*万\s*字)"#
        if let wan = firstNonEmptyCapture(wanPattern, in: text), let value = Double(wan), value > 0, value < 100_000 {
            let formatted = value.truncatingRemainder(dividingBy: 1) == 0
                ? "\(Int(value))万字"
                : String(format: "%.1f万字", value)
            return (formatted, value * 10_000)
        }
        if let explicit = firstMatch(#"字数[:：]?\s*(\d{4,9})"#, in: text), let count = Double(explicit), count >= 1_000 {
            if count >= 10_000 {
                return (formatWanCount(count), count)
            }
            return ("\(Int(count))字", count)
        }
        return nil
    }

    private static func formatWanCount(_ count: Double) -> String {
        let tenths = (count / 1_000.0).rounded(.toNearestOrAwayFromZero)
        let wan = tenths / 10.0
        if wan.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(wan))万字"
        }
        return String(format: "%.1f万字", wan)
    }

    private static func firstNonEmptyCapture(_ pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        for index in 1..<match.numberOfRanges {
            let nsRange = match.range(at: index)
            if nsRange.location != NSNotFound, let range = Range(nsRange, in: text) {
                let value = String(text[range])
                if !value.isEmpty { return value }
            }
        }
        return nil
    }

    private static func firstMatch(_ pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: text) else { return nil }
        return String(text[range])
    }

    private static func cleanDisplayTitle(_ raw: String) -> String {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("《") && value.hasSuffix("》") && value.count > 2 {
            value = String(value.dropFirst().dropLast())
        }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func cleanDisplayAuthor(_ raw: String) -> String {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        for prefix in ["作者：", "作者:", "作者 ", "著：", "著:"] where value.hasPrefix(prefix) {
            value = String(value.dropFirst(prefix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if value == "未知" || value == "未知作者" || value == "佚名" {
            return ""
        }
        return value
    }

    private static func validCoverURL(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") else { return nil }
        let lower = trimmed.lowercased()
        if lower.contains("nocover") || lower.contains("nopic") || lower.contains("default.jpg") {
            return nil
        }
        return trimmed
    }

    private static func validIntro(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              trimmed.count >= 6 else { return nil }
        return trimmed
    }

    private static func normalizedToken(_ value: String) -> String {
        String(value.lowercased().unicodeScalars.filter {
            !CharacterSet.whitespacesAndNewlines.contains($0)
                && !CharacterSet.punctuationCharacters.contains($0)
                && !CharacterSet.symbols.contains($0)
        })
    }

    private static func isInvalidRecommendationTitle(_ name: String, author: String) -> Bool {
        guard !name.isEmpty, name.count <= 60 else { return true }
        let lower = name.lowercased()
        let invalidMarkers = [
            "共0条记录", "0条记录", "找到0条", "搜索结果为0",
            "没有找到相关", "未找到相关", "找到的小说", "全文检索", "提示信息",
            "搜索结果", "检索结果", "站内搜索", "404", "页面不存在"
        ]
        if invalidMarkers.contains(where: { lower.contains($0) }) {
            return true
        }
        if author.isEmpty && (lower == "首页" || lower == "更多" || lower == "下一页" || lower == "上一页") {
            return true
        }
        return false
    }
}
