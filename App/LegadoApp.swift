import SwiftUI
#if os(iOS) && canImport(BackgroundTasks)
import BackgroundTasks
#endif

@MainActor
final class RecommendationBackgroundCoordinator {
    static let shared = RecommendationBackgroundCoordinator()
    weak var recommendations: RecommendationViewModel?
    weak var sourceLibrary: SourceLibraryModel?
    private init() {}
}

@main
struct LegadoApp: App {
    @UIApplicationDelegateAdaptor(LegadoAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var sourceLibrary: SourceLibraryModel
    @StateObject private var bookLibrary: BookLibraryModel
    @StateObject private var replaceRuleLibrary: ReplaceRuleLibraryModel
    @StateObject private var readingActivity: ReadingActivityModel
    @StateObject private var rssLibrary: RSSLibraryModel
    @StateObject private var ruleSubscriptions: RuleSubscriptionModel
    @StateObject private var recommendations: RecommendationViewModel

    init() {
        AppDiagnostics.shared.start()
        SourceWebViewExecutorRegistry.shared.register(WKSourceWebViewExecutor())
        let demo = ProcessInfo.processInfo.arguments.contains("-uiDemo")
        let sourceLib = demo
            ? SourceLibraryModel.demo(sources: DemoContent.sources)
            : SourceLibraryModel.live()
        let recModel = RecommendationViewModel.live()
        RecommendationBackgroundCoordinator.shared.sourceLibrary = sourceLib
        RecommendationBackgroundCoordinator.shared.recommendations = recModel
        _sourceLibrary = StateObject(wrappedValue: sourceLib)
        _bookLibrary = StateObject(wrappedValue: demo
            ? BookLibraryModel.demo(books: DemoContent.books)
            : BookLibraryModel.live())
        _replaceRuleLibrary = StateObject(wrappedValue: demo
            ? ReplaceRuleLibraryModel.demo()
            : ReplaceRuleLibraryModel.live())
        _readingActivity = StateObject(wrappedValue: demo
            ? ReadingActivityModel.demo(bookmarks: DemoContent.bookmarks, records: DemoContent.readRecords)
            : ReadingActivityModel.live())
        _rssLibrary = StateObject(wrappedValue: RSSLibraryModel.live())
        _ruleSubscriptions = StateObject(wrappedValue: RuleSubscriptionModel())
        _recommendations = StateObject(wrappedValue: recModel)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(sourceLibrary)
                .environmentObject(bookLibrary)
                .environmentObject(replaceRuleLibrary)
                .environmentObject(readingActivity)
                .environmentObject(rssLibrary)
                .environmentObject(ruleSubscriptions)
                .environmentObject(recommendations)
                .task {
                    await sourceLibrary.load()
                    // Pre-warm Explore cache and single-pass source counts immediately off the main thread
                    // so the first tap on the Explore tab is instantaneous.
                    Task {
                        await recommendations.prewarmAsync(sources: sourceLibrary.sources)
                    }
                    if let index = ProcessInfo.processInfo.arguments.firstIndex(of: "-uiAutomationImportURL"),
                       ProcessInfo.processInfo.arguments.indices.contains(index + 1),
                       let url = URL(string: ProcessInfo.processInfo.arguments[index + 1]) {
                        await sourceLibrary.handleDeepLink(url)
                        if ProcessInfo.processInfo.arguments.contains("-uiAutomation") {
                            sourceLibrary.notice = nil
                        }
                    }
                    await bookLibrary.load()
                    await replaceRuleLibrary.load()
                    await readingActivity.load()
                    await rssLibrary.load()
                    await ruleSubscriptions.load()
                    if !ProcessInfo.processInfo.arguments.contains("-uiDemo") {
                        let upgradedBundledSources = await BundledConfigLoader.importIfNeeded(
                            sourceLibrary: sourceLibrary,
                            replaceRuleLibrary: replaceRuleLibrary,
                            rssLibrary: rssLibrary
                        )
                        if upgradedBundledSources {
                            recommendations.clearStaleSourceHealth()
                        }
                        await recommendations.prewarmAsync(sources: sourceLibrary.sources)
                        recommendations.resumeIfPausedForBackground(sources: sourceLibrary.sources)
                    }
                    if UserDefaults.standard.bool(forKey: "auto_refresh") {
                        await bookLibrary.checkForUpdates(sources: sourceLibrary.sources, onlyRead: UserDefaults.standard.bool(forKey: "onlyUpdateRead"))
                    }
                    await ruleSubscriptions.checkAutomaticUpdates(bookSources: sourceLibrary, rssSources: rssLibrary, replaceRules: replaceRuleLibrary)
                }
                .onChange(of: scenePhase) { newPhase in
                    recommendations.handleScenePhaseChanged(newPhase, sources: sourceLibrary.sources)
                }
                .onOpenURL { url in
                    Task {
                        if url.isFileURL && url.pathExtension.lowercased() == "epub" {
                            let file = LocalBookImportFile(url: url)
                            await bookLibrary.load()
                            await bookLibrary.importPickedLocalFiles([file])
                            sourceLibrary.notice = .init(kind: bookLibrary.errorMessage == nil ? .success : .error,
                                                         title: bookLibrary.errorMessage == nil ? "EPUB 已加入书架" : "导入失败",
                                                         detail: bookLibrary.errorMessage ?? url.lastPathComponent)
                            return
                        }
                        await sourceLibrary.load()
                        if RuleImportInput.isDeepLink(url, for: "replaceRule") {
                            await replaceRuleLibrary.load()
                            await replaceRuleLibrary.importText(url.absoluteString)
                            if let notice = replaceRuleLibrary.notice {
                                sourceLibrary.notice = .init(kind: notice.kind == .error ? .error : .success, title: notice.title, detail: notice.detail)
                                replaceRuleLibrary.notice = nil
                            }
                        } else { await sourceLibrary.handleDeepLink(url) }
                    }
                }
        }
    }
}

final class LegadoAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        #if os(iOS) && canImport(BackgroundTasks)
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: RecommendationViewModel.backgroundProcessingTaskIdentifier,
            using: nil
        ) { task in
            guard let processingTask = task as? BGProcessingTask else {
                task.setTaskCompleted(success: true)
                return
            }
            Task { @MainActor in
                let coordinator = RecommendationBackgroundCoordinator.shared
                let sourceLib = coordinator.sourceLibrary ?? SourceLibraryModel.live()
                if sourceLib.sources.isEmpty {
                    await sourceLib.load()
                }
                let recModel = coordinator.recommendations ?? RecommendationViewModel.live()
                processingTask.expirationHandler = {
                    Task { @MainActor in
                        recModel.pauseForBackgroundExpiration()
                    }
                }
                recModel.handleBackgroundProcessingTask(sources: sourceLib.sources) { success in
                    processingTask.setTaskCompleted(success: success)
                }
            }
        }
        #endif
        return true
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        ReaderScreenOrientation.supportedOrientations
    }
}
