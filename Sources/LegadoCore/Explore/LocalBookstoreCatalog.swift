import Foundation

public enum LocalBookstoreCatalog: Sendable {
    public static let sourceURL = "local://bookstore"
    public static let sourceName = "精选书库（内置榜单与分类）"
    public static let sourceGroup = "内置书库"
    public static let urlPrefix = "local://extraData/"
    public static let bookURLPrefix = "local://book/"
    private static let sourceOrder = -100

    public static let categories: [(title: String, file: String)] = [
        ("男频精选", "male_books.json"),
        ("男频日榜", "male_ri.json"),
        ("男频周榜", "male_zhou.json"),
        ("男频月榜", "male_yue.json"),
        ("男频热搜", "male_ss_hot.json"),
        ("男频热搜榜", "male_ss_search.json"),
        ("男频完结/随机", "male_sj.json"),
        ("男频轮播", "banner_male.json"),
        ("女频精选", "female_books.json"),
        ("女频日榜", "female_ri.json"),
        ("女频周榜", "female_zhou.json"),
        ("女频月榜", "female_yue.json"),
        ("女频热搜", "female_ss_hot.json"),
        ("女频热搜榜", "female_ss_search.json"),
        ("女频完结/随机", "female_sj.json"),
        ("女频轮播", "banner_female.json"),
        ("玄幻", "玄幻.json"),
        ("仙侠", "仙侠.json"),
        ("武侠", "武侠.json"),
        ("奇幻", "奇幻.json"),
        ("都市", "都市.json"),
        ("历史", "历史.json"),
        ("军事", "军事.json"),
        ("悬疑", "悬疑.json"),
        ("灵异", "灵异.json"),
        ("科幻", "科幻.json"),
        ("游戏", "游戏.json"),
        ("体育", "体育.json"),
        ("职场", "职场.json"),
        ("轻小说", "轻小说.json"),
        ("古代言情", "f_古代言情.json"),
        ("现代言情", "f_现代言情.json"),
        ("女频玄幻奇幻", "f_玄幻奇幻.json"),
        ("女频武侠仙侠", "f_武侠仙侠.json"),
        ("女频科幻", "f_科幻.json"),
        ("青春校园", "f_青春校园.json")
    ]

    public static func createBookSource() -> BookSource {
        var source = BookSource(bookSourceUrl: sourceURL, bookSourceName: sourceName)
        source.bookSourceGroup = sourceGroup
        source.bookSourceType = 0
        source.customOrder = sourceOrder
        source.enabled = true
        source.enabledExplore = true
        source.exploreUrl = categories
            .map { "\($0.title)::\(urlPrefix)\($0.file)" }
            .joined(separator: "\n")
        source.bookSourceComment = "内置书城分类与榜单书单（36个分类），点击任意书籍将自动全网搜书。"
        return source
    }

    public static func loadCategory(
        url: String,
        page: Int,
        source: BookSource? = nil,
        bundle: Bundle = .main
    ) -> [SearchBook] {
        guard page <= 1 else { return [] }
        let fileName = sanitizedFileName(from: url)
        guard !fileName.isEmpty,
              let resourceURL = bundle.url(forResource: "extraData", withExtension: "json"),
              let data = try? Data(contentsOf: resourceURL),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entries = root[fileName] as? [[String: Any]] else {
            return []
        }

        let catalogSource = source ?? createBookSource()
        var books: [SearchBook] = []
        books.reserveCapacity(entries.count)
        var seenURLs = Set<String>()

        for (index, entry) in entries.enumerated() {
            let name = firstString(in: entry, keys: ["name", "title"])
            guard !name.isEmpty else { continue }

            let author = firstString(in: entry, keys: ["author"])
            let rawBookURL = firstString(in: entry, keys: ["bookUrl"])
            var bookURL = rawBookURL.isEmpty ? "\(bookURLPrefix)\(fileName)/\(index)" : rawBookURL
            if !seenURLs.insert(bookURL).inserted {
                bookURL = "\(bookURL)#\(index)"
                seenURLs.insert(bookURL)
            }

            var book = SearchBook(
                bookURL: bookURL,
                origin: catalogSource.bookSourceUrl,
                originName: catalogSource.bookSourceName,
                type: catalogSource.bookSourceType,
                name: name,
                author: author
            )

            let kindParts = [
                firstString(in: entry, keys: ["kind"]),
                firstString(in: entry, keys: ["tag"]),
                firstString(in: entry, keys: ["status"])
            ].filter { !$0.isEmpty }
            if !kindParts.isEmpty {
                book.kind = kindParts.joined(separator: " · ")
            }

            let cover = firstString(in: entry, keys: ["coverUrl", "img"])
            if !cover.isEmpty { book.coverURL = cover }

            let intro = firstString(in: entry, keys: ["intro", "desc"])
            if !intro.isEmpty { book.intro = intro }

            let latest = firstString(in: entry, keys: ["latestChapterTitle"])
            if !latest.isEmpty { book.latestChapterTitle = latest }

            book.originOrder = catalogSource.customOrder
            books.append(book)
        }
        return books
    }

    private static func sanitizedFileName(from url: String) -> String {
        let trimmed = url.hasPrefix(urlPrefix) ? String(url.dropFirst(urlPrefix.count)) : url
        let cleaned = trimmed
            .split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? trimmed
        let noFragment = cleaned
            .split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? cleaned
        let fileName = noFragment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !fileName.isEmpty,
              !fileName.contains(".."),
              !fileName.contains("/"),
              !fileName.contains("\\") else {
            return ""
        }
        return fileName
    }

    private static func firstString(in dict: [String: Any], keys: [String]) -> String {
        for key in keys {
            if let value = dict[key] as? String {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }
        return ""
    }
}
