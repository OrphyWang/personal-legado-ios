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
        title: "新热总榜",
        subtitle: "起点 · QQ · 番茄 · 近一年新热",
        systemImage: "flame.fill",
        section: .rankings
    )
    public static let completed = RecommendationCategory(
        id: "completed",
        title: "近期完结",
        subtitle: "近一年新完结高分好书",
        systemImage: "checkmark.seal.fill",
        section: .rankings
    )
    public static let xuanhuan = RecommendationCategory(
        id: "xuanhuan",
        title: "玄幻奇幻",
        subtitle: "玄幻 · 奇幻 · 异世高武",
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
        title: "都市现实",
        subtitle: "都市 · 现实 · 职场商战",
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
        title: "科幻诸天",
        subtitle: "科幻 · 诸天无限 · 星际末世",
        systemImage: "atom",
        section: .maleAndGeneral
    )
    public static let gaming = RecommendationCategory(
        id: "gaming",
        title: "游戏体育",
        subtitle: "游戏 · 电竞 · 体育竞技",
        systemImage: "gamecontroller.fill",
        section: .maleAndGeneral
    )
    public static let mystery = RecommendationCategory(
        id: "mystery",
        title: "悬疑灵异",
        subtitle: "悬疑 · 灵异 · 诡异推理",
        systemImage: "eye.fill",
        section: .maleAndGeneral
    )
    public static let lightnovel = RecommendationCategory(
        id: "lightnovel",
        title: "轻小说",
        subtitle: "轻小说 · 二次元 · 动漫衍生",
        systemImage: "books.vertical.fill",
        section: .maleAndGeneral
    )
    public static let ancientRomance = RecommendationCategory(
        id: "ancient_romance",
        title: "古代言情",
        subtitle: "古言 · 宫斗宅斗 · 穿越架空",
        systemImage: "crown.fill",
        section: .femaleAndRomance
    )
    public static let modernRomance = RecommendationCategory(
        id: "modern_romance",
        title: "现代言情",
        subtitle: "现言 · 豪门职场 · 都市甜宠",
        systemImage: "heart.fill",
        section: .femaleAndRomance
    )
    public static let danmei = RecommendationCategory(
        id: "danmei",
        title: "纯爱耽美",
        subtitle: "晋江纯爱 · 番茄双男主 · BL精选",
        systemImage: "heart.text.square.fill",
        section: .femaleAndRomance
    )
    public static let youthRomance = RecommendationCategory(
        id: "youth_romance",
        title: "幻想青春",
        subtitle: "幻情 · 青春校园 · 快穿仙侠",
        systemImage: "leaf.fill",
        section: .femaleAndRomance
    )
    public static let poGB = RecommendationCategory(
        id: "po_gb",
        title: "PO·GB专榜",
        subtitle: "PO文学 · 仅保留 GB / 女攻 / 第四爱",
        systemImage: "sparkles.rectangle.stack.fill",
        section: .femaleAndRomance
    )

    public static let allCategories: [RecommendationCategory] = [
        rankings, completed,
        xuanhuan, xianxia, urban, history, scifi, gaming, mystery, lightnovel,
        ancientRomance, modernRomance, youthRomance, danmei, poGB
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

public enum OfficialRankingPlatform: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case qidian = "qidian"
    case qqReading = "qq_reading"
    case fanqie = "fanqie"
    case jinjiang = "jinjiang"
    case weRead = "weread"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .qidian: return "起点中文网"
        case .qqReading: return "QQ阅读"
        case .fanqie: return "番茄小说"
        case .jinjiang: return "晋江文学城"
        case .weRead: return "微信读书"
        }
    }

    public var shortName: String {
        switch self {
        case .qidian: return "起点"
        case .qqReading: return "QQ阅读"
        case .fanqie: return "番茄"
        case .jinjiang: return "晋江"
        case .weRead: return "微信读书"
        }
    }

    public var badgeTitle: String {
        switch self {
        case .qidian: return "起点榜"
        case .qqReading: return "QQ阅读榜"
        case .fanqie: return "番茄榜"
        case .jinjiang: return "晋江榜"
        case .weRead: return "微信读书榜"
        }
    }

    public var virtualSourceURL: String {
        switch self {
        case .qidian: return "qidian://ranking"
        case .qqReading: return "qqreading://ranking"
        case .fanqie: return "fanqie://ranking"
        case .jinjiang: return "jinjiang://ranking"
        case .weRead: return "weread://ranking"
        }
    }

    public var accessibilityFilterID: String {
        switch self {
        case .qidian: return "recommend.filter.qidian"
        case .qqReading: return "recommend.filter.qqreading"
        case .fanqie: return "recommend.filter.fanqie"
        case .jinjiang: return "recommend.filter.jinjiang"
        case .weRead: return "recommend.filter.weread"
        }
    }

    public func virtualSource() -> BookSource {
        var source = BookSource(bookSourceUrl: virtualSourceURL, bookSourceName: displayName)
        source.customOrder = Int.max - 1
        source.bookSourceType = 0
        return source
    }

    public static func from(virtualSourceURL: String) -> OfficialRankingPlatform? {
        allCases.first { $0.virtualSourceURL == virtualSourceURL }
    }

    public static func isVirtualSourceURL(_ sourceURL: String) -> Bool {
        from(virtualSourceURL: sourceURL) != nil || sourceURL == "qimao://ranking"
    }

    public func supports(_ category: RecommendationCategory) -> Bool {
        guard category.id != RecommendationCategory.poGB.id else { return false }
        switch self {
        case .qidian:
            return category.id == RecommendationCategory.rankings.id
                || category.section == .maleAndGeneral
        case .qqReading:
            return category.id != RecommendationCategory.danmei.id
        case .fanqie:
            return true
        case .jinjiang:
            return category.id == RecommendationCategory.completed.id
                || category.section == .femaleAndRomance
        case .weRead:
            return true
        }
    }

    public static func displayOrder(for category: RecommendationCategory) -> [OfficialRankingPlatform] {
        if category.section == .femaleAndRomance {
            return [.jinjiang, .fanqie, .qqReading, .weRead, .qidian]
        }
        return [.qidian, .qqReading, .fanqie, .weRead, .jinjiang]
    }

    public static func supportedPlatforms(for category: RecommendationCategory) -> [OfficialRankingPlatform] {
        displayOrder(for: category).filter { $0.supports(category) }
    }

    public static func cardBadgeSummary(for category: RecommendationCategory) -> String? {
        if category.id == RecommendationCategory.poGB.id {
            return "PO/GB专榜"
        }
        let supported = supportedPlatforms(for: category)
        guard !supported.isEmpty else { return nil }
        if supported.count == 1 {
            return "含\(supported[0].badgeTitle)"
        }
        if supported.count == 2 {
            return "\(supported[0].shortName)/\(supported[1].shortName)榜"
        }
        return "\(supported[0].shortName)/\(supported[1].shortName)等\(supported.count)榜"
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
    public var rankedPlatforms: Set<OfficialRankingPlatform>
    public var officialRanks: [OfficialRankingPlatform: Int]
    public var primaryOrigin: RecommendationOrigin
    public var candidateOrigins: [RecommendationOrigin]
    public var sourceOrder: Int

    public var isJinjiangRanked: Bool {
        get { rankedPlatforms.contains(.jinjiang) }
        set {
            if newValue {
                rankedPlatforms.insert(.jinjiang)
            } else {
                rankedPlatforms.remove(.jinjiang)
            }
        }
    }

    public var isOfficialRanked: Bool {
        !rankedPlatforms.isEmpty
    }

    public func officialRank(for platform: OfficialRankingPlatform) -> Int? {
        officialRanks[platform]
    }

    public var bestOfficialRank: Int? {
        officialRanks.values.min()
    }

    public func orderedRankedPlatforms(preferringFemaleOrder: Bool = false) -> [OfficialRankingPlatform] {
        let order: [OfficialRankingPlatform] = preferringFemaleOrder
            ? [.jinjiang, .fanqie, .qqReading, .weRead, .qidian]
            : [.qidian, .qqReading, .fanqie, .weRead, .jinjiang]
        return order.filter { rankedPlatforms.contains($0) }
    }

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
        rankedPlatforms: Set<OfficialRankingPlatform> = [],
        officialRanks: [OfficialRankingPlatform: Int] = [:],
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
        var mergedPlatforms = rankedPlatforms
        if isJinjiangRanked {
            mergedPlatforms.insert(.jinjiang)
        }
        for platform in officialRanks.keys {
            mergedPlatforms.insert(platform)
        }
        self.rankedPlatforms = mergedPlatforms
        self.officialRanks = officialRanks
        self.primaryOrigin = primaryOrigin
        self.candidateOrigins = candidateOrigins
        self.sourceOrder = sourceOrder
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, author, coverURL, intro, kind, latestChapterTitle, wordCount, serialStatus
        case isJinjiangRanked, rankedPlatforms, officialRanks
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
        var platforms = Set<OfficialRankingPlatform>()
        if let rawPlatforms = try? c.decodeIfPresent([String].self, forKey: .rankedPlatforms) {
            for raw in rawPlatforms {
                if let parsed = OfficialRankingPlatform(rawValue: raw) {
                    platforms.insert(parsed)
                }
            }
        }
        if try c.decodeIfPresent(Bool.self, forKey: .isJinjiangRanked) == true {
            platforms.insert(.jinjiang)
        }
        var decodedRanks: [OfficialRankingPlatform: Int] = [:]
        if let rawRanks = try c.decodeIfPresent([String: Int].self, forKey: .officialRanks) {
            for (rawKey, rank) in rawRanks where rank > 0 {
                if let platform = OfficialRankingPlatform(rawValue: rawKey) {
                    decodedRanks[platform] = rank
                    platforms.insert(platform)
                }
            }
        }
        rankedPlatforms = platforms
        officialRanks = decodedRanks
        primaryOrigin = try c.decode(RecommendationOrigin.self, forKey: .primaryOrigin)
        candidateOrigins = try c.decode([RecommendationOrigin].self, forKey: .candidateOrigins)
        sourceOrder = try c.decodeIfPresent(Int.self, forKey: .sourceOrder) ?? 0
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(author, forKey: .author)
        try c.encodeIfPresent(coverURL, forKey: .coverURL)
        try c.encodeIfPresent(intro, forKey: .intro)
        try c.encodeIfPresent(kind, forKey: .kind)
        try c.encodeIfPresent(latestChapterTitle, forKey: .latestChapterTitle)
        try c.encodeIfPresent(wordCount, forKey: .wordCount)
        try c.encode(serialStatus, forKey: .serialStatus)
        try c.encode(isJinjiangRanked, forKey: .isJinjiangRanked)
        if !rankedPlatforms.isEmpty {
            try c.encode(rankedPlatforms, forKey: .rankedPlatforms)
        }
        if !officialRanks.isEmpty {
            let rawRanks = Dictionary(uniqueKeysWithValues: officialRanks.map { ($0.key.rawValue, $0.value) })
            try c.encode(rawRanks, forKey: .officialRanks)
        }
        try c.encode(primaryOrigin, forKey: .primaryOrigin)
        try c.encode(candidateOrigins, forKey: .candidateOrigins)
        try c.encode(sourceOrder, forKey: .sourceOrder)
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

public enum RecommendationContentGuard {
    private static let baiheRegex = try! NSRegularExpression(
        pattern: #"(?:百合|双女主|(?<![a-z0-9])gl(?![a-z0-9]))"#,
        options: [.caseInsensitive]
    )
    private static let adultSpamKeywords = [
        "po18", "po文学", "futa", "高辣", "肉文", "高h", "np高h", "h文",
        "18+", "🔞", "乱伦", "兽交", "男男色色", "情欲小说", "黄文", "母子乱", "父女乱"
    ]
    private static let gbExplicitRegex = try! NSRegularExpression(
        pattern: #"(?:(?<![a-z0-9])gb(?![a-z0-9])|女攻|第四爱|女a男o|女尊男卑|女上男下|女攻男受|gb向|gb文)"#,
        options: [.caseInsensitive]
    )
    private static let nonGBExcludeRegex = try! NSRegularExpression(
        pattern: #"(?:耽美|纯爱|双男主|男男|主受|(?<![a-z0-9])bl(?![a-z0-9])|百合|双女主|(?<![a-z0-9])gl(?![a-z0-9]))"#,
        options: [.caseInsensitive]
    )

    public static func containsBaihe(name: String, kind: String?, intro: String?) -> Bool {
        let combined = [name, kind ?? "", intro ?? ""].joined(separator: " ")
        guard !combined.isEmpty else { return false }
        let range = NSRange(combined.startIndex..., in: combined)
        return baiheRegex.firstMatch(in: combined, range: range) != nil
    }

    public static func isAdultSpam(name: String, kind: String?, intro: String?, sourceName: String = "") -> Bool {
        let combined = [name, kind ?? "", intro ?? "", sourceName].joined(separator: " ").lowercased()
        return adultSpamKeywords.contains { combined.contains($0) }
    }

    /// Strict GB (Girl-Boy / 女攻 / 第四爱 / 女A男O) check used exclusively by the dedicated PO·GB category.
    /// Strips "攻略" first so false positives like "神女攻略" or "庶女攻略" never match "女攻".
    public static func isStrictGBContent(name: String, kind: String?, intro: String?) -> Bool {
        let raw = [name, kind ?? "", intro ?? ""].joined(separator: " ")
        guard !raw.isEmpty else { return false }
        let sanitized = raw.replacingOccurrences(of: "攻略", with: "")
        let fullRange = NSRange(sanitized.startIndex..., in: sanitized)
        if nonGBExcludeRegex.firstMatch(in: sanitized, range: fullRange) != nil {
            return false
        }
        return gbExplicitRegex.firstMatch(in: sanitized, range: fullRange) != nil
    }
}

public enum RecommendationTaxonomy {
    private static let excludedKeywords = [
        "首页", "百合", "双女主", "gl小说", "高辣", "情欲", "肉文", "成人", "18+", "🔞",
        "海棠", "男男色色", "po18", "po文学", "futa",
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
        // Explicitly reject standalone GL / Baihe labels so Baihe never enters any category.
        if compact == "gl" || compact.hasPrefix("gl") || compact.hasSuffix("gl") {
            return nil
        }

        // 1. Danmei / Pure Love / BL (must take priority over ancient/modern/campus/fanfic)
        if compact.contains("耽美") || compact.contains("纯爱") || compact == "bl"
            || compact.contains("bl小说") || compact.contains("同性")
            || compact.contains("主攻") || compact.contains("主受")
            || compact.contains("彩虹") {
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

        // 5. Modern Romance (prioritized before Urban male so "都市言情"/"都市情缘"/"职场丽人"/"言情都市" land here)
        let modernRomanceSpecific = [
            "现代言情", "现言", "都市言情", "言情都市", "都市情缘", "职场丽人",
            "总裁", "豪门", "甜宠", "高干", "娱乐圈", "婚恋", "职场言情", "现代都市言情"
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

    public struct SourceSummary: Equatable, Sendable {
        public let counts: [String: Int]
        public let paginatedCounts: [String: Int]

        public init(counts: [String: Int], paginatedCounts: [String: Int]) {
            self.counts = counts
            self.paginatedCounts = paginatedCounts
        }
    }

    /// Computes both total and paginated source counts across all categories in a single pass
    /// over eligible sources (avoiding repeated `exploreUrl` parsing per category).
    public static func sourceSummary(from sources: [BookSource]) -> SourceSummary {
        var counts: [String: Int] = [:]
        var paginatedCounts: [String: Int] = [:]
        for category in RecommendationCategory.allCategories {
            counts[category.id] = 0
            paginatedCounts[category.id] = 0
        }
        let eligible = sources.filter {
            $0.enabled
                && $0.enabledExplore
                && $0.bookSourceType == 0
                && $0.bookSourceUrl != LocalBookstoreCatalog.sourceURL
        }
        for source in eligible {
            var bestByCategory: [String: (specificity: Int, supportsPagination: Bool)] = [:]
            for kind in staticKinds(for: source) {
                guard let classification = classify(rawTitle: kind.title) else { continue }
                let catID = classification.category.id
                let supportsPage: Bool
                if let url = kind.navigableURL {
                    supportsPage = url.contains("{{page") || url.contains("<,")
                } else {
                    supportsPage = false
                }
                if let existing = bestByCategory[catID] {
                    if classification.specificity > existing.specificity {
                        bestByCategory[catID] = (classification.specificity, supportsPage)
                    }
                } else {
                    bestByCategory[catID] = (classification.specificity, supportsPage)
                }
            }
            for (catID, best) in bestByCategory {
                counts[catID, default: 0] += 1
                if best.supportsPagination {
                    paginatedCounts[catID, default: 0] += 1
                }
            }
        }
        return SourceSummary(counts: counts, paginatedCounts: paginatedCounts)
    }

    public static func sourceCounts(from sources: [BookSource]) -> [String: Int] {
        sourceSummary(from: sources).counts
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
    public var needsRefetchCurrentCategory: Bool
    public var backgroundVerifiedCount: Int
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
        needsRefetchCurrentCategory: Bool = false,
        backgroundVerifiedCount: Int = 0,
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
        self.needsRefetchCurrentCategory = needsRefetchCurrentCategory
        self.backgroundVerifiedCount = backgroundVerifiedCount
        self.savedAt = savedAt
    }

    private enum CodingKeys: String, CodingKey {
        case categoryID, page, isDigNextPage, remainingCategoryIDs, isUpdatingAll
        case allCategoriesCompleted, allCategoriesTotal, remainingCandidates
        case attemptedSourceCount, succeededSourceCount, totalCandidates
        case verifiedSoFar, discardedSoFar, needsRefetchCurrentCategory, backgroundVerifiedCount, savedAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        categoryID = try c.decode(String.self, forKey: .categoryID)
        page = try c.decode(Int.self, forKey: .page)
        isDigNextPage = try c.decode(Bool.self, forKey: .isDigNextPage)
        remainingCategoryIDs = try c.decode([String].self, forKey: .remainingCategoryIDs)
        isUpdatingAll = try c.decode(Bool.self, forKey: .isUpdatingAll)
        allCategoriesCompleted = try c.decode(Int.self, forKey: .allCategoriesCompleted)
        allCategoriesTotal = try c.decode(Int.self, forKey: .allCategoriesTotal)
        remainingCandidates = try c.decode([RecommendedBook].self, forKey: .remainingCandidates)
        attemptedSourceCount = try c.decode(Int.self, forKey: .attemptedSourceCount)
        succeededSourceCount = try c.decode(Int.self, forKey: .succeededSourceCount)
        totalCandidates = try c.decode(Int.self, forKey: .totalCandidates)
        verifiedSoFar = try c.decode(Int.self, forKey: .verifiedSoFar)
        discardedSoFar = try c.decode(Int.self, forKey: .discardedSoFar)
        needsRefetchCurrentCategory = try c.decodeIfPresent(Bool.self, forKey: .needsRefetchCurrentCategory) ?? false
        backgroundVerifiedCount = try c.decodeIfPresent(Int.self, forKey: .backgroundVerifiedCount) ?? 0
        savedAt = try c.decode(Date.self, forKey: .savedAt)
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
        OfficialRankingPlatform.jinjiang.supports(category)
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
        let specs = Self.endpointSpecs(for: category, page: targetPage)
        guard !specs.isEmpty else { return [] }

        var indexedBatches: [(Int, [SearchBook])] = []
        await withTaskGroup(of: (Int, [SearchBook]).self) { group in
            for (index, spec) in specs.enumerated() {
                group.addTask {
                    (index, await fetchSpec(spec))
                }
            }
            for await item in group {
                indexedBatches.append(item)
            }
        }
        return OfficialRankingHelpers.mergeOrderedBatches(indexedBatches)
    }

    private struct EndpointSpec: Sendable {
        let urlString: String
        let kindTitle: String
        let isAppChannelJSON: Bool
        let novelClassKeywords: [String]?
        let skipCompletedSummary: Bool
        let onlyCompleted: Bool

        init(
            urlString: String,
            kindTitle: String,
            isAppChannelJSON: Bool,
            novelClassKeywords: [String]? = nil,
            skipCompletedSummary: Bool = false,
            onlyCompleted: Bool = false
        ) {
            self.urlString = urlString
            self.kindTitle = kindTitle
            self.isAppChannelJSON = isAppChannelJSON
            self.novelClassKeywords = novelClassKeywords
            self.skipCompletedSummary = skipCompletedSummary
            self.onlyCompleted = onlyCompleted
        }
    }

    private static func endpointSpecs(for category: RecommendationCategory, page: Int) -> [EndpointSpec] {
        // Use fbsj=6 (last 6 months) and fbsj=12 (last 12 months) instead of all-time sortType=0
        // so Jinjiang rankings surface current-year active hits instead of 5-year-old classics.
        switch category.id {
        case RecommendationCategory.completed.id:
            return [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=4&fbsj=12&sortType=2&page=\(page)",
                    kindTitle: "晋江近期完结古言",
                    isAppChannelJSON: false,
                    onlyCompleted: true
                ),
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=1&fbsj=12&sortType=2&page=\(page)",
                    kindTitle: "晋江近期完结现言",
                    isAppChannelJSON: false,
                    onlyCompleted: true
                ),
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=2&sd=0&fbsj=12&sortType=2&page=\(page)",
                    kindTitle: "晋江近期完结纯爱",
                    isAppChannelJSON: false,
                    onlyCompleted: true
                )
            ]
        case RecommendationCategory.ancientRomance.id:
            var list = [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=4&fbsj=6&sortType=2&page=\(page)",
                    kindTitle: "晋江架空古言新榜",
                    isAppChannelJSON: false
                ),
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=2&fbsj=6&sortType=2&page=\(page)",
                    kindTitle: "晋江古言新榜",
                    isAppChannelJSON: false
                )
            ]
            if page == 1 {
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=yq&version=3",
                    kindTitle: "晋江古言金榜",
                    isAppChannelJSON: true,
                    novelClassKeywords: ["架空历史", "古色古香", "古代"],
                    skipCompletedSummary: true
                ))
            }
            list.append(EndpointSpec(
                urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=4&fbsj=12&sortType=2&page=\(page)",
                kindTitle: "晋江古言年榜",
                isAppChannelJSON: false
            ))
            return list
        case RecommendationCategory.modernRomance.id:
            var list = [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=1&fbsj=6&sortType=2&page=\(page)",
                    kindTitle: "晋江现言新榜",
                    isAppChannelJSON: false
                )
            ]
            if page == 1 {
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=yq&version=3",
                    kindTitle: "晋江言情金榜",
                    isAppChannelJSON: true,
                    novelClassKeywords: ["近代现代", "现代", "都市"],
                    skipCompletedSummary: true
                ))
            }
            list.append(EndpointSpec(
                urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=1&fbsj=12&sortType=2&page=\(page)",
                kindTitle: "晋江现言年榜",
                isAppChannelJSON: false
            ))
            return list
        case RecommendationCategory.danmei.id:
            var list = [
                // Note: jjwxc bookbase requires sortType=0 for xx=2&sd=0&fbsj=6 (sortType=2 returns empty for sd=0&fbsj=6).
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=2&sd=0&fbsj=6&sortType=0&page=\(page)",
                    kindTitle: "晋江纯爱半年榜",
                    isAppChannelJSON: false
                )
            ]
            if page == 1 {
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=gddm&version=3",
                    kindTitle: "晋江古代纯爱金榜",
                    isAppChannelJSON: true,
                    skipCompletedSummary: true
                ))
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=xddm&version=3",
                    kindTitle: "晋江现代纯爱金榜",
                    isAppChannelJSON: true,
                    skipCompletedSummary: true
                ))
            }
            list.append(EndpointSpec(
                urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=2&sd=0&fbsj=12&sortType=2&page=\(page)",
                kindTitle: "晋江纯爱年榜",
                isAppChannelJSON: false
            ))
            return list
        case RecommendationCategory.youthRomance.id:
            var list = [
                EndpointSpec(
                    urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=5&fbsj=6&sortType=2&page=\(page)",
                    kindTitle: "晋江幻言新榜",
                    isAppChannelJSON: false
                )
            ]
            if page == 1 {
                list.append(EndpointSpec(
                    urlString: "https://app-cdn.jjwxc.net/bookstore/getFullPageV1?channel=yq&version=3",
                    kindTitle: "晋江幻言金榜",
                    isAppChannelJSON: true,
                    novelClassKeywords: ["幻想未来", "幻想", "快穿", "星际", "科幻", "校园", "青春"],
                    skipCompletedSummary: true
                ))
            }
            list.append(EndpointSpec(
                urlString: "https://www.jjwxc.net/bookbase.php?fw=0&ycx=1&xx=1&sd=5&fbsj=12&sortType=2&page=\(page)",
                kindTitle: "晋江幻言年榜",
                isAppChannelJSON: false
            ))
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
                return Self.parseAppChannelJSON(
                    response.data,
                    kindTitle: spec.kindTitle,
                    novelClassKeywords: spec.novelClassKeywords,
                    skipCompletedSummary: spec.skipCompletedSummary
                )
            }
            let html = Self.decodeJinjiangHTML(response)
            return Self.parseBookbaseHTML(html, kindTitle: spec.kindTitle, onlyCompleted: spec.onlyCompleted)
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

    public static func parseBookbaseHTML(_ html: String, kindTitle: String, onlyCompleted: Bool = false) -> [SearchBook] {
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
            if onlyCompleted && !progressText.contains("完结") {
                continue
            }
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

    public static func parseAppChannelJSON(
        _ data: Data,
        kindTitle: String,
        novelClassKeywords: [String]? = nil,
        skipCompletedSummary: Bool = false
    ) -> [SearchBook] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let blocks = root["data"] as? [[String: Any]] else { return [] }
        var books: [SearchBook] = []
        var seenIDs = Set<String>()

        for block in blocks {
            let channelName = (block["channelName"] as? String) ?? kindTitle
            let isSummaryGoldBlock = channelName.contains("金榜")
            guard let items = block["data"] as? [[String: Any]] else { continue }
            for item in items {
                let novelID = String(describing: item["novelId"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let name = ((item["novelName"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !novelID.isEmpty, novelID != "<null>", !name.isEmpty else { continue }
                let step = String(describing: item["novelStep"] ?? "")
                if skipCompletedSummary && isSummaryGoldBlock && step == "2" {
                    // 频道金榜 blocks mix in multi-year completed classics (e.g. 魔道祖师/天官赐福/某某); skip those.
                    continue
                }
                let novelClass = ((item["novelClass"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if let novelClassKeywords, !novelClassKeywords.isEmpty {
                    guard !novelClass.isEmpty,
                          novelClassKeywords.contains(where: { novelClass.contains($0) }) else {
                        continue
                    }
                }
                guard seenIDs.insert(novelID).inserted else { continue }
                let author = ((item["authorName"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let intro = ((item["novelIntroShort"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let cover = ((item["cover"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let statusStr = step == "2" ? "完结" : (step == "1" ? "连载" : "")
                let wordCount = (item["novelSizeformat"] as? String)
                    ?? (item["novelSize"] as? String)
                    ?? (item["novelSize"] as? NSNumber)?.stringValue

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

enum OfficialRankingHelpers {
    static let mobileUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
    static let desktopUserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"

    private static let trailingMediaRegex = try! NSRegularExpression(
        pattern: #"[\s\-—–|·]*(?:同名)?(?:影视|电视剧|国漫|动漫|动画|网剧|电影)原著\s*$"#
    )
    private static let trailingEditorialBracketRegex = try! NSRegularExpression(
        pattern: #"\s*[（(\[【][^）)\]】]{1,40}[）)\]】]\s*$"#
    )
    private static let editorialBracketKeywords = [
        "原著", "又名", "全集", "全册", "特别版", "珍藏版", "典藏版", "修订版", "周年版",
        "果麦", "诺贝尔", "茅盾文学奖", "主演", "热播", "同名", "精装", "套装", "合集", "删减", "册"
    ]

    static func normalizeURL(_ raw: String, defaultHost: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        if trimmed.hasPrefix("https://") || trimmed.hasPrefix("http://") {
            return trimmed
        }
        if trimmed.hasPrefix("//") {
            return "https:\(trimmed)"
        }
        if trimmed.hasPrefix("/") {
            return "https://\(defaultHost)\(trimmed)"
        }
        return "https://\(defaultHost)/\(trimmed)"
    }

    static func cleanEditorialTitle(_ raw: String) -> String {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return "" }

        var changed = true
        while changed {
            changed = false
            let fullRange = NSRange(value.startIndex..., in: value)
            let strippedMedia = trailingMediaRegex.stringByReplacingMatches(
                in: value,
                range: fullRange,
                withTemplate: ""
            ).trimmingCharacters(in: .whitespacesAndNewlines)
            if strippedMedia != value, !strippedMedia.isEmpty {
                value = strippedMedia
                changed = true
            }

            if value.hasPrefix("《") && value.hasSuffix("》") && value.count > 2 {
                value = String(value.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
                changed = true
            }

            let bracketRange = NSRange(value.startIndex..., in: value)
            if let match = trailingEditorialBracketRegex.firstMatch(in: value, range: bracketRange),
               let swiftRange = Range(match.range, in: value) {
                let suffix = String(value[swiftRange])
                if editorialBracketKeywords.contains(where: { suffix.contains($0) }) {
                    let candidate = String(value[..<swiftRange.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
                    if !candidate.isEmpty {
                        value = candidate
                        changed = true
                    }
                }
            }
        }
        return value.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines) : value
    }

    static func cleanEditorialAuthor(_ raw: String) -> String {
        let firstLine = raw
            .components(separatedBy: CharacterSet.newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first(where: { !$0.isEmpty }) ?? ""
        var value = firstLine
        if value.hasSuffix("著") && value.count >= 3 {
            value = String(value.dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return value
    }

    static func yearMonthString(monthsBack: Int, from now: Date = Date()) -> String {
        let calendar = Calendar(identifier: .gregorian)
        let target = calendar.date(byAdding: .month, value: -max(monthsBack, 0), to: now) ?? now
        let comps = calendar.dateComponents([.year, .month], from: target)
        let year = comps.year ?? 2026
        let month = comps.month ?? 1
        return String(format: "%04d%02d", year, month)
    }

    static func firstDigits(matching regex: NSRegularExpression, in text: String) -> String? {
        guard let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: text) else { return nil }
        let digits = String(text[range])
        return digits.isEmpty ? nil : digits
    }

    static func mergeOrderedBatches(_ batches: [(Int, [SearchBook])]) -> [SearchBook] {
        let ordered = batches.sorted { $0.0 < $1.0 }
        var merged: [SearchBook] = []
        var seenKeys = Set<String>()
        for (_, batch) in ordered {
            for book in batch {
                let key = RecommendationAggregator.canonicalBookKey(name: book.name, author: book.author)
                let dedupeKey = key.isEmpty ? book.bookURL : key
                if seenKeys.insert(dedupeKey).inserted {
                    merged.append(book)
                }
            }
        }
        return merged
    }

    static func extractYear(from raw: String?) -> Int? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), raw.count >= 4 else { return nil }
        let chars = Array(raw)
        for index in 0...(chars.count - 4) {
            if chars[index].isASCII && chars[index].isNumber,
               chars[index + 1].isASCII && chars[index + 1].isNumber,
               chars[index + 2].isASCII && chars[index + 2].isNumber,
               chars[index + 3].isASCII && chars[index + 3].isNumber {
                let yearStr = String(chars[index..<(index + 4)])
                if let year = Int(yearStr), (1990...2100).contains(year) {
                    return year
                }
            }
        }
        return nil
    }
}

public struct QidianRankingProvider: Sendable {
    public static let virtualSourceURL = OfficialRankingPlatform.qidian.virtualSourceURL
    public static let virtualSourceName = OfficialRankingPlatform.qidian.displayName

    private static let csrfCookieRegex = try! NSRegularExpression(pattern: #"_csrfToken=([^;,\s]+)"#)
    private static let ssrPageContextRegex = try! NSRegularExpression(
        pattern: #"<script[^>]+id="vite-plugin-ssr_pageContext"[^>]*>(.*?)</script>"#,
        options: [.dotMatchesLineSeparators]
    )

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
        OfficialRankingPlatform.qidian.supports(category)
    }

    public static func virtualSource() -> BookSource {
        OfficialRankingPlatform.qidian.virtualSource()
    }

    public static func coverURL(forBookID bid: String) -> String? {
        let trimmed = bid.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.allSatisfy(\.isNumber) else { return nil }
        return "https://bookcover.yuewen.com/qdbimg/349573/\(trimmed)/180"
    }

    public func fetch(category: RecommendationCategory, page: Int = 1, now: Date = Date()) async -> [SearchBook] {
        guard Self.supports(category) else { return [] }
        let targetPage = max(page, 1)
        let catPairs = Self.categoryPairs(for: category)
        guard let primary = catPairs.first else { return [] }

        // Warm session on mobile SSR page to obtain standard same-origin _csrfToken cookie
        // (also captures page-1 SSR books as instant fallback if JSON API is unavailable).
        let warmup = await fetchSessionAndPage1(catID: primary.id, kindTitle: primary.title)

        if let csrf = warmup.csrf, !csrf.isEmpty {
            let apiSpecs = Self.jsonEndpointSpecs(
                for: category,
                catPairs: catPairs,
                page: targetPage,
                now: now
            )
            if !apiSpecs.isEmpty {
                var indexedBatches: [(Int, [SearchBook])] = []
                let maxConcurrent = 6
                await withTaskGroup(of: (Int, [SearchBook]).self) { group in
                    var nextIndex = 0
                    func enqueue() {
                        guard !Task.isCancelled, nextIndex < apiSpecs.count else { return }
                        let specIndex = nextIndex
                        let spec = apiSpecs[specIndex]
                        nextIndex += 1
                        group.addTask {
                            (specIndex, await fetchJSONSpec(spec, csrfToken: csrf))
                        }
                    }
                    for _ in 0..<min(maxConcurrent, apiSpecs.count) {
                        enqueue()
                    }
                    while let item = await group.next() {
                        indexedBatches.append(item)
                        enqueue()
                    }
                }
                let merged = OfficialRankingHelpers.mergeOrderedBatches(indexedBatches)
                if !merged.isEmpty {
                    return merged
                }
            }
        }

        // Graceful SSR HTML fallback (for offline fixtures or if CSRF header was absent).
        let htmlSpecs = Self.fallbackHTMLSpecs(for: category, catPairs: catPairs, page: targetPage, now: now)
        guard !htmlSpecs.isEmpty else { return targetPage == 1 ? warmup.page1Books : [] }
        var indexedBatches: [(Int, [SearchBook])] = []
        if targetPage == 1, !warmup.page1Books.isEmpty {
            indexedBatches.append((-1, warmup.page1Books))
        }
        await withTaskGroup(of: (Int, [SearchBook]).self) { group in
            for (index, spec) in htmlSpecs.enumerated() {
                group.addTask {
                    (index, await fetchHTMLSpec(spec))
                }
            }
            for await item in group {
                indexedBatches.append(item)
            }
        }
        return OfficialRankingHelpers.mergeOrderedBatches(indexedBatches)
    }

    private struct JSONEndpointSpec: Sendable {
        let rankEndpoint: String // "readIndexlist", "hotsaleslist", "yuepiaolist"
        let catID: String
        let pageNum: Int
        let yearMonth: String?
        let kindTitle: String
        let highlightTag: String?
    }

    private struct HTMLEndpointSpec: Sendable {
        let urlString: String
        let kindTitle: String
    }

    private static func categoryPairs(for category: RecommendationCategory) -> [(id: String, title: String)] {
        if category.id == RecommendationCategory.rankings.id {
            return [("-1", "起点月票榜")]
        }
        switch category.id {
        case RecommendationCategory.xuanhuan.id:
            return [("21", "起点玄幻"), ("1", "起点奇幻")]
        case RecommendationCategory.xianxia.id:
            return [("22", "起点仙侠"), ("2", "起点武侠")]
        case RecommendationCategory.urban.id:
            return [("4", "起点都市"), ("15", "起点现实")]
        case RecommendationCategory.history.id:
            return [("5", "起点历史"), ("6", "起点军事")]
        case RecommendationCategory.scifi.id:
            return [("9", "起点科幻"), ("20109", "起点诸天")]
        case RecommendationCategory.gaming.id:
            return [("7", "起点游戏"), ("8", "起点体育")]
        case RecommendationCategory.mystery.id:
            return [("10", "起点悬疑")]
        case RecommendationCategory.lightnovel.id:
            return [("12", "起点轻小说")]
        default:
            return []
        }
    }

    private static func jsonEndpointSpecs(
        for category: RecommendationCategory,
        catPairs: [(id: String, title: String)],
        page: Int,
        now: Date
    ) -> [JSONEndpointSpec] {
        guard let primary = catPairs.first else { return [] }
        let currentYM = OfficialRankingHelpers.yearMonthString(monthsBack: 0, from: now)

        if category.id == RecommendationCategory.rankings.id {
            if page == 1 {
                var specs: [JSONEndpointSpec] = [
                    // High-priority readership index + 24h bestseller backbone (closest open equivalent to 出圈指数)
                    JSONEndpointSpec(rankEndpoint: "readIndexlist", catID: "-1", pageNum: 1, yearMonth: nil, kindTitle: "起点高热精选", highlightTag: "高热精选"),
                    JSONEndpointSpec(rankEndpoint: "hotsaleslist", catID: "-1", pageNum: 1, yearMonth: nil, kindTitle: "起点畅销榜", highlightTag: nil)
                ]
                // Full current-month site-wide monthly ticket Top 100 (pages 1..5)
                for p in 1...5 {
                    specs.append(JSONEndpointSpec(rankEndpoint: "yuepiaolist", catID: "-1", pageNum: p, yearMonth: currentYM, kindTitle: "起点月票榜", highlightTag: nil))
                }
                return specs
            }
            // Page 2+: dig #101..#200, #201..#300... (site-wide monthly ticket supports up to 1000 / 50 pages)
            let startP = (page - 1) * 5 + 1
            let endP = min(startP + 4, 50)
            guard startP <= endP else { return [] }
            var specs: [JSONEndpointSpec] = []
            if page <= 10 {
                specs.append(JSONEndpointSpec(rankEndpoint: "readIndexlist", catID: "-1", pageNum: page, yearMonth: nil, kindTitle: "起点高热精选", highlightTag: "高热精选"))
            }
            for p in startP...endP {
                specs.append(JSONEndpointSpec(rankEndpoint: "yuepiaolist", catID: "-1", pageNum: p, yearMonth: currentYM, kindTitle: "起点月票榜", highlightTag: nil))
            }
            return specs
        }

        if page == 1 {
            var specs: [JSONEndpointSpec] = [
                // Per-category high-priority pinning: ReadIndex Top 20 + 24h Hotsales Top 20 lead each category
                JSONEndpointSpec(rankEndpoint: "readIndexlist", catID: primary.id, pageNum: 1, yearMonth: nil, kindTitle: primary.title, highlightTag: "高热精选"),
                JSONEndpointSpec(rankEndpoint: "hotsaleslist", catID: primary.id, pageNum: 1, yearMonth: nil, kindTitle: primary.title, highlightTag: nil)
            ]
            // Full current-month per-category monthly ticket Top 100 (pages 1..5, exact parity with Qidian App)
            for p in 1...5 {
                specs.append(JSONEndpointSpec(rankEndpoint: "yuepiaolist", catID: primary.id, pageNum: p, yearMonth: currentYM, kindTitle: primary.title, highlightTag: nil))
            }
            // Secondary sub-category (e.g. 奇幻/武侠/现实/军事/诸天/体育): current-month Top 60 + Hotsales Top 20
            if catPairs.count > 1 {
                let secondary = catPairs[1]
                specs.append(JSONEndpointSpec(rankEndpoint: "hotsaleslist", catID: secondary.id, pageNum: 1, yearMonth: nil, kindTitle: secondary.title, highlightTag: nil))
                for p in 1...3 {
                    specs.append(JSONEndpointSpec(rankEndpoint: "yuepiaolist", catID: secondary.id, pageNum: p, yearMonth: currentYM, kindTitle: secondary.title, highlightTag: nil))
                }
            }
            return specs
        }

        // Page 2+: dig deeper into category ReadIndex (#21..#100), Hotsales (#21..#100), secondary #61..#100, and prior month monthly tickets
        var specs: [JSONEndpointSpec] = []
        let readStart = (page - 1) * 2
        let readEnd = min(readStart + 1, 10)
        if readStart <= readEnd {
            for p in readStart...readEnd {
                specs.append(JSONEndpointSpec(rankEndpoint: "readIndexlist", catID: primary.id, pageNum: p, yearMonth: nil, kindTitle: primary.title, highlightTag: "高热精选"))
            }
        }
        let hotStart = (page - 1) * 2
        let hotEnd = min(hotStart + 1, 5)
        if hotStart <= hotEnd {
            for p in hotStart...hotEnd {
                specs.append(JSONEndpointSpec(rankEndpoint: "hotsaleslist", catID: primary.id, pageNum: p, yearMonth: nil, kindTitle: primary.title, highlightTag: nil))
            }
        }
        if page == 2, catPairs.count > 1 {
            let secondary = catPairs[1]
            for p in 4...5 {
                specs.append(JSONEndpointSpec(rankEndpoint: "yuepiaolist", catID: secondary.id, pageNum: p, yearMonth: currentYM, kindTitle: secondary.title, highlightTag: nil))
            }
        }
        let monthsBack = page - 1
        if monthsBack <= 6 {
            let prevYM = OfficialRankingHelpers.yearMonthString(monthsBack: monthsBack, from: now)
            for p in 1...3 {
                specs.append(JSONEndpointSpec(rankEndpoint: "yuepiaolist", catID: primary.id, pageNum: p, yearMonth: prevYM, kindTitle: primary.title, highlightTag: nil))
            }
        }
        return specs
    }

    private static func fallbackHTMLSpecs(
        for category: RecommendationCategory,
        catPairs: [(id: String, title: String)],
        page: Int,
        now: Date
    ) -> [HTMLEndpointSpec] {
        guard page == 1 else {
            let ym = OfficialRankingHelpers.yearMonthString(monthsBack: min(page - 1, 6), from: now)
            return catPairs.map {
                HTMLEndpointSpec(urlString: "https://m.qidian.com/rank/yuepiao/catid\($0.id)/\(ym)/", kindTitle: $0.title)
            }
        }
        var specs: [HTMLEndpointSpec] = []
        for pair in catPairs {
            specs.append(HTMLEndpointSpec(urlString: "https://m.qidian.com/rank/readindex/catid\(pair.id)/", kindTitle: pair.title))
            specs.append(HTMLEndpointSpec(urlString: "https://m.qidian.com/rank/hotsales/catid\(pair.id)/", kindTitle: pair.title))
            specs.append(HTMLEndpointSpec(urlString: "https://m.qidian.com/rank/yuepiao/catid\(pair.id)/", kindTitle: pair.title))
        }
        return specs
    }

    public static func extractCSRFToken(from response: HTTPResponse, requestURL: URL) -> String? {
        if let setCookie = response.headers.first(where: { $0.key.caseInsensitiveCompare("Set-Cookie") == .orderedSame })?.value,
           let match = csrfCookieRegex.firstMatch(in: setCookie, range: NSRange(setCookie.startIndex..., in: setCookie)),
           match.numberOfRanges > 1,
           let range = Range(match.range(at: 1), in: setCookie) {
            let token = String(setCookie[range]).trimmingCharacters(in: .whitespacesAndNewlines)
            if !token.isEmpty { return token }
        }
        if let cookies = HTTPCookieStorage.shared.cookies(for: requestURL),
           let cookie = cookies.first(where: { $0.name == "_csrfToken" }),
           !cookie.value.isEmpty {
            return cookie.value
        }
        return nil
    }

    private func fetchSessionAndPage1(catID: String, kindTitle: String) async -> (csrf: String?, page1Books: [SearchBook]) {
        guard let url = URL(string: "https://m.qidian.com/rank/yuepiao/catid\(catID)/") else {
            return (nil, [])
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(OfficialRankingHelpers.mobileUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        do {
            let response = try await transport.data(for: request)
            guard response.statusCode == 200, !response.data.isEmpty else {
                return (nil, [])
            }
            let csrf = Self.extractCSRFToken(from: response, requestURL: url)
            let books = Self.parseRankHTML(response.decodedText, kindTitle: kindTitle)
            return (csrf, books)
        } catch {
            return (nil, [])
        }
    }

    private func fetchJSONSpec(_ spec: JSONEndpointSpec, csrfToken: String) async -> [SearchBook] {
        var components = URLComponents(string: "https://m.qidian.com/webcommon/rank/\(spec.rankEndpoint)")
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "gender", value: "male"),
            URLQueryItem(name: "pageNum", value: "\(spec.pageNum)"),
            URLQueryItem(name: "catId", value: spec.catID),
            URLQueryItem(name: "_csrfToken", value: csrfToken)
        ]
        if let yearMonth = spec.yearMonth, !yearMonth.isEmpty {
            queryItems.append(URLQueryItem(name: "yearmonth", value: yearMonth))
        }
        components?.queryItems = queryItems
        guard let url = components?.url else { return [] }

        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(OfficialRankingHelpers.mobileUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.setValue("https://m.qidian.com/rank/yuepiao/catid\(spec.catID)/", forHTTPHeaderField: "Referer")
        request.setValue("_csrfToken=\(csrfToken)", forHTTPHeaderField: "Cookie")

        do {
            let response = try await transport.data(for: request)
            guard response.statusCode == 200, !response.data.isEmpty else { return [] }
            return Self.parseRankJSON(response.data, kindTitle: spec.kindTitle, highlightTag: spec.highlightTag)
        } catch {
            return []
        }
    }

    private func fetchHTMLSpec(_ spec: HTMLEndpointSpec) async -> [SearchBook] {
        guard let url = URL(string: spec.urlString) else { return [] }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(OfficialRankingHelpers.mobileUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        do {
            let response = try await transport.data(for: request)
            guard response.statusCode == 200, !response.data.isEmpty else { return [] }
            return Self.parseRankHTML(response.decodedText, kindTitle: spec.kindTitle)
        } catch {
            return []
        }
    }

    public static func parseRankJSON(
        _ data: Data,
        kindTitle: String,
        highlightTag: String? = nil
    ) -> [SearchBook] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        if let code = root["code"] as? Int, code != 0 { return [] }
        let payload = (root["data"] as? [String: Any]) ?? root
        guard let records = payload["records"] as? [[String: Any]], !records.isEmpty else { return [] }
        return parseRecordsArray(records, kindTitle: kindTitle, highlightTag: highlightTag)
    }

    private static func parseRecordsArray(
        _ records: [[String: Any]],
        kindTitle: String,
        highlightTag: String?
    ) -> [SearchBook] {
        var books: [SearchBook] = []
        books.reserveCapacity(records.count)
        var seenIDs = Set<String>()

        for record in records {
            let bid = String(describing: record["bid"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !bid.isEmpty, bid != "<null>", seenIDs.insert(bid).inserted else { continue }

            let rawTitle = ((record["bName"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanedTitle = OfficialRankingHelpers.cleanEditorialTitle(rawTitle)
            guard !cleanedTitle.isEmpty else { continue }

            let rawAuthor = ((record["bAuth"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let author = OfficialRankingHelpers.cleanEditorialAuthor(rawAuthor)
            let cat = ((record["cat"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let subCat = ((record["subCat"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let desc = ((record["desc"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let wordCount = ((record["cnt"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

            var kindParts: [String] = []
            if !cat.isEmpty {
                kindParts.append(cat)
            } else if !subCat.isEmpty {
                kindParts.append(subCat)
            }
            if let highlightTag, !highlightTag.isEmpty {
                kindParts.append(highlightTag)
            }

            var book = SearchBook(
                bookURL: "https://m.qidian.com/book/\(bid)/",
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: cleanedTitle,
                author: author
            )
            book.coverURL = Self.coverURL(forBookID: bid)
            book.intro = desc.isEmpty ? nil : desc
            book.wordCount = wordCount.isEmpty ? nil : wordCount
            book.kind = kindParts.isEmpty ? kindTitle : kindParts.joined(separator: ",")
            book.originOrder = Int.max - 1
            books.append(book)
        }
        return books
    }

    public static func parseRankHTML(_ html: String, kindTitle: String) -> [SearchBook] {
        // Prefer structured SSR pageContext JSON if embedded in modern m.qidian.com pages.
        if let match = ssrPageContextRegex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
           match.numberOfRanges > 1,
           let range = Range(match.range(at: 1), in: html),
           let jsonData = String(html[range]).data(using: .utf8),
           let root = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
           let pageContext = root["pageContext"] as? [String: Any],
           let pageProps = pageContext["pageProps"] as? [String: Any],
           let pageData = pageProps["pageData"] as? [String: Any],
           let records = pageData["records"] as? [[String: Any]],
           !records.isEmpty {
            let parsed = parseRecordsArray(records, kindTitle: kindTitle, highlightTag: nil)
            if !parsed.isEmpty { return parsed }
        }

        guard let doc = try? SwiftSoup.parse(html) else { return [] }
        let items: Elements
        if let listItems = try? doc.select("div.y-list__item"), !listItems.isEmpty() {
            items = listItems
        } else if let anchorItems = try? doc.select("a[href*=/book/]"), !anchorItems.isEmpty() {
            items = anchorItems
        } else {
            return []
        }

        var books: [SearchBook] = []
        books.reserveCapacity(items.size())
        var seenURLs = Set<String>()

        for item in items.array() {
            let link: Element
            if item.tagName().lowercased() == "a" {
                link = item
            } else if let found = try? item.select("a[href*=/book/]").first() {
                link = found
            } else {
                continue
            }

            let rawHref = ((try? link.attr("href")) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let bookURL = OfficialRankingHelpers.normalizeURL(rawHref, defaultHost: "m.qidian.com")
            guard !bookURL.isEmpty, seenURLs.insert(bookURL).inserted else { continue }

            let rawTitle = ((try? link.select("h2").first()?.text()) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !rawTitle.isEmpty else { continue }

            var coverURL: String?
            if let img = try? link.select("img").first() {
                let dataSrc = ((try? img.attr("data-src")) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let src = ((try? img.attr("src")) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let chosen = !dataSrc.isEmpty ? dataSrc : src
                let normalized = OfficialRankingHelpers.normalizeURL(chosen, defaultHost: "bookcover.yuewen.com")
                if !normalized.isEmpty, !normalized.contains("b412ecf2") {
                    coverURL = normalized
                }
            }

            let intro = ((try? link.select("p[class*=bookDesc]").first()?.text()) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            var author = ""
            var categoryTag = ""
            var wordCount: String?
            let metaText = ((try? link.select("p[class*=subTitle]").first()?.text()) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !metaText.isEmpty {
                let parts = metaText
                    .components(separatedBy: "·")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                if let first = parts.first {
                    author = first
                }
                for part in parts.dropFirst() {
                    if part.contains("字") || part.contains("万") {
                        wordCount = part
                    } else if categoryTag.isEmpty {
                        categoryTag = part
                    }
                }
            }

            var book = SearchBook(
                bookURL: bookURL,
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: rawTitle,
                author: author
            )
            book.coverURL = coverURL
            book.intro = intro.isEmpty ? nil : intro
            book.wordCount = wordCount
            book.kind = categoryTag.isEmpty ? kindTitle : categoryTag
            book.originOrder = Int.max - 1
            books.append(book)
        }
        return books
    }
}

public struct QQReadingRankingProvider: Sendable {
    public static let virtualSourceURL = OfficialRankingPlatform.qqReading.virtualSourceURL
    public static let virtualSourceName = OfficialRankingPlatform.qqReading.displayName

    private static let bookIDRegex = try! NSRegularExpression(pattern: #"/book-detail/(\d+)"#)
    private static let cateIDRegex = try! NSRegularExpression(pattern: #"/book-cate/(\d+)-"#)

    public struct CategoryFilter: Sendable {
        public let allowedCategoryIDs: Set<String>
        public let allowedKeywords: [String]

        public init(allowedCategoryIDs: Set<String>, allowedKeywords: [String]) {
            self.allowedCategoryIDs = allowedCategoryIDs
            self.allowedKeywords = allowedKeywords
        }

        func matches(categoryID: String?, categoryName: String) -> Bool {
            if let categoryID, allowedCategoryIDs.contains(categoryID) {
                return true
            }
            if !categoryName.isEmpty, allowedKeywords.contains(where: { categoryName.contains($0) }) {
                return true
            }
            return false
        }
    }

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
        OfficialRankingPlatform.qqReading.supports(category)
    }

    public static func virtualSource() -> BookSource {
        OfficialRankingPlatform.qqReading.virtualSource()
    }

    public static func coverURL(forBookID bid: String) -> String? {
        guard let numeric = Int(bid), numeric > 0 else { return nil }
        return "https://wfqqreader-1252317822.image.myqcloud.com/cover/\(numeric % 1000)/\(bid)/t6_\(bid).jpg"
    }

    public func fetch(category: RecommendationCategory, page: Int = 1) async -> [SearchBook] {
        guard Self.supports(category) else { return [] }
        let targetPage = max(page, 1)
        let specs = Self.endpointSpecs(for: category, page: targetPage)
        guard !specs.isEmpty else { return [] }

        var indexedBatches: [(Int, [SearchBook])] = []
        // ubook.reader.qq.com JSON API handles 6 concurrent requests cleanly; pace book.qq.com SSR HTML to 2.
        let hasHTMLSpec = specs.contains { !$0.isJSONAPI }
        let maxConcurrent = hasHTMLSpec ? 2 : 6
        await withTaskGroup(of: (Int, [SearchBook]).self) { group in
            var nextIndex = 0
            func enqueue() {
                guard !Task.isCancelled, nextIndex < specs.count else { return }
                let specIndex = nextIndex
                let spec = specs[specIndex]
                nextIndex += 1
                group.addTask {
                    (specIndex, await fetchSpec(spec))
                }
            }
            for _ in 0..<min(maxConcurrent, specs.count) {
                enqueue()
            }
            while let item = await group.next() {
                indexedBatches.append(item)
                enqueue()
            }
        }
        return OfficialRankingHelpers.mergeOrderedBatches(indexedBatches)
    }

    private struct EndpointSpec: Sendable {
        let urlString: String
        let kindTitle: String
        let forcedStatus: String?
        let filter: CategoryFilter?
        let isJSONAPI: Bool

        init(
            urlString: String,
            kindTitle: String,
            forcedStatus: String? = nil,
            filter: CategoryFilter? = nil,
            isJSONAPI: Bool = false
        ) {
            self.urlString = urlString
            self.kindTitle = kindTitle
            self.forcedStatus = forcedStatus
            self.filter = filter
            self.isJSONAPI = isJSONAPI
        }
    }

    // Official QQReading mobile web JSON API (ubook.reader.qq.com): 20 books/page, up to 10 pages = 200 books/category.
    private static func ubookRankSpecs(
        columnID: Int,
        title: String,
        pageRange: ClosedRange<Int>,
        forcedStatus: String? = nil
    ) -> [EndpointSpec] {
        pageRange.map { pageIndex in
            EndpointSpec(
                urlString: "https://ubook.reader.qq.com/api/book/rank?columnId=\(columnID)&pageIndex=\(pageIndex)&pageSize=20",
                kindTitle: title,
                forcedStatus: forcedStatus,
                filter: nil,
                isJSONAPI: true
            )
        }
    }

    private static func monthlyWindow(page: Int, pagesPerBatch: Int = 5, maxPage: Int = 10) -> ClosedRange<Int>? {
        let start = (max(page, 1) - 1) * pagesPerBatch + 1
        let end = min(start + pagesPerBatch - 1, maxPage)
        guard start <= end else { return nil }
        return start...end
    }

    // Used for 近期完结 (book.qq.com cycle-3 = 上架300天内完结, avoiding 10-year-old completed classics).
    private static func htmlFinishRankURL(slug: String, cycle: Int = 3, page: Int) -> String {
        let clamped = min(max(page, 1), 8)
        if clamped == 1 {
            return "https://book.qq.com/book-rank/\(slug)/cycle-\(cycle)"
        }
        return "https://book.qq.com/book-rank/\(slug)/cycle-\(cycle)-\(clamped)"
    }

    private static func endpointSpecs(for category: RecommendationCategory, page: Int) -> [EndpointSpec] {
        switch category.id {
        case RecommendationCategory.rankings.id:
            var specs: [EndpointSpec] = []
            if let maleRange = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) {
                // 男频当月月票总榜 (543063): #1..#100 on page 1, #101..#200 on page 2
                specs += ubookRankSpecs(columnID: 543063, title: "QQ阅读男频月票榜", pageRange: maleRange)
            }
            if let femaleRange = monthlyWindow(page: page, pagesPerBatch: 3, maxPage: 10) {
                // 女频当月月票总榜 (543100): #1..#60 on page 1
                specs += ubookRankSpecs(columnID: 543100, title: "QQ阅读女频月票榜", pageRange: femaleRange)
            }
            return specs

        case RecommendationCategory.completed.id:
            let rankStart = (max(page, 1) - 1) * 2 + 1
            let rankEnd = min(rankStart + 1, 8)
            guard rankStart <= rankEnd else { return [] }
            var specs: [EndpointSpec] = []
            for p in rankStart...rankEnd {
                specs.append(EndpointSpec(urlString: htmlFinishRankURL(slug: "male-finish", cycle: 3, page: p), kindTitle: "QQ阅读近期完本", forcedStatus: "完结"))
                specs.append(EndpointSpec(urlString: htmlFinishRankURL(slug: "female-finish", cycle: 3, page: p), kindTitle: "QQ阅读女频近期完本", forcedStatus: "完结"))
            }
            return specs

        case RecommendationCategory.xuanhuan.id:
            var specs: [EndpointSpec] = []
            if let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542802, title: "QQ阅读玄幻月票", pageRange: primary)
            }
            if let secondary = monthlyWindow(page: page, pagesPerBatch: 2, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542809, title: "QQ阅读奇幻月票", pageRange: secondary)
            }
            return specs

        case RecommendationCategory.xianxia.id:
            var specs: [EndpointSpec] = []
            if let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542805, title: "QQ阅读仙侠月票", pageRange: primary)
            }
            if let secondary = monthlyWindow(page: page, pagesPerBatch: 2, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542810, title: "QQ阅读武侠月票", pageRange: secondary)
            }
            return specs

        case RecommendationCategory.urban.id:
            var specs: [EndpointSpec] = []
            if let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542803, title: "QQ阅读都市月票", pageRange: primary)
            }
            if let secondary = monthlyWindow(page: page, pagesPerBatch: 2, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542812, title: "QQ阅读现实月票", pageRange: secondary)
            }
            return specs

        case RecommendationCategory.history.id:
            var specs: [EndpointSpec] = []
            if let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542806, title: "QQ阅读历史月票", pageRange: primary)
            }
            if let secondary = monthlyWindow(page: page, pagesPerBatch: 2, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542808, title: "QQ阅读军事月票", pageRange: secondary)
            }
            return specs

        case RecommendationCategory.scifi.id:
            guard let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) else { return [] }
            return ubookRankSpecs(columnID: 542804, title: "QQ阅读科幻月票", pageRange: primary)

        case RecommendationCategory.gaming.id:
            var specs: [EndpointSpec] = []
            // QQ阅读男频游戏畅销(上架120天内 542829 + 上架300天内 542839) + 体育月票(542811)
            if let sell120 = monthlyWindow(page: page, pagesPerBatch: 3, maxPage: 9) {
                specs += ubookRankSpecs(columnID: 542829, title: "QQ阅读游戏畅销", pageRange: sell120)
                specs += ubookRankSpecs(columnID: 542839, title: "QQ阅读游戏热榜", pageRange: sell120)
            }
            if let sports = monthlyWindow(page: page, pagesPerBatch: 3, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542811, title: "QQ阅读体育月票", pageRange: sports)
            }
            return specs

        case RecommendationCategory.mystery.id:
            guard let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) else { return [] }
            return ubookRankSpecs(columnID: 542807, title: "QQ阅读悬疑月票", pageRange: primary)

        case RecommendationCategory.lightnovel.id:
            var specs: [EndpointSpec] = []
            // QQ阅读男频轻小说畅销(上架120天内 542826 + 上架300天内 542836) + 轻小说潜力(542857)
            if let sellRange = monthlyWindow(page: page, pagesPerBatch: 3, maxPage: 9) {
                specs += ubookRankSpecs(columnID: 542826, title: "QQ阅读轻小说畅销", pageRange: sellRange)
                specs += ubookRankSpecs(columnID: 542836, title: "QQ阅读轻小说热榜", pageRange: sellRange)
            }
            if let extraRange = monthlyWindow(page: page, pagesPerBatch: 2, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542857, title: "QQ阅读轻小说潜力", pageRange: extraRange)
            }
            return specs

        case RecommendationCategory.ancientRomance.id:
            guard let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) else { return [] }
            return ubookRankSpecs(columnID: 542613, title: "QQ阅读古言月票", pageRange: primary)

        case RecommendationCategory.modernRomance.id:
            guard let primary = monthlyWindow(page: page, pagesPerBatch: 5, maxPage: 10) else { return [] }
            return ubookRankSpecs(columnID: 542612, title: "QQ阅读现言月票", pageRange: primary)

        case RecommendationCategory.youthRomance.id:
            var specs: [EndpointSpec] = []
            if let r3 = monthlyWindow(page: page, pagesPerBatch: 3, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542614, title: "QQ阅读幻言月票", pageRange: r3)
            }
            if let r2 = monthlyWindow(page: page, pagesPerBatch: 2, maxPage: 10) {
                specs += ubookRankSpecs(columnID: 542616, title: "QQ阅读女频仙侠月票", pageRange: r2)
                specs += ubookRankSpecs(columnID: 542618, title: "QQ阅读青春月票", pageRange: r2)
                specs += ubookRankSpecs(columnID: 542615, title: "QQ阅读女频科幻月票", pageRange: r2)
            }
            return specs

        default:
            return []
        }
    }

    private func fetchSpec(_ spec: EndpointSpec) async -> [SearchBook] {
        guard let url = URL(string: spec.urlString) else { return [] }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(OfficialRankingHelpers.desktopUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        if spec.isJSONAPI {
            request.setValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
            request.setValue("https://ubook.reader.qq.com/book-rank/", forHTTPHeaderField: "Referer")
            do {
                let response = try await transport.data(for: request)
                guard response.statusCode == 200, !response.data.isEmpty else { return [] }
                return Self.parseRankJSON(response.data, kindTitle: spec.kindTitle, forcedStatus: spec.forcedStatus)
            } catch {
                return []
            }
        }

        // Retry up to 3 attempts with brief backoff when book.qq.com returns an intermittent empty SSR shell.
        for attempt in 0..<3 {
            do {
                let response = try await transport.data(for: request)
                guard response.statusCode == 200, !response.data.isEmpty else { continue }
                let parsed = Self.parseRankHTML(
                    response.decodedText,
                    kindTitle: spec.kindTitle,
                    forcedStatus: spec.forcedStatus,
                    categoryFilter: spec.filter
                )
                if !parsed.isEmpty || spec.filter != nil {
                    return parsed
                }
            } catch {
                if attempt == 2 { return [] }
            }
            if attempt < 2 {
                try? await Task.sleep(nanoseconds: 250_000_000)
            }
        }
        return []
    }

    public static func parseRankJSON(
        _ data: Data,
        kindTitle: String,
        forcedStatus: String? = nil
    ) -> [SearchBook] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        if let code = root["code"] as? Int, code != 0 { return [] }
        guard let payload = root["data"] as? [String: Any],
              let column = payload["column"] as? [String: Any],
              let items = column["books"] as? [[String: Any]] else { return [] }

        var books: [SearchBook] = []
        books.reserveCapacity(items.count)
        var seenIDs = Set<String>()

        for item in items {
            let bid = String(describing: item["id"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !bid.isEmpty, bid != "<null>", seenIDs.insert(bid).inserted else { continue }

            let rawTitle = ((item["title"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanedTitle = OfficialRankingHelpers.cleanEditorialTitle(rawTitle)
            guard !cleanedTitle.isEmpty else { continue }

            let rawAuthor = ((item["author"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let author = OfficialRankingHelpers.cleanEditorialAuthor(rawAuthor)
            let intro = ((item["intro"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let lastChapter = ((item["lastChapterName"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

            var categoryTag = ""
            if let categories = item["categories"] as? [[String: Any]] {
                let names = categories.compactMap { ($0["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty && $0 != "小说" && $0 != "女生" && $0 != "男生" }
                if let primaryCat = names.first {
                    categoryTag = primaryCat
                }
            }

            guard !RecommendationContentGuard.containsBaihe(name: cleanedTitle, kind: categoryTag, intro: intro) else {
                continue
            }

            var statusText = forcedStatus ?? ""
            if statusText.isEmpty {
                if let isFinished = item["finished"] as? Bool {
                    statusText = isFinished ? "完结" : "连载"
                } else if let finNum = item["finished"] as? NSNumber {
                    statusText = finNum.intValue == 1 ? "完结" : "连载"
                }
            }

            var wordCount: String?
            if let totalWords = (item["totalWords"] as? NSNumber)?.doubleValue, totalWords >= 1_000 {
                if totalWords >= 10_000 {
                    let wan = totalWords / 10_000.0
                    wordCount = wan.truncatingRemainder(dividingBy: 1) < 0.05
                        ? "\(Int(wan))万字"
                        : String(format: "%.1f万字", wan)
                } else {
                    wordCount = "\(Int(totalWords))字"
                }
            }

            var kindParts: [String] = []
            if !categoryTag.isEmpty { kindParts.append(categoryTag) }
            if !statusText.isEmpty { kindParts.append(statusText) }

            let rawCover = ((item["cover"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let coverURL = rawCover.hasPrefix("http") ? rawCover : Self.coverURL(forBookID: bid)

            var book = SearchBook(
                bookURL: "https://book.qq.com/book-detail/\(bid)",
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: cleanedTitle,
                author: author
            )
            book.coverURL = coverURL
            book.intro = intro.isEmpty ? nil : intro
            book.wordCount = wordCount
            book.latestChapterTitle = lastChapter.isEmpty ? nil : lastChapter
            book.kind = kindParts.isEmpty ? kindTitle : kindParts.joined(separator: ",")
            book.originOrder = Int.max - 1
            books.append(book)
        }
        return books
    }

    public static func parseRankHTML(
        _ html: String,
        kindTitle: String,
        forcedStatus: String? = nil,
        categoryFilter: CategoryFilter? = nil
    ) -> [SearchBook] {
        guard let doc = try? SwiftSoup.parse(html),
              let cards = try? doc.select("div.book-large"), !cards.isEmpty() else { return [] }

        var books: [SearchBook] = []
        books.reserveCapacity(cards.size())
        var seenIDs = Set<String>()

        for card in cards.array() {
            guard let detailLink = try? card.select("a[href*=/book-detail/]").first() else { continue }
            let href = ((try? detailLink.attr("href")) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard let bid = OfficialRankingHelpers.firstDigits(matching: bookIDRegex, in: href),
                  seenIDs.insert(bid).inserted else { continue }

            let rawTitle = ((try? card.select("h4.title").first()?.text()) ?? (try? detailLink.attr("title")) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanedTitle = OfficialRankingHelpers.cleanEditorialTitle(rawTitle)
            guard !cleanedTitle.isEmpty else { continue }

            let intro = ((try? card.select("p.intro").first()?.text()) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let author = ((try? card.select("p.other a[href*=/book-writer/]").first()?.text()) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            var categoryTag = ""
            var categoryID: String?
            if let cateLink = try? card.select("p.other a[href*=/book-cate/]").first() {
                categoryTag = ((try? cateLink.text()) ?? "")
                    .replacingOccurrences(of: "·", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                let cateHref = (try? cateLink.attr("href")) ?? ""
                categoryID = OfficialRankingHelpers.firstDigits(matching: cateIDRegex, in: cateHref)
            }

            if let categoryFilter, !categoryFilter.matches(categoryID: categoryID, categoryName: categoryTag) {
                continue
            }

            var statusText = forcedStatus ?? ""
            var wordCount: String?
            if let spans = try? card.select("p.other span") {
                for span in spans.array() {
                    let text = ((try? span.text()) ?? "")
                        .replacingOccurrences(of: "·", with: "")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty else { continue }
                    if text.contains("完结") || text.contains("完本") {
                        statusText = "完结"
                    } else if text.contains("连载") && statusText.isEmpty {
                        statusText = "连载"
                    } else if text.contains("字") || text.contains("万") {
                        wordCount = text
                    }
                }
            }

            var kindParts: [String] = []
            if !categoryTag.isEmpty { kindParts.append(categoryTag) }
            if !statusText.isEmpty { kindParts.append(statusText) }

            var book = SearchBook(
                bookURL: "https://book.qq.com/book-detail/\(bid)",
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: cleanedTitle,
                author: author
            )
            book.coverURL = Self.coverURL(forBookID: bid)
            book.intro = intro.isEmpty ? nil : intro
            book.wordCount = wordCount
            book.kind = kindParts.isEmpty ? kindTitle : kindParts.joined(separator: ",")
            book.originOrder = Int.max - 1
            books.append(book)
        }
        return books
    }
}

public struct WeReadRankingProvider: Sendable {
    public static let virtualSourceURL = OfficialRankingPlatform.weRead.virtualSourceURL
    public static let virtualSourceName = OfficialRankingPlatform.weRead.displayName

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
        OfficialRankingPlatform.weRead.supports(category)
    }

    public static func virtualSource() -> BookSource {
        OfficialRankingPlatform.weRead.virtualSource()
    }

    public func fetch(category: RecommendationCategory, page: Int = 1) async -> [SearchBook] {
        guard Self.supports(category) else { return [] }
        let targetPage = max(page, 1)
        let specs = Self.endpointSpecs(for: category, page: targetPage)
        guard !specs.isEmpty else { return [] }

        let isCompletedCategory = category.id == RecommendationCategory.completed.id
        var freshBatches: [(Int, [SearchBook])] = []
        var olderBatches: [(Int, [SearchBook])] = []

        await withTaskGroup(of: (Int, PartitionedBooks).self) { group in
            for (index, spec) in specs.enumerated() {
                group.addTask {
                    (index, await fetchSpecPartitioned(spec))
                }
            }
            for await (index, part) in group {
                freshBatches.append((index, part.fresh))
                olderBatches.append((index, part.older))
            }
        }

        let freshMerged = OfficialRankingHelpers.mergeOrderedBatches(freshBatches)
        if isCompletedCategory || freshMerged.count >= 6 {
            return freshMerged
        }
        // Lightweight supplement fallback only if fewer than 6 fresh titles exist in this batch.
        let combinedBatches = freshBatches + olderBatches.map { ($0.0 + specs.count, $0.1) }
        return Array(OfficialRankingHelpers.mergeOrderedBatches(combinedBatches).prefix(20))
    }

    private struct PartitionedBooks: Sendable {
        let fresh: [SearchBook]
        let older: [SearchBook]
        let allInOrder: [SearchBook]
    }

    private struct EndpointSpec: Sendable {
        let urlString: String
        let kindTitle: String
        let onlyCompleted: Bool
        let onlyNovels: Bool
    }

    private static func apiURL(slug: String, isRank: Bool, offset: Int) -> String {
        let safeOffset = max(offset, 0)
        if isRank {
            return "https://weread.qq.com/web/bookListInCategory/\(slug)?rank=1&maxIndex=\(safeOffset)"
        }
        return "https://weread.qq.com/web/bookListInCategory/\(slug)?maxIndex=\(safeOffset)"
    }

    private static func multiPageSpecs(
        slug: String,
        isRank: Bool,
        title: String,
        page: Int,
        pagesPerBatch: Int,
        onlyCompleted: Bool = false,
        onlyNovels: Bool = false
    ) -> [EndpointSpec] {
        let baseIndex = (max(page, 1) - 1) * pagesPerBatch
        return (0..<pagesPerBatch).map { step in
            EndpointSpec(
                urlString: apiURL(slug: slug, isRank: isRank, offset: (baseIndex + step) * 20),
                kindTitle: title,
                onlyCompleted: onlyCompleted,
                onlyNovels: onlyNovels
            )
        }
    }

    private static func endpointSpecs(for category: RecommendationCategory, page: Int) -> [EndpointSpec] {
        // Lightweight supplement: 2 pages per category focused on 2025-2026 serializing & recent titles.
        switch category.id {
        case RecommendationCategory.rankings.id:
            return multiPageSpecs(slug: "general_novel_rising", isRank: true, title: "微信读书小说飙升", page: page, pagesPerBatch: 2)
        case RecommendationCategory.completed.id:
            return multiPageSpecs(slug: "general_novel_rising", isRank: true, title: "微信读书近期完结", page: page, pagesPerBatch: 2, onlyCompleted: true, onlyNovels: true)
        case RecommendationCategory.xuanhuan.id:
            return multiPageSpecs(slug: "1900001", isRank: false, title: "微信读书玄幻", page: page, pagesPerBatch: 2)
        case RecommendationCategory.xianxia.id:
            return multiPageSpecs(slug: "1900003", isRank: false, title: "微信读书仙侠武侠", page: page, pagesPerBatch: 2)
        case RecommendationCategory.urban.id:
            return multiPageSpecs(slug: "1900002", isRank: false, title: "微信读书都市", page: page, pagesPerBatch: 2)
        case RecommendationCategory.history.id:
            return multiPageSpecs(slug: "1900008", isRank: false, title: "微信读书历史架空", page: page, pagesPerBatch: 2)
        case RecommendationCategory.scifi.id:
            return multiPageSpecs(slug: "1900010", isRank: false, title: "微信读书科幻", page: page, pagesPerBatch: 2)
        case RecommendationCategory.gaming.id:
            return multiPageSpecs(slug: "1900009", isRank: false, title: "微信读书游戏竞技", page: page, pagesPerBatch: 2)
        case RecommendationCategory.mystery.id:
            return multiPageSpecs(slug: "1900012", isRank: false, title: "微信读书悬疑灵异", page: page, pagesPerBatch: 2)
        case RecommendationCategory.lightnovel.id:
            return multiPageSpecs(slug: "1900007", isRank: false, title: "微信读书轻小说同人", page: page, pagesPerBatch: 2)
        case RecommendationCategory.ancientRomance.id:
            return multiPageSpecs(slug: "2000005", isRank: false, title: "微信读书古言", page: page, pagesPerBatch: 2)
        case RecommendationCategory.modernRomance.id:
            return multiPageSpecs(slug: "2000003", isRank: false, title: "微信读书现言", page: page, pagesPerBatch: 2)
        case RecommendationCategory.danmei.id:
            return multiPageSpecs(slug: "2000015", isRank: false, title: "微信读书纯爱", page: page, pagesPerBatch: 2)
        case RecommendationCategory.youthRomance.id:
            return multiPageSpecs(slug: "2000011", isRank: false, title: "微信读书青春言情", page: page, pagesPerBatch: 2)
        default:
            return []
        }
    }

    private func fetchSpecPartitioned(_ spec: EndpointSpec) async -> PartitionedBooks {
        guard let url = URL(string: spec.urlString) else {
            return PartitionedBooks(fresh: [], older: [], allInOrder: [])
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(OfficialRankingHelpers.desktopUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        do {
            let response = try await transport.data(for: request)
            guard response.statusCode == 200, !response.data.isEmpty else {
                return PartitionedBooks(fresh: [], older: [], allInOrder: [])
            }
            return Self.parseCategoryJSONPartitioned(
                response.data,
                kindTitle: spec.kindTitle,
                onlyCompleted: spec.onlyCompleted,
                onlyNovels: spec.onlyNovels,
                minimumPublishYear: 2025
            )
        } catch {
            return PartitionedBooks(fresh: [], older: [], allInOrder: [])
        }
    }

    private static func isNovelCategory(_ category: String) -> Bool {
        let novelMarkers = ["小说", "言情", "玄幻", "仙侠", "武侠", "科幻", "悬疑", "纯爱", "穿越", "快穿", "架空", "同人", "推理"]
        return novelMarkers.contains { category.contains($0) }
    }

    public static func parseCategoryJSON(
        _ data: Data,
        kindTitle: String,
        onlyCompleted: Bool = false,
        onlyNovels: Bool = false,
        preferRecentAndSerial: Bool = false,
        minimumPublishYear: Int = 2024
    ) -> [SearchBook] {
        let partitioned = parseCategoryJSONPartitioned(
            data,
            kindTitle: kindTitle,
            onlyCompleted: onlyCompleted,
            onlyNovels: onlyNovels,
            minimumPublishYear: minimumPublishYear
        )
        return preferRecentAndSerial ? partitioned.fresh : partitioned.allInOrder
    }

    private static func parseCategoryJSONPartitioned(
        _ data: Data,
        kindTitle: String,
        onlyCompleted: Bool,
        onlyNovels: Bool,
        minimumPublishYear: Int
    ) -> PartitionedBooks {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = root["books"] as? [[String: Any]] else {
            return PartitionedBooks(fresh: [], older: [], allInOrder: [])
        }

        var fresh: [SearchBook] = []
        var older: [SearchBook] = []
        var allInOrder: [SearchBook] = []
        allInOrder.reserveCapacity(items.count)
        var seenIDs = Set<String>()

        for item in items {
            guard let info = item["bookInfo"] as? [String: Any] else { continue }
            let bookID = String(describing: info["bookId"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !bookID.isEmpty, bookID != "<null>", seenIDs.insert(bookID).inserted else { continue }

            let rawCategory = ((info["category"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if onlyNovels && !rawCategory.isEmpty && !isNovelCategory(rawCategory) {
                continue
            }

            let finishedVal = (info["finished"] as? Int) ?? (info["finished"] as? NSNumber)?.intValue
            if onlyCompleted && finishedVal != 1 {
                continue
            }

            let rawTitle = ((info["title"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanedTitle = OfficialRankingHelpers.cleanEditorialTitle(rawTitle)
            guard !cleanedTitle.isEmpty else { continue }

            let rawAuthor = ((info["author"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let author = OfficialRankingHelpers.cleanEditorialAuthor(rawAuthor)
            let cover = ((info["cover"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let intro = ((info["intro"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let publishYear = OfficialRankingHelpers.extractYear(from: info["publishTime"] as? String)

            var compactCategory = rawCategory
            for prefix in ["男生小说-", "女生小说-", "精品小说-", "历史-", "文学-"] where compactCategory.hasPrefix(prefix) {
                compactCategory = String(compactCategory.dropFirst(prefix.count))
                break
            }

            var kindParts: [String] = []
            if !compactCategory.isEmpty { kindParts.append(compactCategory) }
            if let finishedVal {
                kindParts.append(finishedVal == 1 ? "完结" : "连载")
            }

            var book = SearchBook(
                bookURL: "https://weread.qq.com/web/bookDetail/\(bookID)",
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: cleanedTitle,
                author: author
            )
            book.coverURL = cover.hasPrefix("http") ? cover : nil
            book.intro = intro.isEmpty ? nil : intro
            book.kind = kindParts.isEmpty ? kindTitle : kindParts.joined(separator: ",")
            book.originOrder = Int.max - 1
            allInOrder.append(book)

            let isFresh = (finishedVal == 0) || ((publishYear ?? 0) >= minimumPublishYear)
            if isFresh {
                fresh.append(book)
            } else {
                older.append(book)
            }
        }
        return PartitionedBooks(fresh: fresh, older: older, allInOrder: allInOrder)
    }
}

public struct FanqieRankingProvider: Sendable {
    public static let virtualSourceURL = OfficialRankingPlatform.fanqie.virtualSourceURL
    public static let virtualSourceName = OfficialRankingPlatform.fanqie.displayName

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
        OfficialRankingPlatform.fanqie.supports(category)
    }

    public static func virtualSource() -> BookSource {
        OfficialRankingPlatform.fanqie.virtualSource()
    }

    public func fetch(category: RecommendationCategory, page: Int = 1, now: Date = Date()) async -> [SearchBook] {
        guard Self.supports(category) else { return [] }
        let targetPage = max(page, 1)
        let currentYear = Calendar(identifier: .gregorian).component(.year, from: now)
        let minCreateYear = max(currentYear - 1, 2025)
        let specs = Self.endpointSpecs(for: category, page: targetPage)
        guard !specs.isEmpty else { return [] }

        var recentBatches: [(Int, [SearchBook])] = []
        var fallbackBatches: [(Int, [SearchBook])] = []
        await withTaskGroup(of: (Int, PartitionedFanqie).self) { group in
            for (index, spec) in specs.enumerated() {
                group.addTask {
                    (index, await fetchSpec(spec, minCreateYear: minCreateYear))
                }
            }
            for await (index, part) in group {
                recentBatches.append((index, part.recent))
                fallbackBatches.append((index, part.fallbackRecent))
            }
        }
        let recent = OfficialRankingHelpers.mergeOrderedBatches(recentBatches)
        if recent.count >= 15 {
            return recent
        }
        // Gentle fallback to 2-year window only when a niche category has fewer than 15 1-year hits.
        let combined = recentBatches + fallbackBatches.map { ($0.0 + specs.count, $0.1) }
        return OfficialRankingHelpers.mergeOrderedBatches(combined)
    }

    private struct PartitionedFanqie: Sendable {
        let recent: [SearchBook]
        let fallbackRecent: [SearchBook]
    }

    private struct EndpointSpec: Sendable {
        let urlString: String
        let kindTitle: String
        let onlyCompleted: Bool
    }

    private static func apiURL(categoryID: Int, gender: Int, creationStatus: Int, offset: Int, limit: Int = 50) -> String {
        "https://novel.snssdk.com/api/novel/channel/homepage/new_category/book_list/v1/?aid=1967&category_id=\(categoryID)&gender=\(gender)&creation_status=\(creationStatus)&limit=\(limit)&offset=\(max(offset, 0))"
    }

    private static func multiPageSpecs(
        categoryID: Int,
        gender: Int,
        creationStatus: Int,
        title: String,
        page: Int,
        batchesPerPage: Int = 2,
        onlyCompleted: Bool = false
    ) -> [EndpointSpec] {
        let base = (max(page, 1) - 1) * batchesPerPage
        return (0..<batchesPerPage).map { step in
            EndpointSpec(
                urlString: apiURL(categoryID: categoryID, gender: gender, creationStatus: creationStatus, offset: (base + step) * 50),
                kindTitle: title,
                onlyCompleted: onlyCompleted
            )
        }
    }

    private static func endpointSpecs(for category: RecommendationCategory, page: Int) -> [EndpointSpec] {
        // creation_status: 1=连载中, 0=已完结. Never includes 704 (双女主/百合).
        switch category.id {
        case RecommendationCategory.rankings.id:
            return multiPageSpecs(categoryID: 257, gender: 1, creationStatus: 1, title: "番茄玄幻热榜", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 261, gender: 1, creationStatus: 1, title: "番茄都市热榜", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 1140, gender: 1, creationStatus: 1, title: "番茄仙侠热榜", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 246, gender: 0, creationStatus: 1, title: "番茄古言热榜", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 748, gender: 0, creationStatus: 1, title: "番茄现言热榜", page: page, batchesPerPage: 1)
        case RecommendationCategory.completed.id:
            return multiPageSpecs(categoryID: 257, gender: 1, creationStatus: 0, title: "番茄近期完结玄幻", page: page, batchesPerPage: 1, onlyCompleted: true)
                + multiPageSpecs(categoryID: 261, gender: 1, creationStatus: 0, title: "番茄近期完结都市", page: page, batchesPerPage: 1, onlyCompleted: true)
                + multiPageSpecs(categoryID: 1140, gender: 1, creationStatus: 0, title: "番茄近期完结仙侠", page: page, batchesPerPage: 1, onlyCompleted: true)
                + multiPageSpecs(categoryID: 246, gender: 0, creationStatus: 0, title: "番茄近期完结古言", page: page, batchesPerPage: 1, onlyCompleted: true)
                + multiPageSpecs(categoryID: 748, gender: 0, creationStatus: 0, title: "番茄近期完结现言", page: page, batchesPerPage: 1, onlyCompleted: true)
        case RecommendationCategory.xuanhuan.id:
            return multiPageSpecs(categoryID: 257, gender: 1, creationStatus: 1, title: "番茄玄幻脑洞", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 258, gender: 1, creationStatus: 1, title: "番茄传统玄幻", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 1141, gender: 1, creationStatus: 1, title: "番茄西方奇幻", page: page, batchesPerPage: 1)
        case RecommendationCategory.xianxia.id:
            return multiPageSpecs(categoryID: 1140, gender: 1, creationStatus: 1, title: "番茄东方仙侠", page: page, batchesPerPage: 3)
        case RecommendationCategory.urban.id:
            return multiPageSpecs(categoryID: 261, gender: 1, creationStatus: 1, title: "番茄都市日常", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 262, gender: 1, creationStatus: 1, title: "番茄都市脑洞", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 1014, gender: 1, creationStatus: 1, title: "番茄都市高武", page: page, batchesPerPage: 1)
        case RecommendationCategory.history.id:
            return multiPageSpecs(categoryID: 273, gender: 1, creationStatus: 1, title: "番茄历史古代", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 272, gender: 1, creationStatus: 1, title: "番茄历史脑洞", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 504, gender: 1, creationStatus: 1, title: "番茄抗战谍战", page: page, batchesPerPage: 1)
        case RecommendationCategory.scifi.id:
            return multiPageSpecs(categoryID: 8, gender: 1, creationStatus: 1, title: "番茄科幻末世", page: page, batchesPerPage: 3)
        case RecommendationCategory.gaming.id:
            return multiPageSpecs(categoryID: 746, gender: 1, creationStatus: 1, title: "番茄游戏体育", page: page, batchesPerPage: 3)
        case RecommendationCategory.mystery.id:
            return multiPageSpecs(categoryID: 751, gender: 1, creationStatus: 1, title: "番茄悬疑灵异", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 539, gender: 1, creationStatus: 1, title: "番茄悬疑脑洞", page: page, batchesPerPage: 2)
        case RecommendationCategory.lightnovel.id:
            return multiPageSpecs(categoryID: 718, gender: 1, creationStatus: 1, title: "番茄动漫衍生", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 1016, gender: 1, creationStatus: 1, title: "番茄男频衍生", page: page, batchesPerPage: 1)
        case RecommendationCategory.ancientRomance.id:
            return multiPageSpecs(categoryID: 246, gender: 0, creationStatus: 1, title: "番茄宫斗宅斗", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 1139, gender: 0, creationStatus: 1, title: "番茄古风世情", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 253, gender: 0, creationStatus: 1, title: "番茄古言脑洞", page: page, batchesPerPage: 1)
        case RecommendationCategory.modernRomance.id:
            return multiPageSpecs(categoryID: 748, gender: 0, creationStatus: 1, title: "番茄豪门总裁", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 750, gender: 0, creationStatus: 1, title: "番茄职场婚恋", page: page, batchesPerPage: 1)
                + multiPageSpecs(categoryID: 267, gender: 0, creationStatus: 1, title: "番茄现言脑洞", page: page, batchesPerPage: 1)
        case RecommendationCategory.youthRomance.id:
            return multiPageSpecs(categoryID: 749, gender: 0, creationStatus: 1, title: "番茄青春甜宠", page: page, batchesPerPage: 2)
                + multiPageSpecs(categoryID: 248, gender: 0, creationStatus: 1, title: "番茄玄幻言情", page: page, batchesPerPage: 2)
        case RecommendationCategory.danmei.id:
            return multiPageSpecs(categoryID: 275, gender: 0, creationStatus: 1, title: "番茄双男主", page: page, batchesPerPage: 3)
        default:
            return []
        }
    }

    private func fetchSpec(_ spec: EndpointSpec, minCreateYear: Int) async -> PartitionedFanqie {
        guard let url = URL(string: spec.urlString) else {
            return PartitionedFanqie(recent: [], fallbackRecent: [])
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue(OfficialRankingHelpers.desktopUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json,text/plain,*/*", forHTTPHeaderField: "Accept")
        request.setValue("zh-CN,zh;q=0.9", forHTTPHeaderField: "Accept-Language")
        do {
            let response = try await transport.data(for: request)
            guard response.statusCode == 200, !response.data.isEmpty else {
                return PartitionedFanqie(recent: [], fallbackRecent: [])
            }
            return Self.parseCategoryJSONPartitioned(
                response.data,
                kindTitle: spec.kindTitle,
                minCreateYear: minCreateYear,
                onlyCompleted: spec.onlyCompleted
            )
        } catch {
            return PartitionedFanqie(recent: [], fallbackRecent: [])
        }
    }

    public static func parseCategoryJSON(
        _ data: Data,
        kindTitle: String,
        minCreateYear: Int = 2025,
        onlyCompleted: Bool = false
    ) -> [SearchBook] {
        parseCategoryJSONPartitioned(
            data,
            kindTitle: kindTitle,
            minCreateYear: minCreateYear,
            onlyCompleted: onlyCompleted
        ).recent
    }

    private static func parseCategoryJSONPartitioned(
        _ data: Data,
        kindTitle: String,
        minCreateYear: Int,
        onlyCompleted: Bool
    ) -> PartitionedFanqie {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let payload = root["data"] as? [String: Any],
              let items = payload["data"] as? [[String: Any]] else {
            return PartitionedFanqie(recent: [], fallbackRecent: [])
        }

        var recent: [SearchBook] = []
        var fallbackRecent: [SearchBook] = []
        var seenIDs = Set<String>()

        for item in items {
            let bookID = String(describing: item["book_id"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !bookID.isEmpty, bookID != "<null>", seenIDs.insert(bookID).inserted else { continue }

            let rawTitle = ((item["book_name"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanedTitle = OfficialRankingHelpers.cleanEditorialTitle(rawTitle)
            guard !cleanedTitle.isEmpty else { continue }

            let rawAuthor = ((item["author"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let author = OfficialRankingHelpers.cleanEditorialAuthor(rawAuthor)
            let rawCategory = ((item["category"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let intro = ((item["abstract"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !RecommendationContentGuard.containsBaihe(name: cleanedTitle, kind: rawCategory, intro: intro) else {
                continue
            }

            let statusRaw = String(describing: item["creation_status"] ?? "")
            let isCompleted = statusRaw == "0"
            if onlyCompleted && !isCompleted {
                continue
            }

            let createYear = OfficialRankingHelpers.extractYear(from: item["create_time"] as? String)
            let statusStr = isCompleted ? "完结" : (statusRaw == "1" ? "连载" : "")
            let wordNumber = (item["word_number"] as? String)
                ?? (item["word_number"] as? NSNumber)?.stringValue
            let cover = ((item["thumb_url"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let scoreStr = ((item["score"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

            var kindParts: [String] = []
            if !rawCategory.isEmpty { kindParts.append(rawCategory) }
            if !statusStr.isEmpty { kindParts.append(statusStr) }
            if !scoreStr.isEmpty, Double(scoreStr) ?? 0 >= 8.0 {
                kindParts.append("\(scoreStr)分")
            }

            var book = SearchBook(
                bookURL: "https://fanqienovel.com/page/\(bookID)",
                origin: virtualSourceURL,
                originName: virtualSourceName,
                type: 0,
                name: cleanedTitle,
                author: author
            )
            book.coverURL = cover.hasPrefix("http") ? cover : nil
            book.intro = intro.isEmpty ? nil : intro
            book.wordCount = wordNumber
            book.kind = kindParts.isEmpty ? kindTitle : kindParts.joined(separator: ",")
            book.originOrder = Int.max - 1

            if let createYear {
                if createYear >= minCreateYear {
                    recent.append(book)
                } else if !onlyCompleted && createYear >= minCreateYear - 1 {
                    fallbackRecent.append(book)
                }
            } else if !onlyCompleted {
                fallbackRecent.append(book)
            }
        }

        return PartitionedFanqie(recent: recent, fallbackRecent: fallbackRecent)
    }
}

public struct POGBRankingProvider: Sendable {
    private static let queries = ["GB", "女攻", "第四爱", "女A男O"]
    private static let preferredSourceTokens = [
        "新御书屋", "御书屋", "御宅屋", "桃色", "powen", "龙腾",
        "文学阅读", "旧钢笔", "玩文学", "爱因贝", "零点看书", "森林文学", "顶点小说17", "biquge365"
    ]

    private let searchService: BookSearchService

    public init(searchService: BookSearchService = .init()) {
        self.searchService = searchService
    }

    public static func selectSources(from sources: [BookSource], limit: Int = 14) -> [BookSource] {
        let searchable = sources.filter {
            $0.enabled
                && $0.bookSourceType == 0
                && $0.bookSourceUrl != LocalBookstoreCatalog.sourceURL
                && ($0.searchUrl?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
                && ($0.ruleToc?.chapterList?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
        }
        func priorityRank(_ source: BookSource) -> Int {
            let blob = "\(source.bookSourceName) \(source.bookSourceUrl)".lowercased()
            for (idx, token) in preferredSourceTokens.enumerated() {
                if blob.contains(token.lowercased()) {
                    return idx
                }
            }
            return preferredSourceTokens.count + 1
        }
        let sorted = searchable.sorted { lhs, rhs in
            let lr = priorityRank(lhs)
            let rr = priorityRank(rhs)
            if lr != rr { return lr < rr }
            if lhs.customOrder != rhs.customOrder { return lhs.customOrder < rhs.customOrder }
            return lhs.bookSourceName.localizedStandardCompare(rhs.bookSourceName) == .orderedAscending
        }
        return Array(sorted.prefix(max(limit, 1)))
    }

    public func fetch(
        sources: [BookSource],
        page: Int = 1,
        onProgress: (@Sendable (Int, Int, Int) -> Void)? = nil
    ) async -> [(entry: RecommendationSourceEntry, books: [SearchBook])] {
        let targetPage = max(page, 1)
        let selected = Self.selectSources(from: sources, limit: 14)
        guard !selected.isEmpty else { return [] }
        let activeQueries = targetPage == 1 ? Self.queries : ["GB", "女攻"]
        let totalTasks = selected.count * activeQueries.count

        var booksBySourceID: [String: [SearchBook]] = [:]
        var seenURLsBySource: [String: Set<String>] = [:]
        var completed = 0
        var succeeded = 0

        await withTaskGroup(of: [(String, [SearchBook])].self) { group in
            for query in activeQueries {
                let svc = searchService
                group.addTask {
                    var results: [(String, [SearchBook])] = []
                    for await outcome in svc.searchOutcomes(
                        keyword: query,
                        page: targetPage,
                        sources: selected,
                        maximumConcurrentSources: min(8, selected.count),
                        perSourceTimeout: 8.5
                    ) {
                        let gbOnly = outcome.books.filter {
                            RecommendationContentGuard.isStrictGBContent(
                                name: $0.name,
                                kind: $0.kind,
                                intro: $0.intro
                            )
                        }
                        results.append((outcome.sourceID, gbOnly))
                    }
                    return results
                }
            }
            for await queryBatch in group {
                for (sourceID, books) in queryBatch {
                    completed += 1
                    if !books.isEmpty {
                        succeeded += 1
                        var existing = booksBySourceID[sourceID] ?? []
                        var seen = seenURLsBySource[sourceID] ?? []
                        for book in books where seen.insert(book.bookURL).inserted {
                            existing.append(book)
                        }
                        booksBySourceID[sourceID] = existing
                        seenURLsBySource[sourceID] = seen
                    }
                    onProgress?(completed, totalTasks, succeeded)
                }
            }
        }

        var collected: [(entry: RecommendationSourceEntry, books: [SearchBook])] = []
        for source in selected {
            guard let books = booksBySourceID[source.id], !books.isEmpty else { continue }
            let entry = RecommendationSourceEntry(
                source: source,
                kind: ExploreKind(title: "PO·GB专榜", url: source.bookSourceUrl),
                specificity: 3
            )
            collected.append((entry, books))
        }
        return collected
    }
}

public struct OfficialRankingSuite: Sendable {
    public let qidian: QidianRankingProvider?
    public let qqReading: QQReadingRankingProvider?
    public let fanqie: FanqieRankingProvider?
    public let jinjiang: JinjiangRankingProvider?
    public let weRead: WeReadRankingProvider?
    public let poGB: POGBRankingProvider?

    public init(
        qidian: QidianRankingProvider? = nil,
        qqReading: QQReadingRankingProvider? = nil,
        fanqie: FanqieRankingProvider? = nil,
        jinjiang: JinjiangRankingProvider? = nil,
        weRead: WeReadRankingProvider? = nil,
        poGB: POGBRankingProvider? = nil
    ) {
        self.qidian = qidian
        self.qqReading = qqReading
        self.fanqie = fanqie
        self.jinjiang = jinjiang
        self.weRead = weRead
        self.poGB = poGB
    }

    public static func live(
        transport: any HTTPTransport = URLSessionHTTPTransport.shared,
        timeout: TimeInterval = 8.0
    ) -> OfficialRankingSuite {
        OfficialRankingSuite(
            qidian: QidianRankingProvider(transport: transport, timeout: timeout),
            qqReading: QQReadingRankingProvider(transport: transport, timeout: timeout),
            fanqie: FanqieRankingProvider(transport: transport, timeout: timeout),
            jinjiang: JinjiangRankingProvider(transport: transport, timeout: timeout),
            weRead: WeReadRankingProvider(transport: transport, timeout: timeout),
            poGB: POGBRankingProvider(searchService: BookSearchService(transport: transport))
        )
    }

    public func activePlatforms(for category: RecommendationCategory) -> [OfficialRankingPlatform] {
        var list: [OfficialRankingPlatform] = []
        if qidian != nil, QidianRankingProvider.supports(category) { list.append(.qidian) }
        if qqReading != nil, QQReadingRankingProvider.supports(category) { list.append(.qqReading) }
        if fanqie != nil, FanqieRankingProvider.supports(category) { list.append(.fanqie) }
        if jinjiang != nil, JinjiangRankingProvider.supports(category) { list.append(.jinjiang) }
        if weRead != nil, WeReadRankingProvider.supports(category) { list.append(.weRead) }
        return list
    }

    public func fetch(platform: OfficialRankingPlatform, category: RecommendationCategory, page: Int) async -> [SearchBook] {
        switch platform {
        case .qidian:
            return await qidian?.fetch(category: category, page: page) ?? []
        case .qqReading:
            return await qqReading?.fetch(category: category, page: page) ?? []
        case .fanqie:
            return await fanqie?.fetch(category: category, page: page) ?? []
        case .jinjiang:
            return await jinjiang?.fetch(category: category, page: page) ?? []
        case .weRead:
            return await weRead?.fetch(category: category, page: page) ?? []
        }
    }
}

public struct RecommendationAggregator: Sendable {
    private let exploreService: BookExploreService
    private let officialRankings: OfficialRankingSuite?
    private let maxConcurrent: Int
    private let perSourceTimeout: TimeInterval
    private let hardDeadline: TimeInterval

    public init(
        exploreService: BookExploreService = .init(),
        jinjiangProvider: JinjiangRankingProvider? = nil,
        officialRankings: OfficialRankingSuite? = nil,
        maxConcurrent: Int = 48,
        perSourceTimeout: TimeInterval = 5.0,
        hardDeadline: TimeInterval = 7.0
    ) {
        self.exploreService = exploreService
        if let suite = officialRankings {
            if let jj = jinjiangProvider, suite.jinjiang == nil {
                self.officialRankings = OfficialRankingSuite(
                    qidian: suite.qidian,
                    qqReading: suite.qqReading,
                    fanqie: suite.fanqie,
                    jinjiang: jj,
                    weRead: suite.weRead,
                    poGB: suite.poGB
                )
            } else {
                self.officialRankings = suite
            }
        } else if let jj = jinjiangProvider {
            self.officialRankings = OfficialRankingSuite(jinjiang: jj)
        } else {
            self.officialRankings = nil
        }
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

        // Dedicated PO·GB category: search curated PO/yushuwu/high-hit sources strictly for GB-only titles.
        if category.id == RecommendationCategory.poGB.id, let poGBProvider = officialRankings?.poGB {
            let collected = await poGBProvider.fetch(sources: sources, page: targetPage) { done, total, ok in
                onProgress?(RecommendationProgress(
                    categoryID: category.id,
                    completedSources: done,
                    totalSources: max(total, 1),
                    succeededSources: ok
                ))
            }
            let merged = Self.aggregate(
                collected: collected,
                officialRankOffset: (targetPage - 1) * 120,
                categoryID: category.id
            )
            return RecommendationCategorySnapshot(
                categoryID: category.id,
                updatedAt: Date(),
                books: merged,
                attemptedSourceCount: max(collected.count, 1),
                succeededSourceCount: collected.count,
                currentPage: targetPage
            )
        }

        let activePlatforms = officialRankings?.activePlatforms(for: category) ?? []
        let entries: [RecommendationSourceEntry]
        if officialRankings != nil {
            // Official-first architecture:
            // - Standard categories rely 100% on mainstream official rankings (起点/QQ阅读/番茄/晋江 + 微信读书补充)
            //   to eliminate genre pollution (e.g. female romance in male urban) and dead pirate explore links.
            // - Danmei (纯爱耽美) additionally includes up to 18 healthy BL book-source explore lists as a curated supplement.
            if category.id == RecommendationCategory.danmei.id {
                let allBL = RecommendationTaxonomy.matchedEntries(for: category, from: sources)
                    .filter { !RecommendationContentGuard.isAdultSpam(name: $0.kind.title, kind: $0.source.bookSourceGroup, intro: nil, sourceName: $0.source.bookSourceName) }
                let pageFiltered = targetPage > 1 ? allBL.filter(\.supportsPagination) : allBL
                entries = Array((pageFiltered.isEmpty ? allBL : pageFiltered).prefix(18))
            } else {
                entries = []
            }
        } else {
            // Isolated test/legacy mode without official ranking suite: use matched explore entries directly.
            let allEntries = RecommendationTaxonomy.matchedEntries(for: category, from: sources)
            if targetPage > 1 {
                let paginated = allEntries.filter(\.supportsPagination)
                entries = paginated.isEmpty ? allEntries : paginated
            } else {
                entries = allEntries
            }
        }

        let total = entries.count + activePlatforms.count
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

            if let suite = officialRankings {
                for platform in activePlatforms {
                    let virtualEntry = RecommendationSourceEntry(
                        source: platform.virtualSource(),
                        kind: ExploreKind(title: "\(platform.shortName)\(category.title)", url: platform.virtualSourceURL),
                        specificity: 3
                    )
                    group.addTask {
                        let books = await fetchOfficialPlatformWithDeadline(
                            suite: suite,
                            platform: platform,
                            category: category,
                            page: targetPage
                        )
                        return (virtualEntry, books)
                    }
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

        let merged = Self.aggregate(
            collected: collected,
            officialRankOffset: (targetPage - 1) * 120,
            categoryID: category.id
        )
        return RecommendationCategorySnapshot(
            categoryID: category.id,
            updatedAt: Date(),
            books: merged,
            attemptedSourceCount: completed,
            succeededSourceCount: succeeded,
            currentPage: targetPage
        )
    }

    private func fetchOfficialPlatformWithDeadline(
        suite: OfficialRankingSuite,
        platform: OfficialRankingPlatform,
        category: RecommendationCategory,
        page: Int
    ) async -> [SearchBook] {
        let deadline = max(hardDeadline, 22.0)
        return await withTaskGroup(of: [SearchBook]?.self) { group in
            group.addTask {
                await suite.fetch(platform: platform, category: category, page: page)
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
        collected: [(entry: RecommendationSourceEntry, books: [SearchBook])],
        officialRankOffset: Int = 0,
        categoryID: String? = nil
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
            var rankedPlatforms: Set<OfficialRankingPlatform>
            var officialRanks: [OfficialRankingPlatform: Int]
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
            let officialPlatform = OfficialRankingPlatform.from(virtualSourceURL: sourceURL)
            let isVirtualOfficial = officialPlatform != nil
            let order = isVirtualOfficial ? (Int.max - 1) : entry.source.customOrder
            var officialRankCounter = max(officialRankOffset, 0)

            for book in rawBooks {
                let cleanName = cleanDisplayTitle(book.name)
                let rawAuthor = book.author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? (BookSourceSwitchService.extractTrailingAuthor(from: book.name) ?? "")
                    : book.author
                let cleanAuthor = cleanDisplayAuthor(rawAuthor)
                guard !isInvalidRecommendationTitle(cleanName, author: cleanAuthor) else { continue }
                guard !RecommendationContentGuard.containsBaihe(name: cleanName, kind: book.kind, intro: book.intro) else {
                    continue
                }
                if categoryID == RecommendationCategory.poGB.id {
                    guard RecommendationContentGuard.isStrictGBContent(name: book.name, kind: book.kind, intro: book.intro) else {
                        continue
                    }
                } else if !isVirtualOfficial {
                    guard !RecommendationContentGuard.isAdultSpam(
                        name: book.name,
                        kind: book.kind,
                        intro: book.intro,
                        sourceName: sourceName
                    ) else {
                        continue
                    }
                }

                let normName = normalizedToken(cleanName)
                guard !normName.isEmpty else { continue }
                let normAuthor = normalizedToken(cleanAuthor)
                let key = "\(normName)\u{0}\(normAuthor)"
                if isVirtualOfficial {
                    officialRankCounter += 1
                }
                let incomingRank: Int? = isVirtualOfficial ? officialRankCounter : nil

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
                    if let officialPlatform {
                        existing.rankedPlatforms.insert(officialPlatform)
                        if let incomingRank {
                            if let prevRank = existing.officialRanks[officialPlatform] {
                                existing.officialRanks[officialPlatform] = min(prevRank, incomingRank)
                            } else {
                                existing.officialRanks[officialPlatform] = incomingRank
                            }
                        }
                    }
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
                    let existingIsVirtual = OfficialRankingPlatform.isVirtualSourceURL(existing.primaryOrigin.sourceURL)
                    if !isVirtualOfficial && (existingIsVirtual || order < existing.bestOrder) {
                        existing.bestOrder = order
                        existing.primaryOrigin = origin
                    }
                    buckets[key] = existing
                } else {
                    let initialPlatforms: Set<OfficialRankingPlatform> = officialPlatform.map { [$0] } ?? []
                    var initialRanks: [OfficialRankingPlatform: Int] = [:]
                    if let officialPlatform, let incomingRank {
                        initialRanks[officialPlatform] = incomingRank
                    }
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
                        rankedPlatforms: initialPlatforms,
                        officialRanks: initialRanks,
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
            target.rankedPlatforms.formUnion(orphan.rankedPlatforms)
            for (platform, rank) in orphan.officialRanks {
                if let existingRank = target.officialRanks[platform] {
                    target.officialRanks[platform] = min(existingRank, rank)
                } else {
                    target.officialRanks[platform] = rank
                }
            }
            for (srcURL, origin) in orphan.originsBySource where target.originsBySource[srcURL] == nil {
                target.originsBySource[srcURL] = origin
            }
            if OfficialRankingPlatform.isVirtualSourceURL(target.primaryOrigin.sourceURL),
               !OfficialRankingPlatform.isVirtualSourceURL(orphan.primaryOrigin.sourceURL) {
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
                let lVirt = OfficialRankingPlatform.isVirtualSourceURL(lhs.sourceURL)
                let rVirt = OfficialRankingPlatform.isVirtualSourceURL(rhs.sourceURL)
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
                rankedPlatforms: bucket.rankedPlatforms,
                officialRanks: bucket.officialRanks,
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
        incoming: RecommendationCategorySnapshot,
        preferIncomingPrimary: Bool = false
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
                current.rankedPlatforms.formUnion(item.rankedPlatforms)
                for (platform, rank) in item.officialRanks {
                    if let existingRank = current.officialRanks[platform] {
                        current.officialRanks[platform] = min(existingRank, rank)
                    } else {
                        current.officialRanks[platform] = rank
                    }
                }
                var originsByURL = Dictionary(
                    current.candidateOrigins.map { ($0.sourceURL, $0) },
                    uniquingKeysWith: { first, _ in first }
                )
                for origin in item.candidateOrigins where originsByURL[origin.sourceURL] == nil {
                    originsByURL[origin.sourceURL] = origin
                }
                let currentIsVirtual = OfficialRankingPlatform.isVirtualSourceURL(current.primaryOrigin.sourceURL)
                let incomingIsVirtual = OfficialRankingPlatform.isVirtualSourceURL(item.primaryOrigin.sourceURL)
                if !incomingIsVirtual && (currentIsVirtual || preferIncomingPrimary) {
                    current.sourceOrder = item.sourceOrder
                    current.primaryOrigin = item.primaryOrigin
                }
                var mergedOrigins = Array(originsByURL.values)
                mergedOrigins.sort { lhs, rhs in
                    if lhs.sourceURL == current.primaryOrigin.sourceURL { return true }
                    if rhs.sourceURL == current.primaryOrigin.sourceURL { return false }
                    let lVirt = OfficialRankingPlatform.isVirtualSourceURL(lhs.sourceURL)
                    let rVirt = OfficialRankingPlatform.isVirtualSourceURL(rhs.sourceURL)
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

    private static let trailingParentheticalRegex = try! NSRegularExpression(
        pattern: #"\s*[（(\[【][^）)\]】]{1,40}[）)\]】]\s*$"#
    )
    private static let subtitleSplitChars = CharacterSet(charactersIn: "：:，,、！？!?—–-")

    public init(
        bookService: NetworkBookService = .init(timeoutCap: 6.0),
        searchService: BookSearchService = .init(),
        maxConcurrent: Int = 36,
        maxPerHost: Int = 2,
        maxConcurrentFallbackSearches: Int = 14,
        maxKnownOriginsPerBook: Int = 5,
        maxFallbackSearchSources: Int = 36,
        probeHardDeadline: TimeInterval = 6.0,
        fallbackHardDeadline: TimeInterval = 24.0,
        cacheTTL: TimeInterval = 72 * 3600,
        fullTOCPreloadCount: Int = 120,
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
        let searchablePool = Self.buildSearchCandidatePool(
            sources: Array(enabledByURL.values),
            sourceHealth: sourceHealth,
            limit: nil,
            now: now
        )
        let preloadCandidates = candidates.sorted { lhs, rhs in
            let lTopOfficial = (lhs.bestOfficialRank ?? Int.max) <= 30
            let rTopOfficial = (rhs.bestOfficialRank ?? Int.max) <= 30
            if lTopOfficial != rTopOfficial {
                return lTopOfficial
            }
            if lhs.recommendCount != rhs.recommendCount {
                return lhs.recommendCount > rhs.recommendCount
            }
            if lhs.isOfficialRanked != rhs.isOfficialRanked {
                return lhs.isOfficialRanked
            }
            return lhs.sourceOrder < rhs.sourceOrder
        }
        let topPreloadIDs = Set(preloadCandidates.prefix(fullTOCPreloadCount).map(\.id))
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
                let fastSearchHostLimiter = HostConcurrencyLimiter(maxPerHost: 3)
                let slowSearchHostLimiter = HostConcurrencyLimiter(maxPerHost: 1)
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
                                categoryID: categoryID,
                                preloadFullTOC: preloadFullTOC,
                                enabledByURL: enabledByURL,
                                resolvedOrigins: resolvedOrigins,
                                sourceHealth: sourceHealth,
                                searchablePool: searchablePool,
                                hostLimiter: hostLimiter,
                                fastSearchHostLimiter: fastSearchHostLimiter,
                                slowSearchHostLimiter: slowSearchHostLimiter,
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
        categoryID: String,
        preloadFullTOC: Bool,
        enabledByURL: [String: BookSource],
        resolvedOrigins: [String: ResolvedBookOrigin],
        sourceHealth: [String: SourceHealthRecord],
        searchablePool: [BookSource],
        hostLimiter: HostConcurrencyLimiter,
        fastSearchHostLimiter: HostConcurrencyLimiter,
        slowSearchHostLimiter: HostConcurrencyLimiter,
        fallbackLimiter: AsyncSlotLimiter,
        circuitBreaker: VerificationCircuitBreaker,
        now: Date
    ) async -> SingleBookResult {
        if Task.isCancelled { return .cancelled }

        // 1. 72h positive cache fast path (0 network requests).
        // If the cached source has a slow paginated TOC and the book now has an enabled single-page TOC source,
        // skip the stale paginated cache so verification upgrades it to a fast single-page source (and enables instant open).
        if cacheTTL > 0,
           let saved = resolvedOrigins[book.id],
           now.timeIntervalSince(saved.updatedAt) < cacheTTL,
           let liveSource = enabledByURL[saved.sourceURL],
           !circuitBreaker.isTripped(saved.sourceURL) {
            let cachedIsPaginated = Self.hasPaginatedTOC(liveSource)
            let hasHealthySinglePageAlternative = cachedIsPaginated && ([book.primaryOrigin] + book.candidateOrigins).contains { origin in
                guard !OfficialRankingPlatform.isVirtualSourceURL(origin.sourceURL),
                      origin.sourceURL != saved.sourceURL,
                      let alt = enabledByURL[origin.sourceURL],
                      !Self.hasPaginatedTOC(alt),
                      !circuitBreaker.isTripped(origin.sourceURL) else { return false }
                return (sourceHealth[origin.sourceURL]?.priorityScore(now: now) ?? 0) >= 0
            }
            if !hasHealthySinglePageAlternative {
                let promotedOrigin = RecommendationOrigin(
                    sourceURL: saved.sourceURL,
                    sourceName: liveSource.bookSourceName,
                    bookURL: saved.bookURL,
                    kindTitle: book.primaryOrigin.kindTitle
                )
                let updatedBook = Self.promotingOrigin(promotedOrigin, sourceOrder: liveSource.customOrder, on: book)
                return .verified(VerifiedRecommendationBook(
                    recommendedBook: updatedBook,
                    resolvedBook: nil,
                    source: liveSource,
                    chapters: [],
                    isCompleteTOC: false,
                    usedCache: true
                ))
            }
        }

        // 2. Try known real candidate origins ordered by live health -> single-page TOC -> historical health -> source order
        var seenOriginURLs = Set<String>()
        let realOrigins = ([book.primaryOrigin] + book.candidateOrigins)
            .filter {
                !OfficialRankingPlatform.isVirtualSourceURL($0.sourceURL)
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
                    sourceOrder: source.customOrder,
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

        // 3. Three-wave per-host paced golden search fallback for official-ranked / multi-source titles:
        // - Wave 1: Ultra-fast 0.8s-1.8s free sources (resolves ~75%-95% of books in ~1.5s without touching slow Jieqi sites).
        // - Wave 2: Next 14 high-coverage all-platform/specialist sources paced at 1 search/host (zero Jieqi rate-limit drops).
        // - Wave 3: Subtitle-trimmed short query (e.g. stripping trailing parentheses/colon subtitles) + backup Tier-3 sources.
        let allowFallbackSearch = book.isOfficialRanked || book.recommendCount >= 2
        guard allowFallbackSearch else {
            return Task.isCancelled ? .cancelled : .discarded(book.id, failedURLs, hadTimeout)
        }

        let directedSources = Self.orderSearchSources(
            for: book,
            categoryID: categoryID,
            from: searchablePool,
            sourceHealth: sourceHealth,
            now: now
        ).filter {
            !triedSources.contains($0.bookSourceUrl) && !circuitBreaker.isTripped($0.bookSourceUrl)
        }
        let cappedSources = Array(directedSources.prefix(maxFallbackSearchSources))
        guard !Task.isCancelled, !cappedSources.isEmpty else {
            return Task.isCancelled ? .cancelled : .discarded(book.id, failedURLs, hadTimeout)
        }

        let fastTier = cappedSources.filter(Self.isUltraFastFreeSource)
        let standardTier = cappedSources.filter { !Self.isUltraFastFreeSource($0) }
        let wave1Sources: [BookSource]
        let wave2Sources: [BookSource]
        let wave3BackupSources: [BookSource]
        if !fastTier.isEmpty {
            wave1Sources = Array(fastTier.prefix(5))
            wave2Sources = Array(standardTier.prefix(14))
            wave3BackupSources = Array(standardTier.dropFirst(14))
        } else {
            let split = min(12, cappedSources.count)
            wave1Sources = Array(cappedSources.prefix(split))
            wave2Sources = Array(cappedSources.dropFirst(split))
            wave3BackupSources = []
        }

        let cleanTitle = BookSourceSwitchService.cleanBookTitle(book.name)
        let primaryQuery = cleanTitle.isEmpty ? book.name : cleanTitle
        let shortQuery = Self.fallbackShortQuery(for: primaryQuery)

        func runWave(_ waveSources: [BookSource], query: String) async -> VerifiedRecommendationBook? {
            guard !waveSources.isEmpty, !Task.isCancelled else { return nil }
            do {
                return try await fallbackLimiter.withPermit {
                    await searchFallbackWithDeadline(
                        book: book,
                        queryOverride: query,
                        preloadFullTOC: preloadFullTOC,
                        sources: waveSources,
                        enabledByURL: enabledByURL,
                        hostLimiter: hostLimiter,
                        fastSearchHostLimiter: fastSearchHostLimiter,
                        slowSearchHostLimiter: slowSearchHostLimiter,
                        circuitBreaker: circuitBreaker
                    )
                }
            } catch {
                return nil
            }
        }

        if let verified = await runWave(wave1Sources, query: primaryQuery) {
            return .verified(verified)
        }
        if Task.isCancelled { return .cancelled }

        if let verified = await runWave(wave2Sources, query: primaryQuery) {
            return .verified(verified)
        }
        if Task.isCancelled { return .cancelled }

        // Wave 3a: Retry top fast + golden sources with subtitle-trimmed short query (rescues "书名（副标题）" & "前缀：副标题").
        if let shortQuery {
            let retrySources = Array((wave1Sources + wave2Sources.prefix(8)).prefix(12))
            if let verified = await runWave(retrySources, query: shortQuery) {
                return .verified(verified)
            }
            if Task.isCancelled { return .cancelled }
        }

        // Wave 3b: Expand into remaining verified backup sources only for the small tail of misses.
        if !wave3BackupSources.isEmpty {
            if let verified = await runWave(wave3BackupSources, query: primaryQuery) {
                return .verified(verified)
            }
            if Task.isCancelled { return .cancelled }
            if let shortQuery, let verified = await runWave(Array(wave3BackupSources.prefix(10)), query: shortQuery) {
                return .verified(verified)
            }
            if Task.isCancelled { return .cancelled }
        }

        return .discarded(book.id, failedURLs, hadTimeout)
    }

    public static func stripTrailingParenthetical(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        let range = NSRange(trimmed.startIndex..., in: trimmed)
        let stripped = trailingParentheticalRegex.stringByReplacingMatches(
            in: trimmed,
            range: range,
            withTemplate: ""
        ).trimmingCharacters(in: .whitespacesAndNewlines)
        return stripped.count >= 2 ? stripped : trimmed
    }

    public static func fallbackShortQuery(for rawTitle: String) -> String? {
        let cleaned = BookSourceSwitchService.cleanBookTitle(rawTitle).trimmingCharacters(in: .whitespacesAndNewlines)
        let base = cleaned.isEmpty ? rawTitle.trimmingCharacters(in: .whitespacesAndNewlines) : cleaned
        guard !base.isEmpty else { return nil }

        let withoutParen = stripTrailingParenthetical(base)
        if withoutParen != base, withoutParen.count >= 2 {
            return withoutParen
        }

        let parts = withoutParen
            .components(separatedBy: subtitleSplitChars)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count >= 3 }
        if let longest = parts.max(by: { $0.count < $1.count }), longest != withoutParen {
            return longest
        }
        return nil
    }

    private static func isUltraFastFreeSource(_ source: BookSource) -> Bool {
        let blob = "\(source.bookSourceName) \(source.bookSourceUrl)".lowercased()
        return blob.contains("23.225.143.232")
            || blob.contains("23.224.242.55")
            || blob.contains("ingml.cc")
            || blob.contains("u9mm.com")
            || blob.contains("yy228.com")
    }

    private static func isLoginGatedSource(_ source: BookSource) -> Bool {
        let url = source.bookSourceUrl.lowercased()
        if url.contains("mulides-pyfq.ms.show") || source.bookSourceName.contains("木里书屋") {
            return true
        }
        return false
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
        queryOverride: String,
        preloadFullTOC: Bool,
        sources: [BookSource],
        enabledByURL: [String: BookSource],
        hostLimiter: HostConcurrencyLimiter,
        fastSearchHostLimiter: HostConcurrencyLimiter,
        slowSearchHostLimiter: HostConcurrencyLimiter,
        circuitBreaker: VerificationCircuitBreaker
    ) async -> VerifiedRecommendationBook? {
        let deadline = fallbackHardDeadline
        return await withTaskGroup(of: VerifiedRecommendationBook?.self) { group in
            group.addTask {
                await searchFallbackFirstValid(
                    book: book,
                    queryOverride: queryOverride,
                    preloadFullTOC: preloadFullTOC,
                    sources: sources,
                    enabledByURL: enabledByURL,
                    hostLimiter: hostLimiter,
                    fastSearchHostLimiter: fastSearchHostLimiter,
                    slowSearchHostLimiter: slowSearchHostLimiter,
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

    private enum CandidateMatchTier: Sendable {
        case strict
        case exactLongTitleAuthorVariant
    }

    private static func matchTier(
        candidate: SearchBook,
        targetName: String,
        baseTargetName: String,
        targetAuthor: String
    ) -> CandidateMatchTier? {
        let candClean = BookSourceSwitchService.cleanBookTitle(candidate.name)
        let candName = RecommendationAggregator.normalizedBookToken(candClean)
        let candBaseName = RecommendationAggregator.normalizedBookToken(stripTrailingParenthetical(candClean))
        guard !candName.isEmpty else { return nil }

        let candAuthor = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedAuthor(candidate.author)
        )
        let exactTitleMatch = candName == targetName
            || (!baseTargetName.isEmpty && (candName == baseTargetName || candBaseName == baseTargetName))

        let authorMatches: Bool
        if !targetAuthor.isEmpty && !candAuthor.isEmpty {
            authorMatches = candAuthor == targetAuthor
                || candAuthor.contains(targetAuthor)
                || targetAuthor.contains(candAuthor)
        } else {
            authorMatches = false
        }

        if exactTitleMatch {
            if targetAuthor.isEmpty || candAuthor.isEmpty || authorMatches {
                return .strict
            }
            // Rescue rare pirate-site 1-char author typos (e.g. "眀智" vs "明智") on unambiguous 6+ char exact titles.
            if max(candName.count, targetName.count) >= 6 {
                return .exactLongTitleAuthorVariant
            }
            return nil
        }

        let effectiveTarget = baseTargetName.isEmpty ? targetName : baseTargetName
        let prefixTitleMatch = authorMatches
            && min(candName.count, effectiveTarget.count) >= 4
            && (candName.hasPrefix(effectiveTarget) || effectiveTarget.hasPrefix(candName))
        return prefixTitleMatch ? .strict : nil
    }

    private func searchFallbackFirstValid(
        book: RecommendedBook,
        queryOverride: String,
        preloadFullTOC: Bool,
        sources: [BookSource],
        enabledByURL: [String: BookSource],
        hostLimiter: HostConcurrencyLimiter,
        fastSearchHostLimiter: HostConcurrencyLimiter,
        slowSearchHostLimiter: HostConcurrencyLimiter,
        circuitBreaker: VerificationCircuitBreaker
    ) async -> VerifiedRecommendationBook? {
        let cleanTitle = BookSourceSwitchService.cleanBookTitle(book.name)
        let baseTitle = cleanTitle.isEmpty ? book.name : cleanTitle
        let activeQuery = queryOverride.trimmingCharacters(in: .whitespacesAndNewlines)
        let targetName = RecommendationAggregator.normalizedBookToken(baseTitle)
        let baseTargetName = RecommendationAggregator.normalizedBookToken(Self.stripTrailingParenthetical(baseTitle))
        let targetAuthor = RecommendationAggregator.normalizedBookToken(
            RecommendationAggregator.cleanedAuthor(book.author)
        )
        guard !activeQuery.isEmpty, !targetName.isEmpty else { return nil }

        let perSourceTimeout = min(max(fallbackHardDeadline - 4.0, 4.0), 8.5)
        let verifier = self

        enum SourceWaveResult: Sendable {
            case verified(VerifiedRecommendationBook)
            case deferredVariant([SearchBook])
            case none
        }

        var deferredVariantCandidates: [SearchBook] = []

        // Search sources concurrently while pacing each host strictly (1/host for Jieqi, 3/host for ultra-fast).
        // Per-source timeout begins ONLY after the host permit is granted, avoiding queue-induced timeouts.
        let directHit: VerifiedRecommendationBook? = await withTaskGroup(of: SourceWaveResult.self) { group in
            for source in sources {
                group.addTask {
                    if Task.isCancelled || circuitBreaker.isTripped(source.bookSourceUrl) {
                        return .none
                    }
                    let limiter = Self.isUltraFastFreeSource(source) ? fastSearchHostLimiter : slowSearchHostLimiter
                    let outcomes: [SourceSearchOutcome]
                    do {
                        outcomes = try await limiter.withPermit(for: source.bookSourceUrl) {
                            var collected: [SourceSearchOutcome] = []
                            let stream = verifier.searchService.searchOutcomes(
                                keyword: activeQuery,
                                page: 1,
                                sources: [source],
                                maximumConcurrentSources: 1,
                                perSourceTimeout: perSourceTimeout,
                                respectInputOrder: true
                            )
                            for await outcome in stream {
                                collected.append(outcome)
                            }
                            return collected
                        }
                    } catch {
                        return .none
                    }
                    if Task.isCancelled { return .none }

                    var variants: [SearchBook] = []
                    for outcome in outcomes {
                        for candidate in outcome.books {
                            if Task.isCancelled { return .none }
                            guard let tier = Self.matchTier(
                                candidate: candidate,
                                targetName: targetName,
                                baseTargetName: baseTargetName,
                                targetAuthor: targetAuthor
                            ) else { continue }
                            if tier == .exactLongTitleAuthorVariant {
                                variants.append(candidate)
                                continue
                            }
                            guard let candSource = enabledByURL[candidate.origin],
                                  !circuitBreaker.isTripped(candSource.bookSourceUrl) else { continue }
                            if let verified = await verifier.probeMatchedCandidate(
                                candidate,
                                book: book,
                                source: candSource,
                                preloadFullTOC: preloadFullTOC,
                                hostLimiter: hostLimiter,
                                circuitBreaker: circuitBreaker
                            ) {
                                return .verified(verified)
                            }
                        }
                    }
                    return variants.isEmpty ? .none : .deferredVariant(variants)
                }
            }

            while let result = await group.next() {
                switch result {
                case .verified(let verified):
                    group.cancelAll()
                    return verified
                case .deferredVariant(let variants):
                    deferredVariantCandidates.append(contentsOf: variants)
                case .none:
                    break
                }
            }
            return nil
        }

        if let directHit {
            return directHit
        }
        guard !Task.isCancelled, !deferredVariantCandidates.isEmpty else { return nil }

        // Probe exact 6+ char title matches with minor author typos only if no strict author match succeeded.
        var seenKeys = Set<String>()
        for candidate in deferredVariantCandidates {
            if Task.isCancelled { return nil }
            let key = candidate.origin + "|" + candidate.bookURL
            guard seenKeys.insert(key).inserted,
                  let candSource = enabledByURL[candidate.origin],
                  !circuitBreaker.isTripped(candSource.bookSourceUrl) else { continue }
            if let verified = await probeMatchedCandidate(
                candidate,
                book: book,
                source: candSource,
                preloadFullTOC: preloadFullTOC,
                hostLimiter: hostLimiter,
                circuitBreaker: circuitBreaker
            ) {
                return verified
            }
        }
        return nil
    }

    private func probeMatchedCandidate(
        _ candidate: SearchBook,
        book: RecommendedBook,
        source: BookSource,
        preloadFullTOC: Bool,
        hostLimiter: HostConcurrencyLimiter,
        circuitBreaker: VerificationCircuitBreaker
    ) async -> VerifiedRecommendationBook? {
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
                sourceOrder: source.customOrder,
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
            // Soften circuit-breaker penalty during fallback search probes (+1 weight = 4 consecutive 0-success failures)
            // so a healthy golden search source is not permanently tripped by two isolated missing/empty books.
            circuitBreaker.recordFailure(source.bookSourceUrl, kind: .timeout)
            return nil
        }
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
                .first { !OfficialRankingPlatform.isVirtualSourceURL($0.sourceURL) && enabledByURL[$0.sourceURL] != nil }?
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

        // Prioritize top official ranks (#1, #2, #3...) and cross-platform hits within search-only candidates.
        if searchOnly.count > 1 {
            searchOnly = searchOnly.enumerated()
                .sorted { lhs, rhs in
                    let lRank = lhs.element.bestOfficialRank ?? Int.max
                    let rRank = rhs.element.bestOfficialRank ?? Int.max
                    if lRank != rRank {
                        return lRank < rRank
                    }
                    if lhs.element.rankedPlatforms.count != rhs.element.rankedPlatforms.count {
                        return lhs.element.rankedPlatforms.count > rhs.element.rankedPlatforms.count
                    }
                    return lhs.offset < rhs.offset
                }
                .map(\.element)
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

    private static func buildSearchCandidatePool(
        sources: [BookSource],
        sourceHealth: [String: SourceHealthRecord],
        limit: Int?,
        now: Date
    ) -> [BookSource] {
        if let limit, limit <= 0 { return [] }
        func isComplex(_ source: BookSource) -> Bool {
            let template = (source.searchUrl ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return template.hasPrefix("@js:") || template.hasPrefix("<js>") || template.contains("webview") || template.contains("webjs")
        }
        let searchable = sources.filter {
            $0.searchUrl?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                && $0.ruleToc?.chapterList?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
                && !isLoginGatedSource($0)
        }
        let sorted = searchable.sorted { lhs, rhs in
            let lc = isComplex(lhs)
            let rc = isComplex(rhs)
            if lc != rc { return !lc }
            let lh = sourceHealth[lhs.bookSourceUrl]?.priorityScore(now: now) ?? 0
            let rh = sourceHealth[rhs.bookSourceUrl]?.priorityScore(now: now) ?? 0
            if lh != rh { return lh > rh }
            if lhs.customOrder != rhs.customOrder { return lhs.customOrder < rhs.customOrder }
            let lPaginated = Self.hasPaginatedTOC(lhs)
            let rPaginated = Self.hasPaginatedTOC(rhs)
            if lPaginated != rPaginated { return !lPaginated }
            return lhs.bookSourceName.localizedStandardCompare(rhs.bookSourceName) == .orderedAscending
        }
        if let limit {
            return Array(sorted.prefix(limit))
        }
        return sorted
    }

    private static func orderSearchSources(
        for book: RecommendedBook,
        categoryID: String,
        from pool: [BookSource],
        sourceHealth: [String: SourceHealthRecord],
        now: Date
    ) -> [BookSource] {
        let isFanqie = book.rankedPlatforms.contains(.fanqie)
        let isJinjiangOrFemale = book.rankedPlatforms.contains(.jinjiang)
            || categoryID == RecommendationCategory.danmei.id
            || categoryID == RecommendationCategory.ancientRomance.id
            || categoryID == RecommendationCategory.modernRomance.id
            || categoryID == RecommendationCategory.youthRomance.id
        let isPOGB = categoryID == RecommendationCategory.poGB.id

        func affinityBoost(_ source: BookSource) -> Int {
            let blob = "\(source.bookSourceName) \(source.bookSourceUrl) \(source.searchUrl ?? "")".lowercased()
            var score = 0
            if blob.contains("xiifan.com") {
                return -200
            }
            if isFanqie {
                if blob.contains("23.225.143.232") || blob.contains("23.224.242.55") || blob.contains("零点看书") || blob.contains("森林文学") { score += 120 }
                if blob.contains("ingml.cc") || blob.contains("dingdian888") || blob.contains("biquge365") || blob.contains("qbxs.net") { score += 85 }
                if blob.contains("baowx") || blob.contains("qbiqus") || blob.contains("biquge345") || blob.contains("iinbqg") || blob.contains("xbqg777") { score += 55 }
            } else if isPOGB {
                if blob.contains("u9mm.com") || blob.contains("yy228.com") || blob.contains("eyushuwu") || blob.contains("新御书屋") || blob.contains("御书屋") { score += 120 }
                if blob.contains("303wx") || blob.contains("文学阅读") || blob.contains("jiugangbi") || blob.contains("旧钢笔") { score += 95 }
                if blob.contains("baowx") || blob.contains("aiyinbei") || blob.contains("longteng") || blob.contains("23.225.143.232") || blob.contains("23.224.242.55") { score += 70 }
            } else if isJinjiangOrFemale {
                if blob.contains("23.225.143.232") || blob.contains("23.224.242.55") || blob.contains("零点看书") || blob.contains("森林文学") { score += 110 }
                if blob.contains("303wx") || blob.contains("文学阅读") || blob.contains("jiugangbi") || blob.contains("旧钢笔") { score += 105 }
                if blob.contains("baowx") || blob.contains("玩文学") || blob.contains("aiyinbei") || blob.contains("爱因贝") || blob.contains("xhwx8") { score += 95 }
                if blob.contains("dingdian888") || blob.contains("biquge365") || blob.contains("qbxs.net") || blob.contains("biquge345") || blob.contains("qbiqus") { score += 80 }
                if blob.contains("ingml.cc") || blob.contains("新御书屋") || blob.contains("言情") { score += 55 }
            } else {
                // Qidian / QQReading / WeRead general & male hits
                if blob.contains("23.225.143.232") || blob.contains("23.224.242.55") || blob.contains("零点看书") || blob.contains("森林文学") { score += 120 }
                if blob.contains("ingml.cc") { score += 95 }
                if blob.contains("dingdian888") || blob.contains("biquge365") || blob.contains("qbxs.net") { score += 85 }
                if blob.contains("qbiqus") || blob.contains("biquge345") || blob.contains("iinbqg") || blob.contains("xbqg777") || blob.contains("biquge7.xyz") || blob.contains("xhwx8") { score += 65 }
                if blob.contains("95kxs") || blob.contains("wuxiayue") || blob.contains("bqg123") || blob.contains("biquges123") || blob.contains("dtxsw") || blob.contains("zzdushu") { score += 45 }
            }
            if !Self.hasPaginatedTOC(source) { score += 10 }
            return score
        }

        return pool.sorted { lhs, rhs in
            let lh = sourceHealth[lhs.bookSourceUrl]?.priorityScore(now: now) ?? 0
            let rh = sourceHealth[rhs.bookSourceUrl]?.priorityScore(now: now) ?? 0
            // Only demote persistently failing sources (score < -80) below healthy ones;
            // mild transient penalties must not permanently banish golden sources.
            let lSeverelyUnhealthy = lh < -80
            let rSeverelyUnhealthy = rh < -80
            if lSeverelyUnhealthy != rSeverelyUnhealthy { return !lSeverelyUnhealthy }
            let la = affinityBoost(lhs)
            let ra = affinityBoost(rhs)
            if la != ra { return la > ra }
            if lh != rh { return lh > rh }
            if lhs.customOrder != rhs.customOrder { return lhs.customOrder < rhs.customOrder }
            return lhs.bookSourceName.localizedStandardCompare(rhs.bookSourceName) == .orderedAscending
        }
    }

    private static func promotingOrigin(_ origin: RecommendationOrigin, sourceOrder: Int? = nil, on book: RecommendedBook) -> RecommendedBook {
        var updated = book
        updated.primaryOrigin = origin
        if let sourceOrder {
            updated.sourceOrder = sourceOrder
        }
        var origins = updated.candidateOrigins.filter { $0.sourceURL != origin.sourceURL }
        origins.insert(origin, at: 0)
        updated.candidateOrigins = origins
        return updated
    }

    private static func enrichVerifiedBook(
        _ book: RecommendedBook,
        verifiedOrigin: RecommendationOrigin,
        sourceOrder: Int? = nil,
        detailBook: Book,
        chapters: [BookChapter]
    ) -> RecommendedBook {
        var updated = promotingOrigin(verifiedOrigin, sourceOrder: sourceOrder, on: book)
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
    case officialRank = "官方新榜"
    case affinity = "猜你喜欢"
    case shuffle = "随机漫游"
    case hiddenGems = "冷门遗珠"
    case wordCountDesc = "长篇优先"

    public var systemImage: String {
        switch self {
        case .hot: return "flame"
        case .officialRank: return "crown"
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
    public let platformCounts: [OfficialRankingPlatform: Int]
    public let hiddenShelfCount: Int
    public let hiddenDismissedCount: Int

    public var jinjiangCount: Int {
        platformCounts[.jinjiang, default: 0]
    }

    public func count(for platform: OfficialRankingPlatform) -> Int {
        platformCounts[platform, default: 0]
    }

    public static let empty = RecommendationFeedResult(
        items: [],
        visiblePoolCount: 0,
        serializingCount: 0,
        completedCount: 0,
        newBatchCount: 0,
        platformCounts: [:],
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
        platformFilter: OfficialRankingPlatform? = nil,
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
        var platformCounts: [OfficialRankingPlatform: Int] = [:]
        for item in visiblePool {
            for platform in item.book.rankedPlatforms {
                platformCounts[platform, default: 0] += 1
            }
        }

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

        let activePlatform = platformFilter ?? (onlyJinjiang ? .jinjiang : nil)
        if let activePlatform {
            filtered = filtered.filter { $0.book.rankedPlatforms.contains(activePlatform) }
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
            if let activePlatform {
                // When filtering by a specific official platform (e.g. 起点榜 / QQ阅读榜 / 微信读书榜 / 七猫榜 / 晋江榜),
                // honor that platform's live official rank order first so fresh current-month #1/#2/#3 hits stay at the top
                // instead of being buried under old completed classics with higher scraper counts.
                filtered.sort { lhs, rhs in
                    if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                    let lRank = lhs.book.officialRank(for: activePlatform) ?? Int.max
                    let rRank = rhs.book.officialRank(for: activePlatform) ?? Int.max
                    if lRank != rRank { return lRank < rRank }
                    if lhs.book.recommendCount != rhs.book.recommendCount {
                        return lhs.book.recommendCount > rhs.book.recommendCount
                    }
                    let lhsRich = richnessScore(lhs.book)
                    let rhsRich = richnessScore(rhs.book)
                    if lhsRich != rhsRich { return lhsRich > rhsRich }
                    return lhs.book.sourceOrder < rhs.book.sourceOrder
                }
            } else {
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
            }
        case .officialRank:
            filtered.sort { lhs, rhs in
                if lhs.isSeen != rhs.isSeen { return !lhs.isSeen }
                let lRank = activePlatform.flatMap { lhs.book.officialRank(for: $0) } ?? lhs.book.bestOfficialRank ?? Int.max
                let rRank = activePlatform.flatMap { rhs.book.officialRank(for: $0) } ?? rhs.book.bestOfficialRank ?? Int.max
                if lRank != rRank { return lRank < rRank }
                if lhs.book.rankedPlatforms.count != rhs.book.rankedPlatforms.count {
                    return lhs.book.rankedPlatforms.count > rhs.book.rankedPlatforms.count
                }
                if lhs.book.recommendCount != rhs.book.recommendCount {
                    return lhs.book.recommendCount > rhs.book.recommendCount
                }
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
            platformCounts: platformCounts,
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
