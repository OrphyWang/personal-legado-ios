import Foundation
#if SWIFT_PACKAGE
import LegadoCore
#endif

@MainActor
enum BundledConfigLoader {
    private static let importedVersionKey = "personal_legado.bundled_config_version"
    private static let currentVersion = 2

    static func importIfNeeded(
        sourceLibrary: SourceLibraryModel,
        replaceRuleLibrary: ReplaceRuleLibraryModel,
        rssLibrary: RSSLibraryModel,
        bundle: Bundle = .main,
        defaults: UserDefaults = .standard
    ) async {
        let installedVersion = defaults.integer(forKey: importedVersionKey)
        guard installedVersion < currentVersion else { return }

        let bookSourcesData = loadResourceData(name: "bookSources", ext: "json", bundle: bundle) ?? Data("[]".utf8)
        // v2 replaces v1's unpurged mixed sources (e.g. Baidu/Dict/VIP) with verified pure-novel sources.
        await sourceLibrary.replaceBundledDefaults(
            bookSourcesData,
            prependSource: LocalBookstoreCatalog.createBookSource()
        )
        if installedVersion < 2 {
            defaults.set(true, forKey: "precisionSearch")
        }

        if let replaceData = loadResourceData(name: "replaceRules", ext: "json", bundle: bundle) {
            await replaceRuleLibrary.importBundledDefaults(replaceData)
        }

        if let rssData = loadResourceData(name: "rssSources", ext: "json", bundle: bundle) {
            await rssLibrary.importBundledDefaults(rssData)
        }

        defaults.set(currentVersion, forKey: importedVersionKey)
    }

    private static func loadResourceData(name: String, ext: String, bundle: Bundle) -> Data? {
        guard let url = bundle.url(forResource: name, withExtension: ext) else { return nil }
        return try? Data(contentsOf: url)
    }
}
