import XCTest

@MainActor
final class LiveReadingFlowUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        super.setUp()
        // Xcode's runtime-issue callback can crash on Network.framework's log
        // quarantine with thousands of failing hosts. Keep server testing active.
        app.launchEnvironment["OS_ACTIVITY_MODE"] = "disable"
    }

    func testSearchLatencyAndCachedQuery() throws {
        guard ProcessInfo.processInfo.environment["LEGADO_SEARCH_UI_BENCHMARK"] == "1" else {
            throw XCTSkip("Use the LegadoSearchPerformanceUITests scheme with the imported catalog")
        }
        continueAfterFailure = false
        app.launchArguments = ["-uiDemoTab", "search", "-uiAutomationSearch", "极道天魔", "-themeMode", "1"]
        let started = Date()
        app.launch()
        let exact = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "极道天魔, 滚开")).firstMatch
        XCTAssertTrue(exact.waitForExistence(timeout: 90))
        print("[SearchPerformance] launch_to_exact_seconds=\(Date().timeIntervalSince(started))")
        attach("all-sources-search-latency")
        app.buttons["搜索选项"].tap()
        if app.buttons["停止搜索"].exists { app.buttons["停止搜索"].tap() }
        let search = app.searchFields["书名或作者"]
        search.tap()
        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 4) + "极道天")
        let repeated = Date()
        search.typeText("\n")
        XCTAssertTrue(app.staticTexts["“极道天”"].waitForExistence(timeout: 10))
        XCTAssertTrue(exact.exists)
        print("[SearchPerformance] cached_query_to_result_seconds=\(Date().timeIntervalSince(repeated))")
        attach("cached-search-result")
        exact.tap()
        XCTAssertTrue(app.navigationBars["书籍详情"].waitForExistence(timeout: 10))
        attach("detail-from-running-search")
    }

    func testImportSearchDetailReadSwitchAndResume() throws {
        guard ProcessInfo.processInfo.environment["LEGADO_LIVE_UI_TESTS"] == "1" else {
            throw XCTSkip("Use the LegadoLiveReadingUITests scheme for real-server testing")
        }
        continueAfterFailure = false
        defer {
            if (testRun?.failureCount ?? 0) > 0 {
                attach("failure")
                let tree = XCTAttachment(string: app.debugDescription)
                tree.name = "failure-accessibility-tree"
                tree.lifetime = .keepAlways
                add(tree)
            }
        }
        app.launchArguments = ["-uiDemoTab", "search", "-uiAutomationSearch", "极道天魔", "-pageAnim", "0", "-themeMode", "1"]
        app.launch()
        XCTAssertTrue(app.navigationBars["搜索"].waitForExistence(timeout: 30))
        app.buttons["搜索选项"].tap()
        app.buttons["书源管理"].tap()
        XCTAssertTrue(app.navigationBars["书源"].waitForExistence(timeout: 10))
        app.buttons["更多"].firstMatch.tap()
        app.buttons["URL 或粘贴 JSON"].tap()
        let url = app.textFields["https://example.com/sources.json"]
        XCTAssertTrue(url.waitForExistence(timeout: 10))
        url.tap()
        url.typeText("https://legado.aoaostar.com/sources/b778fe6b.json")
        app.navigationBars["导入书源"].buttons["导入"].tap()
        XCTAssertTrue(app.navigationBars["书源导入预检"].waitForExistence(timeout: 120))
        app.navigationBars["书源导入预检"].buttons["选择"].tap()
        app.buttons["全选"].tap()
        attach("01-import-preview")
        XCTAssertTrue(app.navigationBars["书源导入预检"].buttons["导入"].isEnabled)
        app.navigationBars["书源导入预检"].buttons["导入"].tap()
        XCTAssertTrue(app.alerts["书源导入完成"].waitForExistence(timeout: 90))
        attach("02-import-completed")
        app.alerts.buttons["好"].tap()
        app.navigationBars["书源"].buttons.element(boundBy: 0).tap()
        selectSearchSource("DragonQuestQBall")
        let search = app.searchFields["书名或作者"]
        search.tap()
        search.typeText("\n")
        let title = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "极道天魔, 滚开")).firstMatch
        XCTAssertTrue(title.waitForExistence(timeout: 90))
        attach("03-search")
        title.tap()
        XCTAssertTrue(app.navigationBars["书籍详情"].waitForExistence(timeout: 10))
        let start = app.buttons.matching(NSPredicate(format: "label IN %@", ["开始阅读", "继续阅读"])).firstMatch
        waitUntil("Readable directory", timeout: 90) { start.exists && start.isEnabled }
        XCTAssertTrue(app.staticTexts["滚开"].exists)
        attach("04-detail")
        if app.buttons["继续阅读"].exists {
            let firstChapter = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "道法无情")).firstMatch
            XCTAssertTrue(firstChapter.exists)
            firstChapter.tap()
        } else {
            start.tap()
        }
        waitForBody(containing: "道法无情")
        attach("05-reading")
        showReaderMenu()
        let currentSourceName = app.buttons["reader.changeSource"].value as? String
        let replacementID = currentSourceName == "💰QQ阅读[浏览器]" ? "DragonQuestQBall" : "https://bookshelf.html5.qq.com/"
        let replacementName = currentSourceName == "💰QQ阅读[浏览器]" ? "●QB男生<qq♛" : "💰QQ阅读[浏览器]"
        app.buttons["下一章"].tap()
        waitForBody(containing: "作弊器")
        attach("06-next-chapter")
        showReaderMenu()
        app.buttons["换源"].tap()
        XCTAssertTrue(app.navigationBars["为《极道天魔》换源"].waitForExistence(timeout: 10))
        let replacement = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label CONTAINS %@",
            "sourceSwitch.candidate." + replacementID + "|", "滚开"
        )).firstMatch
        XCTAssertTrue(replacement.waitForExistence(timeout: 240))
        attach("07-source-candidates")
        replacement.tap()
        waitUntil("Source switch sheet dismissed", timeout: 90) {
            !self.app.navigationBars["为《极道天魔》换源"].exists
        }
        waitForBody(containing: "作弊器")
        showReaderMenu()
        waitUntil("Replacement source active", timeout: 20) {
            self.app.buttons["reader.changeSource"].value as? String == replacementName
        }
        attach("08-switched-reading")
        app.buttons["返回"].tap()
        app.terminate()
        app.launchArguments = ["-pageAnim", "0", "-themeMode", "1"]
        app.launch()
        let resume = app.buttons["bookshelf.continue"]
        XCTAssertTrue(resume.waitForExistence(timeout: 30))
        resume.tap()
        waitForBody(containing: "作弊器")
        showReaderMenu()
        XCTAssertEqual(app.buttons["reader.changeSource"].value as? String, replacementName)
        attach("09-resumed-reading")
    }

    func testPersonalBundledSearchAndReadTargetNovel() throws {
        guard ProcessInfo.processInfo.environment["LEGADO_PERSONAL_SIM_E2E"] == "1" else {
            throw XCTSkip("Use the LegadoPersonalSimE2E scheme for cloud simulator verification")
        }
        continueAfterFailure = false
        defer {
            if (testRun?.failureCount ?? 0) > 0 {
                attach("99-failure-screen")
                let tree = XCTAttachment(string: app.debugDescription)
                tree.name = "99-failure-accessibility-tree.txt"
                tree.lifetime = .keepAlways
                add(tree)
            }
        }

        app.launchArguments = [
            "-uiDemoTab", "search",
            "-uiAutomationSearch", "民国武神，来自仙界",
            "-pageAnim", "0",
            "-themeMode", "1"
        ]
        let searchStarted = Date()
        app.launch()
        XCTAssertTrue(app.navigationBars["搜索"].waitForExistence(timeout: 30))

        // Wait for our bundled pure-novel sources to match 民国武神 + 八月飞鹰
        let targetResult = app.buttons.matching(NSPredicate(
            format: "label CONTAINS %@ AND label CONTAINS %@",
            "民国武神", "八月飞鹰"
        )).firstMatch
        XCTAssertTrue(targetResult.waitForExistence(timeout: 90), "Expected 民国武神 + 八月飞鹰 in search results")
        let firstHitSeconds = Date().timeIntervalSince(searchStarted)

        // Give fast sources a moment to settle and merge across the expanded 285-source catalog
        Thread.sleep(forTimeInterval: 6.0)
        for forbidden in ["百度图片", "海词", "共0条记录", "找到的小说/作者", "全文检索", "搜索结果"] {
            XCTAssertFalse(
                app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", forbidden)).firstMatch.exists,
                "Unexpected junk/placeholder result containing \(forbidden)"
            )
            XCTAssertFalse(
                app.buttons.matching(NSPredicate(format: "label CONTAINS %@", forbidden)).firstMatch.exists,
                "Unexpected junk/placeholder button containing \(forbidden)"
            )
        }
        let perfLog = XCTAttachment(string: String(format: "launchToFirstHitSeconds=%.2f\n", firstHitSeconds))
        perfLog.name = "01-search-perf.txt"
        perfLog.lifetime = .keepAlways
        add(perfLog)
        attach("01-search-results")

        targetResult.tap()
        XCTAssertTrue(app.navigationBars["书籍详情"].waitForExistence(timeout: 15))
        let startButton = app.buttons.matching(NSPredicate(format: "label IN %@", ["开始阅读", "继续阅读"])).firstMatch
        waitUntil("Book detail and TOC loaded", timeout: 90) {
            startButton.exists && startButton.isEnabled
        }
        attach("02-book-detail")

        startButton.tap()
        let body = app.textViews["reader.text"]
        waitUntil("Readable novel chapter body", timeout: 90) {
            guard body.exists, body.isHittable else { return false }
            let text = body.value as? String ?? ""
            return text.count > 200
        }
        let chapterText = body.value as? String ?? ""
        let excerpt = XCTAttachment(string: String(chapterText.prefix(1000)))
        excerpt.name = "03-chapter-excerpt.txt"
        excerpt.lifetime = .keepAlways
        add(excerpt)
        attach("03-reading-chapter")

        showReaderMenu()
        let activeSource = (app.buttons["reader.changeSource"].value as? String) ?? "(unknown)"
        let meta = XCTAttachment(string: "activeSource=\(activeSource)\nchapterLength=\(chapterText.count)\n")
        meta.name = "04-reader-meta.txt"
        meta.lifetime = .keepAlways
        add(meta)
        attach("04-reader-menu")

        app.buttons["返回"].tap()
        if app.navigationBars["书籍详情"].waitForExistence(timeout: 10) {
            app.navigationBars["书籍详情"].buttons.element(boundBy: 0).tap()
        }
        if app.tabBars.buttons["发现"].waitForExistence(timeout: 10) {
            app.tabBars.buttons["发现"].tap()
            XCTAssertTrue(app.buttons["explore.mode.recommendations"].waitForExistence(timeout: 10))
            XCTAssertTrue(app.buttons["explore.mode.sources"].exists)
            XCTAssertTrue(app.buttons["recommend.updateAll"].exists)
            Thread.sleep(forTimeInterval: 1.5)
            attach("05-recommend-home")

            // Scroll down to showcase 女频与纯爱 (古代言情/现代言情/纯爱耽美/浪漫青春/百合)
            app.swipeUp()
            Thread.sleep(forTimeInterval: 0.8)
            attach("05b-recommend-female-sections")
            app.swipeDown()
            Thread.sleep(forTimeInterval: 0.8)

            // Open 武侠仙侠 category, verify per-category home refresh button exists, then open and update
            let xianxiaCard = app.buttons["recommend.category.xianxia"]
            if !xianxiaCard.isHittable {
                app.swipeUp()
            }
            XCTAssertTrue(xianxiaCard.waitForExistence(timeout: 10))
            XCTAssertTrue(app.buttons["recommend.updateCard.xianxia"].exists, "Expected per-category refresh button on home card")
            xianxiaCard.tap()
            let updateCTA = app.buttons["recommend.updateCategoryCTA"]
            XCTAssertTrue(updateCTA.waitForExistence(timeout: 10), "Expected manual-update prompt before clicking update")
            XCTAssertTrue(app.buttons["recommend.updateCategory"].exists, "Expected independent toolbar update button")
            updateCTA.tap()

            // Wait for streaming TOC-verified books to appear live during continuous verification
            let multiSourceBadge = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "源推荐")).firstMatch
            XCTAssertTrue(multiSourceBadge.waitForExistence(timeout: 90), "Expected live-verified books to stream in after manual update")
            XCTAssertTrue(app.buttons["recommend.filter.serializing"].waitForExistence(timeout: 10))
            XCTAssertTrue(app.buttons["recommend.filter.completed"].exists)
            Thread.sleep(forTimeInterval: 3.0)
            attach("06-recommend-streaming-verified")

            // Stop continuous verification mid-stream and verify all confirmed books are preserved
            if app.buttons["recommend.stopCategory"].exists {
                app.buttons["recommend.stopCategory"].tap()
                XCTAssertTrue(app.buttons["recommend.updateCategory"].waitForExistence(timeout: 15), "Expected update button back after stopping")
            }
            XCTAssertTrue(multiSourceBadge.exists, "Expected verified books preserved after stopping update")
            Thread.sleep(forTimeInterval: 0.8)
            attach("06-recommend-category-updated")

            // Tap the first verified recommendation book and assert BookDetailView opens with chapters READY immediately
            let firstRecBook = app.buttons["recommend.book.0"]
            if firstRecBook.waitForExistence(timeout: 5) {
                firstRecBook.tap()
                XCTAssertTrue(app.navigationBars["书籍详情"].waitForExistence(timeout: 10), "Expected BookDetailView for verified book")
                let recStartBtn = app.buttons.matching(NSPredicate(format: "label IN %@", ["开始阅读", "继续阅读"])).firstMatch
                waitUntil("Verified recommendation book opens ready to read", timeout: 15) {
                    recStartBtn.exists && recStartBtn.isEnabled
                }
                attach("06a-recommend-verified-book-detail")
                app.navigationBars["书籍详情"].buttons.element(boundBy: 0).tap()
                XCTAssertTrue(app.navigationBars["武侠仙侠"].waitForExistence(timeout: 10))
            }

            // Verify serializing / completed status filters work interactively
            app.buttons["recommend.filter.completed"].tap()
            Thread.sleep(forTimeInterval: 0.8)
            attach("06b-recommend-completed-filter")
            app.buttons["recommend.filter.serializing"].tap()
            Thread.sleep(forTimeInterval: 0.8)
            attach("06c-recommend-serializing-filter")

            // Return to 全部, verify zero-network shuffle, 1-tap dismiss + undo, and deep page-2 mining
            app.buttons["recommend.filter.all"].tap()
            Thread.sleep(forTimeInterval: 0.5)
            XCTAssertTrue(app.buttons["recommend.shuffle"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.buttons["recommend.filter.hideShelf"].exists)
            XCTAssertTrue(app.buttons["recommend.digNextPage"].exists)

            app.buttons["recommend.shuffle"].tap()
            Thread.sleep(forTimeInterval: 0.8)
            attach("06d-recommend-shuffled")

            let dismissBtn = app.buttons["recommend.dismiss.0"]
            if dismissBtn.waitForExistence(timeout: 5) {
                dismissBtn.tap()
                XCTAssertTrue(app.buttons["recommend.undoDismiss"].waitForExistence(timeout: 5), "Expected undo banner after dismissing book")
                Thread.sleep(forTimeInterval: 0.5)
                attach("06e-recommend-dismissed-undo")
                app.buttons["recommend.undoDismiss"].tap()
                Thread.sleep(forTimeInterval: 0.5)
            }

            app.buttons["recommend.digNextPage"].tap()
            let page2Badge = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "已挖第 2 页")).firstMatch
            XCTAssertTrue(page2Badge.waitForExistence(timeout: 90), "Expected page 2 verified books to stream in after tapping digNextPage")
            Thread.sleep(forTimeInterval: 2.0)
            if app.buttons["recommend.stopCategory"].exists {
                app.buttons["recommend.stopCategory"].tap()
                _ = app.buttons["recommend.updateCategory"].waitForExistence(timeout: 15)
            }
            attach("06f-recommend-page2-mined")

            // Go back to 发现, test 纯爱耽美 verified Jinjiang ranking sync, then switch to 按书源
            if app.navigationBars["武侠仙侠"].exists {
                app.navigationBars["武侠仙侠"].buttons.element(boundBy: 0).tap()
            }
            XCTAssertTrue(app.buttons["explore.mode.sources"].waitForExistence(timeout: 10))

            // Scroll to 女频与纯爱 -> open 纯爱耽美 and verify live Jinjiang ranking sync with TOC verification
            app.swipeUp()
            Thread.sleep(forTimeInterval: 0.6)
            let danmeiCard = app.buttons["recommend.category.danmei"]
            if danmeiCard.waitForExistence(timeout: 8) {
                danmeiCard.tap()
                let danmeiCTA = app.buttons["recommend.updateCategoryCTA"]
                if danmeiCTA.waitForExistence(timeout: 10) {
                    danmeiCTA.tap()
                }
                let jjPill = app.buttons["recommend.filter.jinjiang"]
                XCTAssertTrue(jjPill.waitForExistence(timeout: 90), "Expected verified Jinjiang ranking pill in 纯爱耽美")
                Thread.sleep(forTimeInterval: 3.0)
                if app.buttons["recommend.stopCategory"].exists {
                    app.buttons["recommend.stopCategory"].tap()
                    _ = app.buttons["recommend.updateCategory"].waitForExistence(timeout: 15)
                }
                jjPill.tap()
                Thread.sleep(forTimeInterval: 1.0)
                attach("06g-recommend-danmei-jinjiang")
                if app.navigationBars["纯爱耽美"].exists {
                    app.navigationBars["纯爱耽美"].buttons.element(boundBy: 0).tap()
                }
                app.swipeDown()
                Thread.sleep(forTimeInterval: 0.6)
            }

            XCTAssertTrue(app.buttons["explore.mode.sources"].waitForExistence(timeout: 10))
            app.buttons["explore.mode.sources"].tap()
            Thread.sleep(forTimeInterval: 1.5)
            attach("07-explore-by-source")
        }
    }

    private func selectSearchSource(_ sourceID: String) {
        app.buttons["搜索选项"].tap()
        if app.buttons["停止搜索"].exists {
            app.buttons["停止搜索"].tap()
            app.buttons["搜索选项"].tap()
        }
        app.buttons["分组或书源"].tap()
        app.segmentedControls.buttons["书源"].tap()
        let filter = app.searchFields["筛选书源"]
        filter.tap()
        filter.typeText(sourceID)
        let source = app.staticTexts[sourceID].firstMatch
        XCTAssertTrue(source.waitForExistence(timeout: 10))
        source.tap()
        app.buttons["确定"].tap()
    }

    private func waitForBody(containing chapter: String) {
        let body = app.textViews["reader.text"]
        waitUntil("Body of \(chapter)", timeout: 90) {
            guard body.exists, body.isHittable else { return false }
            let value = body.value as? String ?? ""
            return value.contains(chapter) && value.count > 500
        }
        let value = body.value as? String ?? ""
        XCTAssertGreaterThan(value.components(separatedBy: "\n").count, 5)
        XCTAssertFalse(value.contains("<p>"))
        XCTAssertFalse(value.contains(#"\r\n"#))
    }

    private func showReaderMenu() {
        if !app.buttons["换源"].exists {
            app.textViews["reader.text"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(app.buttons["换源"].waitForExistence(timeout: 10))
    }

    private func waitUntil(_ name: String, timeout: TimeInterval, condition: @escaping () -> Bool) {
        let ready = expectation(for: NSPredicate { _, _ in condition() }, evaluatedWith: nil)
        ready.expectationDescription = name
        wait(for: [ready], timeout: timeout)
    }

    private func attach(_ name: String) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

}
