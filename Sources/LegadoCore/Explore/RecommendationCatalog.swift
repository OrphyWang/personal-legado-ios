import Foundation
import SwiftSoup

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
    public var isJinjiangRanked: Bool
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
        isJinjiangRanked: Bool = false,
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
        self.isJinjiangRanked = isJinjiangRanked
        self.primaryOrigin = primaryOrigin
        self.candidateOrigins = candidateOrigins
        self.sourceOrder = sourceOrder
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, author, coverURL, intro, kind, latestChapterTitle, wordCount, serialStatus, isJinjiangRanked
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
        isJinjiangRanked = try c.decodeIfPresent(Bool.self, forKey: .isJinjiangRanked) ?? false
        primaryOrigin = try c.decode(RecommendationOrigin.self, forKey: .primaryOrigin)
        candidateOrigins = try c.decode([RecommendationOrigin].self, forKey: .candidateOrigins)
        sourceOrder = try c.decodeIfPresent(Int.self, forKey: .sourceOrder) ?? 0
    }

    public var recommendCount: Int {
        max(candidateOrigins.count, 1)
    }

    public var estimatedWordCount: Double {
        RecommendationAggregator.extractWordCount(rawWordCount: wordCount, kind: nil, intro: nil)?.estimate ?? 0
    }

    public func toSearchBook(using origin: RecommendationOrigin? = nil) -> SearchBook {
        let selected = origin ?? primaryOrigin
        let cleanName = BookSourceSwitchService.cleanBookTitle(name)
        var book = SearchBook(
            bookURL: selected.bookURL,
            origin: selected.sourceURL,
            originName: selected.sourceName,
            type: 0,
            name: cleanName.isEmpty ? name : cleanName,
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
    public var currentPage: Int

    public init(
        categoryID: String,
        updatedAt: Date,
        bookCount: Int,
        attemptedSourceCount: Int,
        succeededSourceCount: Int,
        previewTitles: [String],
        currentPage: Int = 1
    ) {
        self.categoryID = categoryID
        self.updatedAt = updatedAt
        self.bookCount = bookCount
        self.attemptedSourceCount = attemptedSourceCount
        self.succeededSourceCount = succeededSourceCount
        self.previewTitles = previewTitles
        self.currentPage = max(currentPage, 1)
    }

    private enum CodingKeys: String, CodingKey {
        case categoryID, updatedAt, bookCount, attemptedSourceCount, succeededSourceCount, previewTitles, currentPage
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        categoryID = try c.decode(String.self, forKey: .categoryID)
        updatedAt = try c.decode(Date.self, forKey: .updatedAt)
        bookCount = try c.decode(Int.self, forKey: .bookCount)
        attemptedSourceCount = try c.decode(Int.self, forKey: .attemptedSourceCount)
        succeededSourceCount = try c.decode(Int.self, forKey: .succeededSourceCount)
        previewTitles = try c.decodeIfPresent([String].self, forKey: .previewTitles) ?? []
        currentPage = max(try c.decodeIfPresent(Int.self, forKey: .currentPage) ?? 1, 1)
    }
}

public struct RecommendationCategorySnapshot: Codable, Equatable, Sendable {
    public var categoryID: String
    public var updatedAt: Date
    public var books: [RecommendedBook]
    public var attemptedSourceCount: Int
    public var succeededSourceCount: Int
    public var currentPage: Int
    public var latestBatchBookIDs: Set<String>

    public init(
        categoryID: String,
        updatedAt: Date,
        books: [RecommendedBook],
        attemptedSourceCount: Int,
        succeededSourceCount: Int,
        currentPage: Int = 1,
        latestBatchBookIDs: Set<String> = []
    ) {
        self.categoryID = categoryID
        self.updatedAt = updatedAt
        self.books = books
        self.attemptedSourceCount = attemptedSourceCount
        self.succeededSourceCount = succeededSourceCount
        self.currentPage = max(currentPage, 1)
        self.latestBatchBookIDs = latestBatchBookIDs
    }

    private enum CodingKeys: String, CodingKey {
        case categoryID, updatedAt, books, attemptedSourceCount, succeededSourceCount, currentPage, latestBatchBookIDs
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        categoryID = try c.decode(String.self, forKey: .categoryID)
        updatedAt = try c.decode(Date.self, forKey: .updatedAt)
        books = try c.decode([RecommendedBook].self, forKey: .books)
        attemptedSourceCount = try c.decode(Int.self, forKey: .attemptedSourceCount)
        succeededSourceCount = try c.decode(Int.self, forKey: .succeededSourceCount)
        currentPage = max(try c.decodeIfPresent(Int.self, forKey: .currentPage) ?? 1, 1)
        latestBatchBookIDs = try c.decodeIfPresent(Set<String>.self, forKey: .latestBatchBookIDs) ?? []
    }

    public var meta: RecommendationCategoryMeta {
        RecommendationCategoryMeta(
            categoryID: categoryID,
            updatedAt: updatedAt,
            bookCount: books.count,
            attemptedSourceCount: attemptedSourceCount,
            succeededSourceCount: succeededSourceCount,
            previewTitles: Array(books.prefix(3).map(\.name)),
            currentPage: currentPage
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

    public var supportsPagination: Bool {
        guard let url = kind.navigableURL else { return false }
        return url.contains("{{page") || url.contains("<,")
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

    private var userStateURL: URL {
        directoryURL.appendingPathComponent("user_state.json")
    }

    private var checkpointURL: URL {
        directoryURL.appendingPathComponent("checkpoint.json")
    }

    private func snapshotURL(for categoryID: String) -> URL {
        directoryURL.appendingPathComponent("\(categoryID).json")
    }

    public func loadCheckpoint() -> PendingVerificationCheckpoint? {
        guard let data = try? Data(contentsOf: checkpointURL) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(PendingVerificationCheckpoint.self, from: data)
    }

    public func saveCheckpoint(_ checkpoint: PendingVerificationCheckpoint) throws {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(checkpoint)
        try writeAtomically(data, to: checkpointURL)
    }

    public func clearCheckpoint() {
        try? FileManager.default.removeItem(at: checkpointURL)
    }

    public func loadUserState() -> RecommendationUserState {
        guard let data = try? Data(contentsOf: userStateURL) else { return .init() }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode(RecommendationUserState.self, from: data)) ?? .init()
    }

    public func saveUserState(_ state: RecommendationUserState) throws {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(state)
        try writeAtomically(data, to: userStateURL)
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

public struct PendingVerificationCheckpoint: Codable, Equatable, Sendable {
    public var categoryID: String
    public var page: Int
    public var isDigNextPage: Bool
    public var remainingCategoryIDs: [String]
    public var isUpdatingAll: Bool
    public var allCategoriesCompleted: Int
    public var allCategoriesTotal: Int
    public var remainingCandidates: [RecommendedBook]
    public var attemptedSourceCount: Int
    public var succeededSourceCount: Int
    public var totalCandidates: Int
    public var verifiedSoFar: Int
    public var discardedSoFar: Int
    public var savedAt: Date

    public init(
        categoryID: String,
        page: Int,
        isDigNextPage: Bool,
        remainingCategoryIDs: [String],
        isUpdatingAll: Bool,
        allCategoriesCompleted: Int,
        allCategoriesTotal: Int,
        remainingCandidates: [RecommendedBook],
        attemptedSourceCount: Int,
        succeededSourceCount: Int,
        totalCandidates: Int,
        verifiedSoFar: Int,
        discardedSoFar: Int,
        savedAt: Date = Date()
    ) {
        self.categoryID = categoryID
        self.page = page
        self.isDigNextPage = isDigNextPage
        self.remainingCategoryIDs = remainingCategoryIDs
        self.isUpdatingAll = isUpdatingAll
        self.allCategoriesCompleted = allCategoriesCompleted
        self.allCategoriesTotal = allCategoriesTotal
        self.remainingCandidates = remainingCandidates
        self.attemptedSourceCount = attemptedSourceCount
        self.succeededSourceCount = succeededSourceCount
        self.totalCandidates = totalCandidates
        self.verifiedSoFar = verifiedSoFar
        self.discardedSoFar = discardedSoFar
        self.savedAt = savedAt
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

public struct JinjiangRankingProvider: Sendable {
    public static let virtualSourceURL = "jinjiang://ranking"
    public static let virtualSourceName = "晋江文学城"

    private let transport: any HTTPTransport
    private let timeout: TimeInterval

    public init(
        transport: any HTTPTransport = URLSessionHTTPTransport.shared,
        timeout: TimeInterval = 8.0
    ) {
        self.transport = transport
        self.timeout = timeout
    }

    public static func supports(_ category: RecommendationCategory) -> Bool {
        category.section == .femaleAndRomance
    }

    public static func virtualSource() -> BookSource {
        var source = BookSource(bookSourceUrl: virtualSourceURL, bookSourceName: virtualSourceName)
        source.customOrder = Int.max - 1
        source.bookSourceType = 0
        return source
    }

    public func fetch(category: RecommendationCategory, page: Int = 1) async -> [SearchBook] {
        guard Self.supports(category) else { return [] }
        let targetPage = max(page, 1)
        let urls = Self.endpointSpecs(for: category, page: targetPage)
        guard !urls.isEmpty else { return [] }

        var collected: [SearchBook] = []
        await withTaskGroup(of: [SearchBook].self) { group in
            for spec in urls {
                group.addTask {
                    await fetchSpec(spec)
                }
            }
            for await batch in group {
                collected.append(contentsOf: batch)
            }
        }
        return collected
    }

    private struct EndpointSpec: Sendable {
        let urlString: String
        let kindTitle: String
        let isAppChannelJSON: Bool
    }

    private static func endpointSpecs(for category: RecommendationCategory, page: Int) -> [EndpointSpec] {
        switch category.id {
        case RecommendationCategory.ancientRomance.id:
            return [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=2&sortType=0&page=\(page)",
                    kindTitle: "晋江古言",
                    isAppChannelJSON: false
                ),
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=4&sortType=0&page=\(page)",
                    kindTitle: "晋江架空古言",
                    isAppChannelJSON: false
                )
            ]
        case RecommendationCategory.modernRomance.id:
            var list = [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=1&sortType=0&page=\(page)",
                    kindTitle: "晋江现言",
                    isAppChannelJSON: false
                )
            ]
            if page == 1 {
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=yq&version=3",
                    kindTitle: "晋江言情金榜",
                    isAppChannelJSON: true
                ))
            }
            return list
        case RecommendationCategory.danmei.id:
            return [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=2&sd=0&sortType=0&page=\(page)",
                    kindTitle: "晋江纯爱总榜",
                    isAppChannelJSON: false
                )
            ]
        case RecommendationCategory.youthRomance.id:
            return [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=5&sortType=0&page=\(page)",
                    kindTitle: "晋江幻想言情",
                    isAppChannelJSON: false
                )
            ]
        case RecommendationCategory.baihe.id:
            var list = [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=3&sd=0&sortType=0&page=\(page)",
                    kindTitle: "晋江百合总榜",
                    isAppChannelJSON: false
                )
            ]
            if page == 1 {
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=bh&version=3",
                    kindTitle: "晋江百合金榜",
                    isAppChannelJSON: true
                ))
            }
            return list
        default:
            return []
        }
    }

    private func fetchSpec(_ spec: EndpointSpec) async -> [SearchBook] {
        guard let url = URL(string: spec.urlString) else { return [] }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        do {
            let response = try await transport.data(for: request)
            guard (200...299).contains(response.statusCode), !response.data.isEmpty else { return [] }
            if spec.isAppChannelJSON {
                return Self.parseAppChannelJSON(response.data, kindTitle: spec.kindTitle)
            }
            let html = Self.decodeJinjiangHTML(response)
            return Self.parseBookbaseHTML(html, kindTitle: spec.kindTitle)
        } catch {
            return []
        }
    }

    private static func decodeJinjiangHTML(_ response: HTTPResponse) -> String {
        let decoded = response.decodedText
        if decoded.contains("cytable") || decoded.contains("onebook.php") {
            return decoded
        }
        let gb18030Raw = CFStringConvertEncodingToNSStringEncoding(
            CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)
        )
        let gb18030 = String.Encoding(rawValue: gb18030Raw)
        if let text = String(data: response.data, encoding: gb18030), !text.isEmpty {
            return text
        }
        return decoded
    }

    public static func parseBookbaseHTML(_ html: String, kindTitle: String) -> [SearchBook] {
        guard let doc = try? SwiftSoup.parse(html),
              let rows = try? doc.select("table.cytable tr") else { return [] }
        var books: [SearchBook] = []
        books.reserveCapacity(rows.size())

        for row in rows.array() {
            guard let cells = try? row.select("td"), cells.size() >= 5 else { continue }
            let author = ((try? cells.get(0).text()) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let titleCell = cells.get(1)
            guard let link = try? titleCell.select("a").first() else { continue }
            let rawName = ((try? link.text()) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !rawName.isEmpty, rawName != "作品" else { continue }
            let href = ((try? link.attr("href")) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !href.isEmpty else { continue }
            let bookURL: String
            if href.hasPrefix("http://") || href.hasPrefix("https://") {
                bookURL = href
            } else {
                let slash = href.hasPrefix("/") ? "" : "/"
                bookURL = "https://www.jjwxc.net\(slash)\(href)"
            }

            let tooltip = ((try? link.attr("title")) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let typeText = ((try? cells.get(2).text()) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let progressText = ((try? cells.get(3).text()) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let wordCountText = ((try? cells.get(4).text()) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

            var introText: String?
            var tagsText: String?
            if !tooltip.isEmpty {
                let normalizedTooltip = tooltip
                    .replacingOccurrences(of: "&#10;", with: "\n")
                    .replacingOccurrences(of: "\r\n", with: "\n")
                for line in normalizedTooltip.split(separator: "\n") {
                    let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    if trimmed.hasPrefix("简介：") || trimmed.hasPrefix("简介:") {
                        let body = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespacesAndNewlines)
                        if !body.isEmpty { introText = body }
                    } else if trimmed.hasPrefix("标签：") || trimmed.hasPrefix("标签:") {
                        let tags = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespacesAndNewlines)
                        if !tags.isEmpty { tagsText = tags }
                    }
                }
                if introText == nil {
                    introText = normalizedTooltip
                }
            }

            let compactType = typeText
                .replacingOccurrences(of: "原创-", with: "")
                .replacingOccurrences(of: "-", with: ",")
            var kindParts: [String] = []
            if !compactType.isEmpty { kindParts.append(compactType) }
            if !progressText.isEmpty { kindParts.append(progressText) }
            if let tagsText, !tagsText.isEmpty {
                let topTags = tagsText.split(whereSeparator: \.isWhitespace).prefix(3).joined(separator: ",")
                if !topTags.isEmpty { kindParts.append(topTags) }
            }

            var book = SearchBook(
                bookURL: bookURL,
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: rawName,
                author: author
            )
            book.kind = kindParts.isEmpty ? kindTitle : kindParts.joined(separator: ",")
            book.wordCount = wordCountText.isEmpty ? nil : wordCountText
            book.intro = introText
            book.originOrder = Int.max - 1
            books.append(book)
        }
        return books
    }

    public static func parseAppChannelJSON(_ data: Data, kindTitle: String) -> [SearchBook] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let blocks = root["data"] as? [[String: Any]] else { return [] }
        var books: [SearchBook] = []
        var seenIDs = Set<String>()

        for block in blocks {
            let channelName = (block["channelName"] as? String) ?? kindTitle
            guard let items = block["data"] as? [[String: Any]] else { continue }
            for item in items {
                let novelID = String(describing: item["novelId"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let name = ((item["novelName"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !novelID.isEmpty, novelID != "<null>", !name.isEmpty, seenIDs.insert(novelID).inserted else { continue }
                let author = ((item["authorName"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let intro = ((item["novelIntroShort"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let cover = ((item["cover"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let step = String(describing: item["novelStep"] ?? "")
                let statusStr = step == "2" ? "完结" : (step == "1" ? "连载" : "")
                let wordCount = (item["novelSizeformat"] as? String)
                    ?? (item["novelSize"] as? String)
                    ?? (item["novelSize"] as? NSNumber)?.stringValue
                let novelClass = ((item["novelClass"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

                var kindParts: [String] = []
                if !novelClass.isEmpty { kindParts.append(novelClass) }
                if !statusStr.isEmpty { kindParts.append(statusStr) }
                if !channelName.isEmpty { kindParts.append(channelName) }

                var book = SearchBook(
                    bookURL: "https://www.jjwxc.net/onebook.php?novelid=\(novelID)",
                    origin: virtualSourceURL,
                    originName: virtualSourceName,
                    type: 0,
                    name: name,
                    author: author
                )
                book.coverURL = cover.hasPrefix("http") ? cover : nil
                book.intro = intro.isEmpty ? nil : intro
                book.wordCount = wordCount
                book.kind = kindParts.joined(separator: ",")
                book.originOrder = Int.max - 1
                books.append(book)
            }
        }
        return books
    }
}

public struct RecommendationAggregator: Sendable {
    private let exploreService: BookExploreService
    private let jinjiangProvider: JinjiangRankingProvider?
    private let maxConcurrent: Int
    private let perSourceTimeout: TimeInterval
    private let hardDeadline: TimeInterval

    public init(
        exploreService: BookExploreService = .init(),
        jinjiangProvider: JinjiangRankingProvider? = nil,
        maxConcurrent: Int = 48,
        perSourceTimeout: TimeInterval = 5.0,
        hardDeadline: TimeInterval = 7.0
    ) {
        self.exploreService = exploreService
        self.jinjiangProvider = jinjiangProvider
        self.maxConcurrent = max(maxConcurrent, 1)
        self.perSourceTimeout = perSourceTimeout
        self.hardDeadline = hardDeadline
    }

    public func fetchCategory(
        _ category: RecommendationCategory,
        sources: [BookSource],
        page: Int = 1,
        onProgress: (@Sendable (RecommendationProgress) -> Void)? = nil
    ) async -> RecommendationCategorySnapshot {
        let targetPage = max(page, 1)
        let allEntries = RecommendationTaxonomy.matchedEntries(for: category, from: sources)
        let entries: [RecommendationSourceEntry]
        if targetPage > 1 {
            let paginated = allEntries.filter(\.supportsPagination)
            entries = paginated.isEmpty ? allEntries : paginated
        } else {
            entries = allEntries
        }
        let usesJinjiang = jinjiangProvider != nil && JinjiangRankingProvider.supports(category)
        let total = entries.count + (usesJinjiang ? 1 : 0)
        guard total > 0 else {
            return RecommendationCategorySnapshot(
                categoryID: category.id,
                updatedAt: Date(),
                books: [],
                attemptedSourceCount: 0,
                succeededSourceCount: 0,
                currentPage: targetPage
            )
        }

        let concurrency = min(maxConcurrent, max(entries.count, 1))
        var completed = 0
        var succeeded = 0
        var collected: [(entry: RecommendationSourceEntry, books: [SearchBook])] = []
        collected.reserveCapacity(total)

        await withTaskGroup(of: (RecommendationSourceEntry, [SearchBook]).self) { group in
            var nextIndex = 0

            if let jj = jinjiangProvider, JinjiangRankingProvider.supports(category) {
                let jjEntry = RecommendationSourceEntry(
                    source: JinjiangRankingProvider.virtualSource(),
                    kind: ExploreKind(title: "晋江\(category.title)", url: JinjiangRankingProvider.virtualSourceURL),
                    specificity: 3
                )
                group.addTask {
                    let books = await jj.fetch(category: category, page: targetPage)
                    return (jjEntry, books)
                }
            }

            func enqueueNext() {
                guard !Task.isCancelled, nextIndex < entries.count else { return }
                let entry = entries[nextIndex]
                nextIndex += 1
                group.addTask {
                    let books = await fetchEntryWithDeadline(entry, page: targetPage)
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
            succeededSourceCount: succeeded,
            currentPage: targetPage
        )
    }

    private func fetchEntryWithDeadline(_ entry: RecommendationSourceEntry, page: Int) async -> [SearchBook] {
        let service = exploreService
        let timeout = perSourceTimeout
        let deadline = hardDeadline
        return await withTaskGroup(of: [SearchBook]?.self) { group in
            group.addTask {
                let outcome = await service.explore(
                    source: entry.source,
                    kind: entry.kind,
                    page: page,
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
            var isJinjiangRanked: Bool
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
            let isJinjiang = sourceURL == JinjiangRankingProvider.virtualSourceURL
            let order = isJinjiang ? (Int.max - 1) : entry.source.customOrder

            for book in rawBooks {
                let cleanName = cleanDisplayTitle(book.name)
                let rawAuthor = book.author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? (BookSourceSwitchService.extractTrailingAuthor(from: book.name) ?? "")
                    : book.author
                let cleanAuthor = cleanDisplayAuthor(rawAuthor)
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
                    if isJinjiang { existing.isJinjiangRanked = true }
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
                    let existingIsVirtual = existing.primaryOrigin.sourceURL == JinjiangRankingProvider.virtualSourceURL
                    if !isJinjiang && (existingIsVirtual || order < existing.bestOrder) {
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
                        isJinjiangRanked: isJinjiang,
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
            if orphan.isJinjiangRanked { target.isJinjiangRanked = true }
            for (srcURL, origin) in orphan.originsBySource where target.originsBySource[srcURL] == nil {
                target.originsBySource[srcURL] = origin
            }
            if target.primaryOrigin.sourceURL == JinjiangRankingProvider.virtualSourceURL,
               orphan.primaryOrigin.sourceURL != JinjiangRankingProvider.virtualSourceURL {
                target.primaryOrigin = orphan.primaryOrigin
                target.bestOrder = orphan.bestOrder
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
                let lVirt = lhs.sourceURL == JinjiangRankingProvider.virtualSourceURL
                let rVirt = rhs.sourceURL == JinjiangRankingProvider.virtualSourceURL
                if lVirt != rVirt { return !lVirt }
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
                isJinjiangRanked: bucket.isJinjiangRanked,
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

    private static let wanNumberRegex = try! NSRegularExpression(pattern: #"(\d+(?:\.\d+)?)\s*万"#)
    private static let pureDigitsRegex = try! NSRegularExpression(pattern: #"^(\d+)(?:字)?$"#)
    private static let bareWanRegex = try! NSRegularExpression(pattern: #"(\d+(?:\.\d+)?)\s*万\s*字?"#)
    private static let strictWanRegex = try! NSRegularExpression(pattern: #"(?:字数[:：]?\s*(\d+(?:\.\d+)?)\s*万|(\d+(?:\.\d+)?)\s*万\s*字)"#)
    private static let explicitDigitsRegex = try! NSRegularExpression(pattern: #"字数[:：]?\s*(\d{4,9})"#)

    private static func parseWordCountString(_ raw: String) -> (display: String, estimate: Double)? {
        let cleaned = raw
            .replacingOccurrences(of: "字数：", with: "")
            .replacingOccurrences(of: "字数:", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }

        if let wan = firstMatch(wanNumberRegex, in: cleaned), let value = Double(wan), value > 0 {
            let formatted = value.truncatingRemainder(dividingBy: 1) == 0
                ? "\(Int(value))万字"
                : String(format: "%.1f万字", value)
            return (formatted, value * 10_000)
        }
        if let pure = firstMatch(pureDigitsRegex, in: cleaned), let count = Double(pure), count >= 1_000 {
            if count >= 10_000 {
                return (formatWanCount(count), count)
            }
            return ("\(Int(count))字", count)
        }
        return findEmbeddedWordCount(in: cleaned, allowBareWan: true)
    }

    private static func findEmbeddedWordCount(in text: String, allowBareWan: Bool) -> (display: String, estimate: Double)? {
        let wanRegex = allowBareWan ? bareWanRegex : strictWanRegex
        if let wan = firstNonEmptyCapture(wanRegex, in: text), let value = Double(wan), value > 0, value < 100_000 {
            let formatted = value.truncatingRemainder(dividingBy: 1) == 0
                ? "\(Int(value))万字"
                : String(format: "%.1f万字", value)
            return (formatted, value * 10_000)
        }
        if let explicit = firstMatch(explicitDigitsRegex, in: text), let count = Double(explicit), count >= 1_000 {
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

    private static func firstNonEmptyCapture(_ regex: NSRegularExpression, in text: String) -> String? {
        guard let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        for index in 1..<match.numberOfRanges {
            let nsRange = match.range(at: index)
            if nsRange.location != NSNotFound, let range = Range(nsRange, in: text) {
                let value = String(text[range])
                if !value.isEmpty { return value }
            }
        }
        return nil
    }

    private static func firstMatch(_ regex: NSRegularExpression, in text: String) -> String? {
        guard let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: text) else { return nil }
        return String(text[range])
    }

    private static func cleanDisplayTitle(_ raw: String) -> String {
        BookSourceSwitchService.cleanBookTitle(raw)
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

    public static func validCoverURL(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") else { return nil }
        let lower = trimmed.lowercased()
        if lower.contains("nocover") || lower.contains("nopic") || lower.contains("default.jpg") {
            return nil
        }
        return trimmed
    }

    public static func validIntro(_ raw: String?) -> String? {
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

    public static func canonicalBookKey(name: String, author: String) -> String {
        let normName = normalizedToken(cleanDisplayTitle(name))
        let normAuthor = normalizedToken(cleanDisplayAuthor(author))
        return "\(normName)\u{0}\(normAuthor)"
    }

    public static func normalizedBookToken(_ value: String) -> String {
        normalizedToken(value)
    }

    public static func cleanedTitle(_ raw: String) -> String {
        cleanDisplayTitle(raw)
    }

    public static func cleanedAuthor(_ raw: String) -> String {
        cleanDisplayAuthor(raw)
    }

    public static func mergeSnapshots(
        existing: RecommendationCategorySnapshot,
        incoming: RecommendationCategorySnapshot
    ) -> (merged: RecommendationCategorySnapshot, newlyAddedIDs: Set<String>) {
        var booksByID: [String: RecommendedBook] = [:]
        var orderedIDs: [String] = []
        var authoredIDsByTitle: [String: [String]] = [:]

        for book in existing.books {
            booksByID[book.id] = book
            orderedIDs.append(book.id)
            let normTitle = normalizedToken(cleanDisplayTitle(book.name))
            let normAuthor = normalizedToken(cleanDisplayAuthor(book.author))
            if !normTitle.isEmpty, !normAuthor.isEmpty {
                authoredIDsByTitle[normTitle, default: []].append(book.id)
            }
        }

        let existingIDs = Set(orderedIDs)
        var newlyAddedIDs = Set<String>()

        for item in incoming.books {
            var targetID = item.id
            if booksByID[targetID] == nil {
                let normTitle = normalizedToken(cleanDisplayTitle(item.name))
                let normAuthor = normalizedToken(cleanDisplayAuthor(item.author))
                if normAuthor.isEmpty,
                   let candidates = authoredIDsByTitle[normTitle],
                   candidates.count == 1 {
                    targetID = candidates[0]
                }
            }

            if var current = booksByID[targetID] {
                if item.isJinjiangRanked { current.isJinjiangRanked = true }
                var originsByURL = Dictionary(
                    current.candidateOrigins.map { ($0.sourceURL, $0) },
                    uniquingKeysWith: { first, _ in first }
                )
                for origin in item.candidateOrigins where originsByURL[origin.sourceURL] == nil {
                    originsByURL[origin.sourceURL] = origin
                }
                let currentIsVirtual = current.primaryOrigin.sourceURL == JinjiangRankingProvider.virtualSourceURL
                let incomingIsVirtual = item.primaryOrigin.sourceURL == JinjiangRankingProvider.virtualSourceURL
                if !incomingIsVirtual && (currentIsVirtual || item.sourceOrder < current.sourceOrder) {
                    current.sourceOrder = item.sourceOrder
                    current.primaryOrigin = item.primaryOrigin
                }
                var mergedOrigins = Array(originsByURL.values)
                mergedOrigins.sort { lhs, rhs in
                    if lhs.sourceURL == current.primaryOrigin.sourceURL { return true }
                    if rhs.sourceURL == current.primaryOrigin.sourceURL { return false }
                    let lVirt = lhs.sourceURL == JinjiangRankingProvider.virtualSourceURL
                    let rVirt = rhs.sourceURL == JinjiangRankingProvider.virtualSourceURL
                    if lVirt != rVirt { return !lVirt }
                    return lhs.sourceName.localizedStandardCompare(rhs.sourceName) == .orderedAscending
                }
                current.candidateOrigins = mergedOrigins
                if current.coverURL == nil { current.coverURL = item.coverURL }
                if let incomingIntro = item.intro, incomingIntro.count > (current.intro?.count ?? 0) {
                    current.intro = incomingIntro
                }
                if current.latestChapterTitle == nil { current.latestChapterTitle = item.latestChapterTitle }
                if current.kind == nil { current.kind = item.kind }
                if item.estimatedWordCount > current.estimatedWordCount {
                    current.wordCount = item.wordCount
                }
                if current.serialStatus == .unknown && item.serialStatus != .unknown {
                    current.serialStatus = item.serialStatus
                }
                booksByID[targetID] = current
            } else {
                booksByID[item.id] = item
                orderedIDs.append(item.id)
                if !existingIDs.contains(item.id) {
                    newlyAddedIDs.insert(item.id)
                }
                let normTitle = normalizedToken(cleanDisplayTitle(item.name))
                let normAuthor = normalizedToken(cleanDisplayAuthor(item.author))
                if !normTitle.isEmpty, !normAuthor.isEmpty {
                    authoredIDsByTitle[normTitle, default: []].append(item.id)
                }
            }
        }

        let combined = orderedIDs.compactMap { booksByID[$0] }.sorted { lhs, rhs in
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

        let snapshot = RecommendationCategorySnapshot(
            categoryID: existing.categoryID,
            updatedAt: incoming.updatedAt,
            books: combined,
            attemptedSourceCount: incoming.attemptedSourceCount,
            succeededSourceCount: incoming.succeededSourceCount,
            currentPage: max(existing.currentPage, incoming.currentPage),
            latestBatchBookIDs: newlyAddedIDs
        )
        return (snapshot, newlyAddedIDs)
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

public enum RecommendationUpdatePhase: String, Equatable, Sendable {
    case idle
    case fetchingSources
    case verifyingBooks
}

public struct RecommendationVerificationProgress: Sendable, Equatable {
    public let categoryID: String
    public let phase: RecommendationUpdatePhase
    public let completedSources: Int
    public let totalSources: Int
    public let succeededSources: Int
    public let processedBooks: Int
    public let totalCandidates: Int
    public let verifiedBooks: Int
    public let discardedBooks: Int
    public let timedOutBooks: Int
    public let trippedSources: Int

    public init(
        categoryID: String,
        phase: RecommendationUpdatePhase,
        completedSources: Int,
        totalSources: Int,
        succeededSources: Int,
        processedBooks: Int,
        totalCandidates: Int,
        verifiedBooks: Int,
        discardedBooks: Int,
        timedOutBooks: Int = 0,
        trippedSources: Int
    ) {
        self.categoryID = categoryID
        self.phase = phase
        self.completedSources = completedSources
        self.totalSources = totalSources
        self.succeededSources = succeededSources
        self.processedBooks = processedBooks
        self.totalCandidates = totalCandidates
        self.verifiedBooks = verifiedBooks
        self.discardedBooks = discardedBooks
        self.timedOutBooks = timedOutBooks
        self.trippedSources = trippedSources
    }
}

public struct VerifiedRecommendationBook: Sendable {
    public let recommendedBook: RecommendedBook
    public let resolvedBook: Book?
    public let source: BookSource
    public let chapters: [BookChapter]
    public let isCompleteTOC: Bool
    public let usedCache: Bool

    public init(
        recommendedBook: RecommendedBook,
        resolvedBook: Book?,
        source: BookSource,
        chapters: [BookChapter],
        isCompleteTOC: Bool,
        usedCache: Bool
    ) {
        self.recommendedBook = recommendedBook
        self.resolvedBook = resolvedBook
        self.source = source
        self.chapters = chapters
        self.isCompleteTOC = isCompleteTOC
        self.usedCache = usedCache
    }
}

public enum RecommendationVerificationEvent: Sendable {
    case verified(VerifiedRecommendationBook)
    case discarded(bookID: String, failedSourceURLs: [String], timedOut: Bool)
    case progress(RecommendationVerificationProgress)
}

private final class AsyncSlotLimiter: @unchecked Sendable {
    private let limit: Int
    private let lock = NSLock()
    private var active = 0
    private var waiters: [(id: UUID, continuation: CheckedContinuation<Void, Error>)] = []

    init(limit: Int) {
        self.limit = max(limit, 1)
    }

    func withPermit<T: Sendable>(_ operation: @Sendable () async throws -> T) async throws -> T {
        try await acquire()
        defer { release() }
        return try await operation()
    }

    private func acquire() async throws {
        try Task.checkCancellation()
        if tryAcquireImmediately() {
            return
        }

        let id = UUID()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                enqueueOrAcquire(id: id, continuation: continuation)
            }
        } onCancel: {
            cancelWaiter(id: id)
        }
    }

    private func tryAcquireImmediately() -> Bool {
        lock.withLock {
            guard active < limit else { return false }
            active += 1
            return true
        }
    }

    private func enqueueOrAcquire(id: UUID, continuation: CheckedContinuation<Void, Error>) {
        enum Action { case cancel, grant, queued }
        let action: Action = lock.withLock {
            if Task.isCancelled { return .cancel }
            if active < limit {
                active += 1
                return .grant
            }
            waiters.append((id, continuation))
            return .queued
        }
        switch action {
        case .cancel:
            continuation.resume(throwing: CancellationError())
        case .grant:
            continuation.resume()
        case .queued:
            break
        }
    }

    private func cancelWaiter(id: UUID) {
        let removed: CheckedContinuation<Void, Error>? = lock.withLock {
            waiters.firstIndex(where: { $0.id == id }).map { waiters.remove(at: $0).continuation }
        }
        removed?.resume(throwing: CancellationError())
    }

    private func release() {
        let next: CheckedContinuation<Void, Error>? = lock.withLock {
            if !waiters.isEmpty {
                return waiters.removeFirst().continuation
            }
            active = max(active - 1, 0)
            return nil
        }
        next?.resume()
    }
}

private final class HostConcurrencyLimiter: @unchecked Sendable {
    private let maxPerHost: Int
    private let lock = NSLock()
    private var limitersByHost: [String: AsyncSlotLimiter] = [:]

    init(maxPerHost: Int = 2) {
        self.maxPerHost = max(maxPerHost, 1)
    }

    func withPermit<T: Sendable>(for urlString: String, _ operation: @Sendable () async throws -> T) async throws -> T {
        let host = URL(string: urlString)?.host?.lowercased() ?? urlString
        let limiter = limiterForHost(host)
        return try await limiter.withPermit(operation)
    }

    private func limiterForHost(_ host: String) -> AsyncSlotLimiter {
        lock.withLock {
            if let existing = limitersByHost[host] {
                return existing
            }
            let created = AsyncSlotLimiter(limit: maxPerHost)
            limitersByHost[host] = created
            return created
        }
    }
}

private enum ProbeFailureKind: Sendable {
    case hardRuleOrEmpty
    case timeout
}

private final class VerificationCircuitBreaker: @unchecked Sendable {
    /// Weighted failure score threshold: hard rule/404 failure adds +2 (trips after 2 failures),
    /// transient network timeout adds +1 (trips only after 4 consecutive timeouts with 0 successes).
    private let weightThreshold: Int
    private let lock = NSLock()
    private var successes: [String: Int] = [:]
    private var hardPoints: [String: Int] = [:]
    private var timeoutPoints: [String: Int] = [:]

    init(hardFailureThreshold: Int = 2) {
        self.weightThreshold = max(hardFailureThreshold, 1) * 2
    }

    func isTripped(_ sourceURL: String) -> Bool {
        lock.withLock {
            let totalWeight = hardPoints[sourceURL, default: 0] + timeoutPoints[sourceURL, default: 0]
            return totalWeight >= weightThreshold && successes[sourceURL, default: 0] == 0
        }
    }

    func wasTrippedByTimeout(_ sourceURL: String) -> Bool {
        lock.withLock {
            let h = hardPoints[sourceURL, default: 0]
            let t = timeoutPoints[sourceURL, default: 0]
            return (h + t) >= weightThreshold && successes[sourceURL, default: 0] == 0 && t > h
        }
    }

    func liveSuccessCount(_ sourceURL: String) -> Int {
        lock.withLock {
            successes[sourceURL, default: 0]
        }
    }

    func recordSuccess(_ sourceURL: String) {
        lock.withLock {
            successes[sourceURL, default: 0] += 1
        }
    }

    func recordFailure(_ sourceURL: String, kind: ProbeFailureKind) {
        lock.withLock {
            switch kind {
            case .hardRuleOrEmpty:
                hardPoints[sourceURL, default: 0] += 2
            case .timeout:
                timeoutPoints[sourceURL, default: 0] += 1
            }
        }
    }

    func trippedCount() -> Int {
        lock.withLock {
            let allKeys = Set(hardPoints.keys).union(timeoutPoints.keys)
            return allKeys.reduce(0) { count, key in
                let totalWeight = hardPoints[key, default: 0] + timeoutPoints[key, default: 0]
                let tripped = totalWeight >= weightThreshold && successes[key, default: 0] == 0
                return count + (tripped ? 1 : 0)
            }
        }
    }
}

public struct RecommendationSourceVerifier: Sendable {
    private let bookService: NetworkBookService
    private let searchService: BookSearchService
    private let maxConcurrent: Int
    private let maxPerHost: Int
    private let maxConcurrentFallbackSearches: Int
    private let maxKnownOriginsPerBook: Int
    private let maxFallbackSearchSources: Int
    private let probeHardDeadline: TimeInterval
    private let fallbackHardDeadline: TimeInterval
    private let cacheTTL: TimeInterval
    private let fullTOCPreloadCount: Int
    private let fastVerifyChapterLimit: Int

    public init(
        bookService: NetworkBookService = .init(timeoutCap: 4.5),
        searchService: BookSearchService = .init(),
        maxConcurrent: Int = 36,
        maxPerHost: Int = 2,
        maxConcurrentFallbackSearches: Int = 6,
        maxKnownOriginsPerBook: Int = 3,
        maxFallbackSearchSources: Int = 10,
        probeHardDeadline: TimeInterval = 6.0,
        fallbackHardDeadline: TimeInterval = 7.0,
        cacheTTL: TimeInterval = 72 * 3600,
        fullTOCPreloadCount: Int = 60,
        fastVerifyChapterLimit: Int = 5
    ) {
        self.bookService = bookService
        self.searchService = searchService
        self.maxConcurrent = max(maxConcurrent, 1)
        self.maxPerHost = max(maxPerHost, 1)
        self.maxConcurrentFallbackSearches = max(maxConcurrentFallbackSearches, 1)
        self.maxKnownOriginsPerBook = max(maxKnownOriginsPerBook, 1)
        self.maxFallbackSearchSources = max(maxFallbackSearchSources, 0)
        self.probeHardDeadline = max(probeHardDeadline, 0.1)
        self.fallbackHardDeadline = max(fallbackHardDeadline, 0.5)
        self.cacheTTL = max(cacheTTL, 0)
        self.fullTOCPreloadCount = max(fullTOCPreloadCount, 0)
        self.fastVerifyChapterLimit = max(fastVerifyChapterLimit, 1)
    }

    public static func hasPaginatedTOC(_ source: BookSource) -> Bool {
        guard let next = source.ruleToc?.nextTocUrl?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            return false
        }
        return !next.isEmpty
    }

    public static func expectedProbeSteps(for source: BookSource) -> Int {
        let hasSeparateTOC = !(source.ruleBookInfo?.tocUrl?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        let paginated = hasPaginatedTOC(source)
        return 1 + (hasSeparateTOC ? 1 : 0) + (paginated ? 1 : 0)
    }

    public func effectiveProbeDeadline(for source: BookSource) -> TimeInterval {
        let steps = Self.expectedProbeSteps(for: source)
        if steps >= 3 { return probeHardDeadline * 1.9 }
        if steps == 2 { return probeHardDeadline * 1.5 }
        return probeHardDeadline
    }

    public func verifyBooksStream(
        categoryID: String,
        candidates: [RecommendedBook],
        sources: [BookSource],
        resolvedOrigins: [String: ResolvedBookOrigin] = [:],
        sourceHealth: [String: SourceHealthRecord] = [:],
        completedSources: Int = 0,
        totalSources: Int = 0,
        succeededSources: Int = 0,
        now: Date = Date()
    ) -> AsyncStream<RecommendationVerificationEvent> {
        let enabledByURL = Dictionary(
            sources
                .filter { $0.enabled && $0.bookSourceType == 0 && $0.bookSourceUrl != LocalBookstoreCatalog.sourceURL }
                .map { ($0.bookSourceUrl, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let fastSearchPool = Self.buildFastSearchPool(
            sources: Array(enabledByURL.values),
            sourceHealth: sourceHealth,
            limit: maxFallbackSearchSources,
            now: now
        )
        let topPreloadIDs = Set(candidates.prefix(fullTOCPreloadCount).map(\.id))
        let ordered = Self.prioritizeCandidates(
            candidates,
            enabledByURL: enabledByURL,
            resolvedOrigins: resolvedOrigins,
            cacheTTL: cacheTTL,
            now: now
        )
        let verifier = self

        return AsyncStream { continuation in
            let task = Task {
                let total = ordered.count
                guard total > 0 else {
                    continuation.finish()
                    return
                }

                let hostLimiter = HostConcurrencyLimiter(maxPerHost: verifier.maxPerHost)
                let fallbackLimiter = AsyncSlotLimiter(limit: verifier.maxConcurrentFallbackSearches)
                let circuitBreaker = VerificationCircuitBreaker(hardFailureThreshold: 2)
                var processed = 0
                var verifiedCount = 0
                var discardedCount = 0
                var timedOutCount = 0

                continuation.yield(.progress(RecommendationVerificationProgress(
                    categoryID: categoryID,
                    phase: .verifyingBooks,
                    completedSources: completedSources,
                    totalSources: totalSources,
                    succeededSources: succeededSources,
                    processedBooks: 0,
                    totalCandidates: total,
                    verifiedBooks: 0,
                    discardedBooks: 0,
                    timedOutBooks: 0,
                    trippedSources: 0
                )))

                await withTaskGroup(of: SingleBookResult.self) { group in
                    var nextIndex = 0
                    let concurrency = min(verifier.maxConcurrent, total)

                    func enqueueNext() {
                        guard !Task.isCancelled, nextIndex < total else { return }
                        let candidate = ordered[nextIndex]
                        let preloadFullTOC = topPreloadIDs.contains(candidate.id)
                        nextIndex += 1
                        group.addTask {
                            if Task.isCancelled { return .cancelled }
                            return await verifier.verifySingleBook(
                                candidate,
                                preloadFullTOC: preloadFullTOC,
                                enabledByURL: enabledByURL,
                                resolvedOrigins: resolvedOrigins,
                                sourceHealth: sourceHealth,
                                fastSearchPool: fastSearchPool,
                                hostLimiter: hostLimiter,
                                fallbackLimiter: fallbackLimiter,
                                circuitBreaker: circuitBreaker,
                                now: now
                            )
                        }
                    }

                    for _ in 0..<concurrency {
                        enqueueNext()
                    }

                    while let outcome = await group.next() {
                        switch outcome {
                        case .verified(let item):
                            processed += 1
                            verifiedCount += 1
                            continuation.yield(.verified(item))
                        case .discarded(let bookID, let failedURLs, let timedOut):
                            processed += 1
                            discardedCount += 1
                            if timedOut { timedOutCount += 1 }
                            continuation.yield(.discarded(bookID: bookID, failedSourceURLs: failedURLs, timedOut: timedOut))
                        case .cancelled:
                            break
                        }

                        continuation.yield(.progress(RecommendationVerificationProgress(
                            categoryID: categoryID,
                            phase: .verifyingBooks,
                            completedSources: completedSources,
                            totalSources: totalSources,
                            succeededSources: succeededSources,
                            processedBooks: processed,
                            totalCandidates: total,
                            verifiedBooks: verifiedCount,
                            discardedBooks: discardedCount,
                            timedOutBooks: timedOutCount,
                            trippedSources: circuitBreaker.trippedCount()
                        )))

                        if Task.isCancelled {
                            group.cancelAll()
                            break
                        }
                        enqueueNext()
                    }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    private enum SingleBookResult: Sendable {
        case verified(VerifiedRecommendationBook)
        case discarded(String, [String], Bool)
        case cancelled
    }

    private static func isTimeoutFailure(_ report: BookDetailAndChaptersReport?) -> Bool {
        guard let report else { return true }
        return report.diagnostics.contains { diag in
            let code = diag.code.lowercased()
            let msg = diag.message.lowercased()
            return code.contains("timeout")
                || msg.contains("timed out")
                || msg.contains("timeout")
                || msg.contains("-1001")
                || msg.contains("超时")
        }
    }

    private func verifySingleBook(
        _ book: RecommendedBook,
        preloadFullTOC: Bool,
        enabledByURL: [String: BookSource],
        resolvedOrigins: [String: ResolvedBookOrigin],
        sourceHealth: [String: SourceHealthRecord],
        fastSearchPool: [BookSource],
        hostLimiter: HostConcurrencyLimiter,
        fallbackLimiter: AsyncSlotLimiter,
        circuitBreaker: VerificationCircuitBreaker,
        now: Date
    ) async -> SingleBookResult {
        if Task.isCancelled { return .cancelled }

        // 1. 72h positive cache fast path (0 network requests)
        if cacheTTL > 0,
           let saved = resolvedOrigins[book.id],
           now.timeIntervalSince(saved.updatedAt) < cacheTTL,
           let liveSource = enabledByURL[saved.sourceURL],
           !circuitBreaker.isTripped(saved.sourceURL) {
            let promotedOrigin = RecommendationOrigin(
                sourceURL: saved.sourceURL,
                sourceName: liveSource.bookSourceName,
                bookURL: saved.bookURL,
                kindTitle: book.primaryOrigin.kindTitle
            )
            let updatedBook = Self.promotingOrigin(promotedOrigin, on: book)
            return .verified(VerifiedRecommendationBook(
                recommendedBook: updatedBook,
                resolvedBook: nil,
                source: liveSource,
                chapters: [],
                isCompleteTOC: false,
                usedCache: true
            ))
        }

        // 2. Try known real candidate origins ordered by live health -> single-page TOC -> historical health -> source order
        var seenOriginURLs = Set<String>()
        let realOrigins = ([book.primaryOrigin] + book.candidateOrigins)
            .filter {
                $0.sourceURL != JinjiangRankingProvider.virtualSourceURL
                    && enabledByURL[$0.sourceURL] != nil
                    && seenOriginURLs.insert($0.sourceURL).inserted
            }
            .sorted { lhs, rhs in
                let ll = circuitBreaker.liveSuccessCount(lhs.sourceURL)
                let rl = circuitBreaker.liveSuccessCount(rhs.sourceURL)
                if (ll > 0) != (rl > 0) { return ll > 0 }
                let lPaginated = enabledByURL[lhs.sourceURL].map(Self.hasPaginatedTOC) ?? true
                let rPaginated = enabledByURL[rhs.sourceURL].map(Self.hasPaginatedTOC) ?? true
                if lPaginated != rPaginated { return !lPaginated }
                let lh = sourceHealth[lhs.sourceURL]?.priorityScore(now: now) ?? 0
                let rh = sourceHealth[rhs.sourceURL]?.priorityScore(now: now) ?? 0
                if lh != rh { return lh > rh }
                let lo = enabledByURL[lhs.sourceURL]?.customOrder ?? Int.max
                let ro = enabledByURL[rhs.sourceURL]?.customOrder ?? Int.max
                return lo < ro
            }

        var failedURLs: [String] = []
        var triedSources = Set<String>()
        var hadTimeout = false

        for origin in realOrigins.prefix(maxKnownOriginsPerBook) {
            if Task.isCancelled { return .cancelled }
            guard let source = enabledByURL[origin.sourceURL] else { continue }
            if circuitBreaker.isTripped(source.bookSourceUrl) {
                if circuitBreaker.wasTrippedByTimeout(source.bookSourceUrl) {
                    hadTimeout = true
                }
                continue
            }
            triedSources.insert(source.bookSourceUrl)

            let searchBook = book.toSearchBook(using: origin)
            let report = await probeOriginWithLimiter(
                searchBook: searchBook,
                source: source,
                preloadFullTOC: preloadFullTOC,
                hostLimiter: hostLimiter
            )
            if Task.isCancelled { return .cancelled }

            if let report, report.isUsable,
               !report.diagnostics.contains(where: { $0.code == "toc.cancelled" }) {
                circuitBreaker.recordSuccess(source.bookSourceUrl)
                let enriched = Self.enrichVerifiedBook(
                    book,
                    verifiedOrigin: origin,
                    detailBook: report.book,
                    chapters: report.chapters
                )
                return .verified(VerifiedRecommendationBook(
                    recommendedBook: enriched,
                    resolvedBook: report.book,
                    source: source,
                    chapters: report.chapters,
                    isCompleteTOC: report.isCompleteTOC,
                    usedCache: false
                ))
            } else {
                let isTimeout = Self.isTimeoutFailure(report)
                if isTimeout { hadTimeout = true }
                circuitBreaker.recordFailure(source.bookSourceUrl, kind: isTimeout ? .timeout : .hardRuleOrEmpty)
                failedURLs.append(source.bookSourceUrl)
            }
        }

        // 3. Fast-search fallback pool ONLY for high-value titles (Jinjiang-ranked or multi-source books).
        // Single-source non-Jinjiang books whose sole source failed are discarded immediately to avoid stalling the queue.
        let allowFallbackSearch = book.isJinjiangRanked || book.recommendCount >= 2
        guard allowFallbackSearch else {
            return Task.isCancelled ? .cancelled : .discarded(book.id, failedURLs, hadTimeout)
        }

        let remainingSearchSources = fastSearchPool.filter {
            !triedSources.contains($0.bookSourceUrl) && !circuitBreaker.isTripped($0.bookSourceUrl)
        }
        guard !Task.isCancelled, !remainingSearchSources.isEmpty else {
            return Task.isCancelled ? .cancelled : .discarded(book.id, failedURLs, hadTimeout)
        }

        let fallbackResult: VerifiedRecommendationBook?
        do {
            fallbackResult = try await fallbackLimiter.withPermit {
                await searchFallbackWithDeadline(
                    book: book,
                    preloadFullTOC: preloadFullTOC,
                    sources: remainingSearchSources,
                    enabledByURL: enabledByURL,
                    hostLimiter: hostLimiter,
                    circuitBreaker: circuitBreaker
                )
            }
        } catch {
            return .cancelled
        }

        if Task.isCancelled { return .cancelled }
        if let verified = fallbackResult {
            return .verified(verified)
        }
        return .discarded(book.id, failedURLs, hadTimeout)
    }

    private func probeOriginWithLimiter(
        searchBook: SearchBook,
        source: BookSource,
        preloadFullTOC: Bool,
        hostLimiter: HostConcurrencyLimiter
    ) async -> BookDetailAndChaptersReport? {
        let service = bookService
        let deadline = effectiveProbeDeadline(for: source)
        let paginated = Self.hasPaginatedTOC(source)
        let maxTocPages = paginated ? 2 : 1
        let maxChapters: Int? = (preloadFullTOC && !paginated) ? nil : fastVerifyChapterLimit
        do {
            return try await hostLimiter.withPermit(for: searchBook.bookURL) {
                await withTaskGroup(of: BookDetailAndChaptersReport?.self) { group in
                    group.addTask {
                        await service.loadDetailAndChapters(
                            searchBook: searchBook,
                            source: source,
                            maxTocPages: maxTocPages,
                            maxChaptersToParse: maxChapters
                        )
                    }
                    group.addTask {
                        try? await Task.sleep(nanoseconds: UInt64(deadline * 1_000_000_000))
                        return nil
                    }
                    let first = await group.next() ?? nil
                    group.cancelAll()
                    return first
                }
            }
        } catch {
            return nil
        }
    }

    private func searchFallbackWithDeadline(
        book: RecommendedBook,
        preloadFullTOC: Bool,
        sources: [BookSource],
        enabledByURL: [String: BookSource],
        hostLimiter: HostConcurrencyLimiter,
        circuitBreaker: VerificationCircuitBreaker
    ) async -> VerifiedRecommendationBook? {
        let deadline = fallbackHardDeadline
        return await withTaskGroup(of: VerifiedRecommendationBook?.self) { group in
            group.addTask {
                await searchFallbackFirstValid(
                    book: book,
                    preloadFullTOC: preloadFullTOC,
                    sources: sources,
                    enabledByURL: enabledByURL,
                    hostLimiter: hostLimiter,
                    circuitBreaker: circuitBreaker
                )
            }
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(deadline * 1_000_000_000))
                return nil
            }
            let first = await group.next() ?? nil
            group.cancelAll()
            return first
        }
    }

    private func searchFallbackFirstValid(
        book: RecommendedBook,
        preloadFullTOC: Bool,
        sources: [BookSource],
        enabledByURL: [String: BookSource],
        hostLimiter: HostConcurrencyLimiter,
        circuitBreaker: VerificationCircuitBreaker
    ) async -> VerifiedRecommendationBook? {
        let cleanTitle = BookSourceSwitchService.cleanBookTitle(book.name)
        let query = cleanTitle.isEmpty ? book.name : cleanTitle
        let targetName = RecommendationAggregator.normalizedBookToken(query)
        let targetAuthor = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedAuthor(book.author)
        )
        guard !targetName.isEmpty else { return nil }

        let stream = searchService.searchOutcomes(
            keyword: query,
            page: 1,
            sources: sources,
            maximumConcurrentSources: min(10, sources.count)
        )

        var triedBookKeys = Set<String>()
        for await outcome in stream {
            if Task.isCancelled { return nil }
            for candidate in outcome.books {
                if Task.isCancelled { return nil }
                let candClean = BookSourceSwitchService.cleanBookTitle(candidate.name)
                let candName = RecommendationAggregator.normalizedBookToken(candClean)
                guard candName == targetName else { continue }
                let candAuthor = RecommendationAggregator.normalizedBookToken(
                    RecommendationAggregator.cleanedAuthor(candidate.author)
                )
                if !targetAuthor.isEmpty && !candAuthor.isEmpty {
                    let authorMatches = candAuthor == targetAuthor
                        || candAuthor.contains(targetAuthor)
                        || targetAuthor.contains(candAuthor)
                    guard authorMatches else { continue }
                }

                let key = candidate.origin + "|" + candidate.bookURL
                guard triedBookKeys.insert(key).inserted,
                      let source = enabledByURL[candidate.origin],
                      !circuitBreaker.isTripped(source.bookSourceUrl) else { continue }

                let report = await probeOriginWithLimiter(
                    searchBook: candidate,
                    source: source,
                    preloadFullTOC: preloadFullTOC,
                    hostLimiter: hostLimiter
                )
                if Task.isCancelled { return nil }

                if let report, report.isUsable,
                   !report.diagnostics.contains(where: { $0.code == "toc.cancelled" }) {
                    circuitBreaker.recordSuccess(source.bookSourceUrl)
                    let verifiedOrigin = RecommendationOrigin(
                        sourceURL: source.bookSourceUrl,
                        sourceName: source.bookSourceName,
                        bookURL: report.book.bookUrl,
                        kindTitle: book.primaryOrigin.kindTitle
                    )
                    let enriched = Self.enrichVerifiedBook(
                        book,
                        verifiedOrigin: verifiedOrigin,
                        detailBook: report.book,
                        chapters: report.chapters
                    )
                    return VerifiedRecommendationBook(
                        recommendedBook: enriched,
                        resolvedBook: report.book,
                        source: source,
                        chapters: report.chapters,
                        isCompleteTOC: report.isCompleteTOC,
                        usedCache: false
                    )
                } else {
                    let isTimeout = Self.isTimeoutFailure(report)
                    circuitBreaker.recordFailure(source.bookSourceUrl, kind: isTimeout ? .timeout : .hardRuleOrEmpty)
                }
            }
        }
        return nil
    }

    public static func prioritizeCandidates(
        _ candidates: [RecommendedBook],
        enabledByURL: [String: BookSource],
        resolvedOrigins: [String: ResolvedBookOrigin],
        cacheTTL: TimeInterval,
        now: Date = Date()
    ) -> [RecommendedBook] {
        var cached: [RecommendedBook] = []
        var preflightWave: [RecommendedBook] = []
        var seenPreflightSources = Set<String>()
        var knownRest: [RecommendedBook] = []
        var searchOnly: [RecommendedBook] = []

        for book in candidates {
            if cacheTTL > 0,
               let saved = resolvedOrigins[book.id],
               now.timeIntervalSince(saved.updatedAt) < cacheTTL,
               enabledByURL[saved.sourceURL] != nil {
                cached.append(book)
                continue
            }

            let primaryRealSource: String? = ([book.primaryOrigin] + book.candidateOrigins)
                .first { $0.sourceURL != JinjiangRankingProvider.virtualSourceURL && enabledByURL[$0.sourceURL] != nil }?
                .sourceURL

            if let sourceURL = primaryRealSource {
                if seenPreflightSources.insert(sourceURL).inserted {
                    preflightWave.append(book)
                } else {
                    knownRest.append(book)
                }
            } else {
                searchOnly.append(book)
            }
        }

        // Interleave search-only external books (e.g., unmatched Jinjiang titles) gently after preflight wave
        // so known-origin books fill the initial screen rapidly while external books also stream in continuously.
        var combined: [RecommendedBook] = []
        combined.reserveCapacity(candidates.count)
        combined.append(contentsOf: cached)
        combined.append(contentsOf: preflightWave)

        var kIdx = 0
        var sIdx = 0
        while kIdx < knownRest.count || sIdx < searchOnly.count {
            for _ in 0..<4 where kIdx < knownRest.count {
                combined.append(knownRest[kIdx])
                kIdx += 1
            }
            if sIdx < searchOnly.count {
                combined.append(searchOnly[sIdx])
                sIdx += 1
            }
        }
        return combined
    }

    private static func buildFastSearchPool(
        sources: [BookSource],
        sourceHealth: [String: SourceHealthRecord],
        limit: Int,
        now: Date
    ) -> [BookSource] {
        guard limit > 0 else { return [] }
        func isComplex(_ source: BookSource) -> Bool {
            let template = (source.searchUrl ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return template.hasPrefix("@js:") || template.hasPrefix("<js>") || template.contains("webview") || template.contains("webjs")
        }
        let searchable = sources.filter {
            $0.searchUrl?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                && $0.ruleToc?.chapterList?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        }
        let sorted = searchable.sorted { lhs, rhs in
            let lPaginated = Self.hasPaginatedTOC(lhs)
            let rPaginated = Self.hasPaginatedTOC(rhs)
            if lPaginated != rPaginated { return !lPaginated }
            let lh = sourceHealth[lhs.bookSourceUrl]?.priorityScore(now: now) ?? 0
            let rh = sourceHealth[rhs.bookSourceUrl]?.priorityScore(now: now) ?? 0
            if lh != rh { return lh > rh }
            let lc = isComplex(lhs)
            let rc = isComplex(rhs)
            if lc != rc { return !lc }
            if lhs.customOrder != rhs.customOrder { return lhs.customOrder < rhs.customOrder }
            return lhs.bookSourceName.localizedStandardCompare(rhs.bookSourceName) == .orderedAscending
        }
        return Array(sorted.prefix(limit))
    }

    private static func promotingOrigin(_ origin: RecommendationOrigin, on book: RecommendedBook) -> RecommendedBook {
        var updated = book
        updated.primaryOrigin = origin
        var origins = updated.candidateOrigins.filter { $0.sourceURL != origin.sourceURL }
        origins.insert(origin, at: 0)
        updated.candidateOrigins = origins
        return updated
    }

    private static func enrichVerifiedBook(
        _ book: RecommendedBook,
        verifiedOrigin: RecommendationOrigin,
        detailBook: Book,
        chapters: [BookChapter]
    ) -> RecommendedBook {
        var updated = promotingOrigin(verifiedOrigin, on: book)
        if updated.coverURL == nil, let cover = RecommendationAggregator.validCoverURL(detailBook.coverUrl) {
            updated.coverURL = cover
        }
        if let intro = RecommendationAggregator.validIntro(detailBook.intro),
           intro.count > (updated.intro?.count ?? 0) {
            updated.intro = intro
        }
        if let latest = chapters.last(where: { !$0.isVolume })?.title ?? detailBook.latestChapterTitle,
           !latest.isEmpty {
            updated.latestChapterTitle = latest
        }
        if (updated.kind?.isEmpty ?? true), let kind = detailBook.kind, !kind.isEmpty {
            updated.kind = kind
        }
        if let parsedWC = RecommendationAggregator.extractWordCount(
            rawWordCount: detailBook.wordCount,
            kind: detailBook.kind,
            intro: detailBook.intro
        ), parsedWC.estimate > updated.estimatedWordCount {
            updated.wordCount = parsedWC.display
        }
        if updated.serialStatus == .unknown {
            let inferred = RecommendationAggregator.extractSerialStatus(
                kind: detailBook.kind ?? updated.kind,
                intro: detailBook.intro ?? updated.intro,
                latestChapter: updated.latestChapterTitle,
                kindTitle: verifiedOrigin.kindTitle
            )
            if inferred != .unknown {
                updated.serialStatus = inferred
            }
        }
        return updated
    }
}

public struct DismissedBookRecord: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var author: String
    public var dismissedAt: Date

    public init(id: String, name: String, author: String, dismissedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.author = author
        self.dismissedAt = dismissedAt
    }

    public init(book: RecommendedBook, dismissedAt: Date = Date()) {
        self.id = book.id
        self.name = book.name
        self.author = book.author
        self.dismissedAt = dismissedAt
    }
}

public struct ResolvedBookOrigin: Codable, Equatable, Sendable {
    public var sourceURL: String
    public var sourceName: String
    public var bookURL: String
    public var tocURL: String
    public var updatedAt: Date

    public init(
        sourceURL: String,
        sourceName: String,
        bookURL: String,
        tocURL: String = "",
        updatedAt: Date = Date()
    ) {
        self.sourceURL = sourceURL
        self.sourceName = sourceName
        self.bookURL = bookURL
        self.tocURL = tocURL
        self.updatedAt = updatedAt
    }
}

public struct SourceHealthRecord: Codable, Equatable, Sendable {
    public var successes: Int
    public var failures: Int
    public var lastSucceededAt: Date?
    public var lastFailedAt: Date?

    public init(
        successes: Int = 0,
        failures: Int = 0,
        lastSucceededAt: Date? = nil,
        lastFailedAt: Date? = nil
    ) {
        self.successes = successes
        self.failures = failures
        self.lastSucceededAt = lastSucceededAt
        self.lastFailedAt = lastFailedAt
    }

    public func priorityScore(now: Date = Date()) -> Int {
        let recentlyFailed: Bool
        if let lastFailedAt {
            recentlyFailed = now.timeIntervalSince(lastFailedAt) < 24 * 3600
        } else {
            recentlyFailed = false
        }
        if recentlyFailed && failures > successes {
            return -50 - min((failures - successes) * 10, 100)
        }
        if successes > failures {
            return 20 + min((successes - failures) * 5, 50)
        }
        if failures > successes {
            return -15
        }
        return 0
    }
}

public struct RecommendationUserState: Codable, Equatable, Sendable {
    public var dismissedBooks: [DismissedBookRecord]
    public var seenBookIDs: Set<String>
    public var hideShelfBooks: Bool
    public var resolvedOrigins: [String: ResolvedBookOrigin]
    public var sourceHealth: [String: SourceHealthRecord]

    public init(
        dismissedBooks: [DismissedBookRecord] = [],
        seenBookIDs: Set<String> = [],
        hideShelfBooks: Bool = true,
        resolvedOrigins: [String: ResolvedBookOrigin] = [:],
        sourceHealth: [String: SourceHealthRecord] = [:]
    ) {
        self.dismissedBooks = dismissedBooks
        self.seenBookIDs = seenBookIDs
        self.hideShelfBooks = hideShelfBooks
        self.resolvedOrigins = resolvedOrigins
        self.sourceHealth = sourceHealth
    }

    private enum CodingKeys: String, CodingKey {
        case dismissedBooks, seenBookIDs, hideShelfBooks, resolvedOrigins, sourceHealth
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        dismissedBooks = try c.decodeIfPresent([DismissedBookRecord].self, forKey: .dismissedBooks) ?? []
        seenBookIDs = try c.decodeIfPresent(Set<String>.self, forKey: .seenBookIDs) ?? []
        hideShelfBooks = try c.decodeIfPresent(Bool.self, forKey: .hideShelfBooks) ?? true
        resolvedOrigins = try c.decodeIfPresent([String: ResolvedBookOrigin].self, forKey: .resolvedOrigins) ?? [:]
        sourceHealth = try c.decodeIfPresent([String: SourceHealthRecord].self, forKey: .sourceHealth) ?? [:]
    }

    public func dismissedTitleMap() -> [String: Set<String>] {
        var map: [String: Set<String>] = [:]
        for item in dismissedBooks {
            let normTitle = RecommendationAggregator.normalizedBookToken(
                RecommendationAggregator.cleanedTitle(item.name)
            )
            let normAuthor = RecommendationAggregator.normalizedBookToken(
                RecommendationAggregator.cleanedAuthor(item.author)
            )
            guard !normTitle.isEmpty else { continue }
            map[normTitle, default: []].insert(normAuthor)
        }
        return map
    }

    public func isDismissed(_ book: RecommendedBook, titleMap: [String: Set<String>]? = nil) -> Bool {
        if dismissedBooks.contains(where: { $0.id == book.id }) {
            return true
        }
        let lookup = titleMap ?? dismissedTitleMap()
        let normTitle = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedTitle(book.name)
        )
        guard let authors = lookup[normTitle] else { return false }
        let normAuthor = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedAuthor(book.author)
        )
        return normAuthor.isEmpty || authors.contains("") || authors.contains(normAuthor)
    }
}

public enum RecommendationStatusFilter: String, CaseIterable, Codable, Sendable {
    case all = "全部"
    case serializing = "连载"
    case completed = "完本"
}

public enum RecommendationWordCountFilter: String, CaseIterable, Codable, Sendable {
    case all = "不限字数"
    case over500k = "50万字+"
    case over1m = "100万字+"

    public var minimumWordCount: Double {
        switch self {
        case .all: return 0
        case .over500k: return 500_000
        case .over1m: return 1_000_000
        }
    }
}

public enum RecommendationSortMode: String, CaseIterable, Codable, Sendable {
    case hot = "多源热推"
    case affinity = "猜你喜欢"
    case shuffle = "随机漫游"
    case hiddenGems = "冷门遗珠"
    case wordCountDesc = "长篇优先"

    public var systemImage: String {
        switch self {
        case .hot: return "flame"
        case .affinity: return "sparkles"
        case .shuffle: return "shuffle"
        case .hiddenGems: return "diamond"
        case .wordCountDesc: return "text.book.closed"
        }
    }
}

public struct RecommendationAffinityMatch: Equatable, Sendable {
    public let isOnShelf: Bool
    public let isSameAuthor: Bool
    public let matchedTags: [String]
    public let score: Double

    public var badgeTitle: String? {
        if isSameAuthor { return "同作者" }
        if score >= 12 { return "合你口味" }
        return nil
    }

    public static let none = RecommendationAffinityMatch(
        isOnShelf: false,
        isSameAuthor: false,
        matchedTags: [],
        score: 0
    )
}

public struct RecommendationAffinityProfile: Equatable, Sendable {
    public let shelfBookKeys: Set<String>
    public let shelfAuthorsByTitle: [String: Set<String>]
    public let favoriteAuthors: [String: Int]
    public let favoriteTagKeywords: [String: Int]

    public var isEmpty: Bool {
        shelfBookKeys.isEmpty
    }

    public static let empty = RecommendationAffinityProfile(
        shelfBookKeys: [],
        shelfAuthorsByTitle: [:],
        favoriteAuthors: [:],
        favoriteTagKeywords: [:]
    )

    private static let ignoredTagTokens: Set<String> = [
        "连载", "连载中", "完结", "已完结", "完本", "全本", "已完成", "更新中", "新书",
        "小说", "作品", "其他", "其它", "免费", "热门", "排行", "榜单", "推荐", "精选",
        "签约", "上架", "vip", "免费小说", "电子书", "本地"
    ]

    public static func build(from shelfBooks: [Book]) -> RecommendationAffinityProfile {
        var keys = Set<String>()
        var authorsByTitle: [String: Set<String>] = [:]
        var authors: [String: Int] = [:]
        var tags: [String: Int] = [:]

        for book in shelfBooks {
            let cleanTitle = RecommendationAggregator.cleanedTitle(book.name)
            let cleanAuthor = RecommendationAggregator.cleanedAuthor(book.author)
            let normTitle = RecommendationAggregator.normalizedBookToken(cleanTitle)
            let normAuthor = RecommendationAggregator.normalizedBookToken(cleanAuthor)
            guard !normTitle.isEmpty else { continue }

            keys.insert("\(normTitle)\u{0}\(normAuthor)")
            authorsByTitle[normTitle, default: []].insert(normAuthor)
            if !normAuthor.isEmpty {
                authors[normAuthor, default: 0] += 1
            }
            for token in extractGenreTags(from: book.kind) + extractGenreTags(from: book.customTag) {
                tags[token, default: 0] += 1
            }
        }

        return RecommendationAffinityProfile(
            shelfBookKeys: keys,
            shelfAuthorsByTitle: authorsByTitle,
            favoriteAuthors: authors,
            favoriteTagKeywords: tags
        )
    }

    public func match(for book: RecommendedBook) -> RecommendationAffinityMatch {
        let normTitle = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedTitle(book.name)
        )
        let normAuthor = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedAuthor(book.author)
        )

        var onShelf = shelfBookKeys.contains(book.id)
        if !onShelf, let shelfAuthors = shelfAuthorsByTitle[normTitle] {
            if normAuthor.isEmpty || shelfAuthors.contains("") || shelfAuthors.contains(normAuthor) {
                onShelf = true
            }
        }

        let authorWeight = (!onShelf && !normAuthor.isEmpty) ? (favoriteAuthors[normAuthor] ?? 0) : 0
        let sameAuthor = authorWeight > 0

        var matchedTags: [(tag: String, weight: Int)] = []
        if !favoriteTagKeywords.isEmpty {
            let candidateTags = Set(
                Self.extractGenreTags(from: book.kind)
                    + Self.extractGenreTags(from: book.primaryOrigin.kindTitle)
            )
            for tag in candidateTags {
                if let weight = favoriteTagKeywords[tag] {
                    matchedTags.append((tag, weight))
                }
            }
            matchedTags.sort {
                if $0.weight != $1.weight { return $0.weight > $1.weight }
                return $0.tag < $1.tag
            }
        }

        let tagWeightSum = matchedTags.prefix(3).reduce(0) { $0 + min($1.weight, 3) }
        let score = (sameAuthor ? 100.0 + Double(min(authorWeight, 5)) * 15.0 : 0.0)
            + Double(tagWeightSum) * 12.0

        return RecommendationAffinityMatch(
            isOnShelf: onShelf,
            isSameAuthor: sameAuthor,
            matchedTags: matchedTags.prefix(2).map(\.tag),
            score: score
        )
    }

    public static func extractGenreTags(from raw: String?) -> [String] {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return []
        }
        let separators = CharacterSet(charactersIn: ",，、/|·;； \t\r\n[]【】()（）")
        let parts = raw.components(separatedBy: separators)
        var result: [String] = []
        var seen = Set<String>()
        for part in parts {
            let trimmed = part.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.count >= 2, trimmed.count <= 6 else { continue }
            let lower = trimmed.lowercased()
            if ignoredTagTokens.contains(lower) { continue }
            if lower.contains("万") || lower.contains("字") || lower.contains("年") || lower.contains("月") { continue }
            if lower.allSatisfy({ $0.isNumber || $0 == "-" || $0 == ":" || $0 == "." }) { continue }
            if seen.insert(lower).inserted {
                result.append(lower)
            }
        }
        return result
    }
}

public struct RecommendationFeedResult: Equatable, Sendable {
    public struct Item: Identifiable, Equatable, Sendable {
        public let book: RecommendedBook
        public let displayTitle: String
        public let affinity: RecommendationAffinityMatch
        public let isSeen: Bool
        public let isNewBatch: Bool

        public var id: String { book.id }
    }

    public let items: [Item]
    public let visiblePoolCount: Int
    public let serializingCount: Int
    public let completedCount: Int
    public let newBatchCount: Int
    public let jinjiangCount: Int
    public let hiddenShelfCount: Int
    public let hiddenDismissedCount: Int

    public static let empty = RecommendationFeedResult(
        items: [],
        visiblePoolCount: 0,
        serializingCount: 0,
        completedCount: 0,
        newBatchCount: 0,
        jinjiangCount: 0,
        hiddenShelfCount: 0,
        hiddenDismissedCount: 0
    )
}

public enum RecommendationFeedEngine {
    public static func evaluate(
        books: [RecommendedBook],
        newlyDiscoveredIDs: Set<String> = [],
        userState: RecommendationUserState = .init(),
        affinity: RecommendationAffinityProfile = .empty,
        statusFilter: RecommendationStatusFilter = .all,
        wordCountFilter: RecommendationWordCountFilter = .all,
        onlyMultiSource: Bool = false,
        onlyNewBatch: Bool = false,
        onlyJinjiang: Bool = false,
        query: String = "",
        sortMode: RecommendationSortMode = .hot,
        shuffleSeed: UInt64 = 1
    ) -> RecommendationFeedResult {
        let dismissedMap = userState.dismissedTitleMap()
        var hiddenDismissed = 0
        var hiddenShelf = 0
        var visiblePool: [RecommendationFeedResult.Item] = []
        visiblePool.reserveCapacity(books.count)

        for book in books {
            if userState.isDismissed(book, titleMap: dismissedMap) {
                hiddenDismissed += 1
                continue
            }
            let match = affinity.match(for: book)
            if userState.hideShelfBooks && match.isOnShelf {
                hiddenShelf += 1
                continue
            }
            visiblePool.append(.init(
                book: book,
                displayTitle: BookSourceSwitchService.cleanBookTitle(book.name),
                affinity: match,
                isSeen: userState.seenBookIDs.contains(book.id),
                isNewBatch: newlyDiscoveredIDs.contains(book.id)
            ))
        }

        let serializingCount = visiblePool.filter { $0.book.serialStatus == .serializing }.count
        let completedCount = visiblePool.filter { $0.book.serialStatus == .completed }.count
        let newBatchCount = visiblePool.filter(\.isNewBatch).count
        let jinjiangCount = visiblePool.filter(\.book.isJinjiangRanked).count

        var filtered = visiblePool
        switch statusFilter {
        case .all:
            break
        case .serializing:
            filtered = filtered.filter { $0.book.serialStatus == .serializing }
        case .completed:
            filtered = filtered.filter { $0.book.serialStatus == .completed }
        }

        if wordCountFilter != .all {
            let minCount = wordCountFilter.minimumWordCount
            filtered = filtered.filter { $0.book.estimatedWordCount >= minCount }
        }

        if onlyMultiSource {
            filtered = filtered.filter { $0.book.recommendCount >= 2 }
        }

        if onlyNewBatch {
            filtered = filtered.filter(\.isNewBatch)
        }

        if onlyJinjiang {
            filtered = filtered.filter(\.book.isJinjiangRanked)
        }

        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedQuery.isEmpty {
            filtered = filtered.filter {
                $0.book.name.localizedCaseInsensitiveContains(trimmedQuery)
                    || $0.book.author.localizedCaseInsensitiveContains(trimmedQuery)
            }
        }

        switch sortMode {
        case .hot:
            filtered.sort { lhs, rhs in
                if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                if lhs.book.recommendCount != rhs.book.recommendCount {
                    return lhs.book.recommendCount > rhs.book.recommendCount
                }
                let lhsRich = richnessScore(lhs.book)
                let rhsRich = richnessScore(rhs.book)
                if lhsRich != rhsRich { return lhsRich > rhsRich }
                return lhs.book.sourceOrder < rhs.book.sourceOrder
            }
        case .affinity:
            filtered.sort { lhs, rhs in
                if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                if lhs.affinity.score != rhs.affinity.score {
                    return lhs.affinity.score > rhs.affinity.score
                }
                if lhs.isNewBatch != rhs.isNewBatch { return lhs.isNewBatch }
                if lhs.book.recommendCount != rhs.book.recommendCount {
                    return lhs.book.recommendCount > rhs.book.recommendCount
                }
                return lhs.book.sourceOrder < rhs.book.sourceOrder
            }
        case .shuffle:
            filtered.sort { lhs, rhs in
                if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                let lh = seededHash(lhs.book.id, seed: shuffleSeed)
                let rh = seededHash(rhs.book.id, seed: shuffleSeed)
                if lh != rh { return lh < rh }
                return lhs.book.id < rhs.book.id
            }
        case .hiddenGems:
            filtered.sort { lhs, rhs in
                if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                let ls = hiddenGemScore(lhs.book)
                let rs = hiddenGemScore(rhs.book)
                if ls != rs { return ls > rs }
                if lhs.book.estimatedWordCount != rhs.book.estimatedWordCount {
                    return lhs.book.estimatedWordCount > rhs.book.estimatedWordCount
                }
                return lhs.book.sourceOrder < rhs.book.sourceOrder
            }
        case .wordCountDesc:
            filtered.sort { lhs, rhs in
                if lhs.book.estimatedWordCount != rhs.book.estimatedWordCount {
                    return lhs.book.estimatedWordCount > rhs.book.estimatedWordCount
                }
                if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                if lhs.book.recommendCount != rhs.book.recommendCount {
                    return lhs.book.recommendCount > rhs.book.recommendCount
                }
                return lhs.book.sourceOrder < rhs.book.sourceOrder
            }
        }

        return RecommendationFeedResult(
            items: filtered,
            visiblePoolCount: visiblePool.count,
            serializingCount: serializingCount,
            completedCount: completedCount,
            newBatchCount: newBatchCount,
            jinjiangCount: jinjiangCount,
            hiddenShelfCount: hiddenShelf,
            hiddenDismissedCount: hiddenDismissed
        )
    }

    private static func richnessScore(_ book: RecommendedBook) -> Int {
        (book.coverURL != nil ? 2 : 0) + (book.intro != nil ? 1 : 0) + (!book.author.isEmpty ? 1 : 0)
    }

    private static func hiddenGemScore(_ book: RecommendedBook) -> Int {
        var score = 0
        let count = book.recommendCount
        if (2...6).contains(count) {
            score += 50 + count * 3
        } else if (7...12).contains(count) {
            score += 20
        } else if count >= 13 {
            score -= 15
        } else {
            score -= 5
        }
        if let intro = book.intro, intro.count >= 30 { score += 12 }
        if book.coverURL != nil { score += 6 }
        if !book.author.isEmpty { score += 5 }
        let wc = book.estimatedWordCount
        if wc >= 1_000_000 { score += 18 }
        else if wc >= 500_000 { score += 12 }
        else if wc >= 200_000 { score += 6 }
        return score
    }

    private static func seededHash(_ value: String, seed: UInt64) -> UInt64 {
        var hash: UInt64 = 14_695_981_039_346_656_037 ^ seed
        for byte in value.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        hash ^= hash >> 30
        hash &*= 0xbf58476d1ce4e5b9
        hash ^= hash >> 27
        hash &*= 0x94d049bb133111eb
        hash ^= hash >> 31
        return hash
    }
}
