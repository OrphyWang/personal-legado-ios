# 个人书屋（MyLegadoIOS）构建与安装指南

本项目基于开源 iOS 阅读框架 [Aminark/legado-ios](https://github.com/Aminark/legado-ios)（Swift 6 / SwiftUI，最低支持 iOS 15.0）定制，已将**笔趣阁 v3.8.8 APK** 与 **读不舍手苹果端书源集合** 合并清洗后内置到应用中，无需手动逐一导入即可开箱使用。

---

## 一、Windows 下 iOS 开发的客观限制与可行方案

1. **为什么无法直接在 Windows 上本地编译或运行模拟器**：
   - iOS 应用依赖苹果专有的 **Xcode、iOS SDK、SwiftUI / UIKit 系统框架以及代码签名工具链**，这些仅提供给 macOS。
   - 因此 **无法** 在当前 Windows 系统上直接执行 `xcodebuild` / `swift test` 或打开 iOS 模拟器运行。
2. **在 Windows 下完成改造的实用路径（推荐方案）**：
   - **代码、配置与书源治理**（✅ 已在 Windows 本地完成）：修改 Swift 源码、个性化应用信息、合并清洗书源与规则、配置 `.xcodeproj` 与 GitHub Actions 自动构建流程。
   - **云端 macOS 编译出包**（无需购买 Mac）：将本目录 `MyLegadoIOS` 推送到你的 GitHub 私有仓库，触发已配置的 [`.github/workflows/ios-build.yml`](.github/workflows/ios-build.yml)，利用 GitHub Actions 的 `macos-15` 云端构建机自动编译并输出未签名安装包 `PersonalReader-iOS.ipa`。
   - **安装到 iPhone**（在 Windows 上即可操作）：通过 Sideloadly / AltStore / 爱思助手等工具使用你的 Apple ID 签名安装 `.ipa`（若设备装有巨魔商店 TrollStore 可直接免签永久安装）。

---

## 二、已内置的定制内容与配置清单

- **应用名称与标识**：
  - 显示名称：`个人书屋`（已修改 `App/Info.plist` 与 `App/Features/Settings/AboutView.swift`）
  - Bundle ID：`com.personal.legado`（已修改 `Legado.xcodeproj/project.pbxproj`）
- **合并并实测清洗后的书源（`App/Resources/bookSources.json`）**：
  - 汇总来源：笔趣阁 v3.8.8 APK 内置源 + 读不舍手苹果版 6 份书源 JSON（`读不舍手书源.json`、`朱雀书源.json`、`读不舍手书源1000+.json` 等，原始共计 4,774 条，去重校验后 3,518 条独立有效结构书源）
  - 实时并发连通性与搜索命中测试后保留 **404 条可用书源**（其中 357 条小说文本源、24 条有声源、19 条漫画源、4 条文件源；按实时检索命中及响应速度排序）
- **内置精选书库分类（`App/Resources/extraData.json` + `Sources/LegadoCore/Explore/LocalBookstoreCatalog.swift`）**：
  - 完整保留原 APK 的 **36 个榜单与分类**（男频/女频精选、日/周/月榜、热搜榜与各类别）
  - 在 App 底部「发现」中打开，点击任意推荐书籍会自动跳转到全网搜索页匹配已清洗的可用书源
- **内置配套规则**：
  - 净化替换规则：`App/Resources/replaceRules.json`（40 条，来自 `读不舍手净化书源.json`）
  - HTTP 听书引擎：`App/Resources/httpTTS.json`（40 条，包含 37 条来自 `白虎书源.json` + 原框架 3 条）
  - TXT 目录正则：`App/Resources/txtTocRule.json`（36 条）
  - RSS 订阅源：`App/Resources/rssSources.json`（6 条）
- **首次启动自动导入**：
  - 由 `App/BundledConfigLoader.swift` 与 `App/LegadoApp.swift` 在首次启动时静默入库（通过版本号标记避免覆盖你后续手动增删的书源）。

---

## 三、通过 GitHub Actions 云端打包 `.ipa`（Windows 零 Mac 方案）

1. 在 GitHub 上新建一个 **Private（私有）仓库**（例如 `my-personal-legado-ios`）。
2. 在本地 `MyLegadoIOS` 目录执行推送（将 `<你的GitHub仓库地址>` 替换为你的真实仓库）：
   ```powershell
   cd C:\Users\duank\Documents\Gemini\WJXS\MyLegadoIOS
   git add .
   git commit -m "feat: configure Personal Reader iOS with cleaned sources and bookstore"
   git remote remove origin
   git remote add origin <你的GitHub仓库地址>
   git push -u origin main
   ```
   > 如原仓库分支名不是 `main`，可先执行 `git branch -M main` 再推送。
3. 打开 GitHub 仓库页面的 **Actions** 标签：
   - 会自动触发 `Build Personal iOS IPA` 工作流（也可点击 `Run workflow` 手动触发）。
   - 等待 macOS 构建完成后，在最下方 **Artifacts** 区域下载 `PersonalReader-iOS-IPA`，解压得到 `PersonalReader-iOS.ipa`。

---

## 四、安装到 iPhone / iPad

- **方式 A：使用 Sideloadly（Windows / 免费 Apple ID）**
  1. 用数据线连接 iPhone 到 Windows 电脑并点击“信任此电脑”。
  2. 打开 Sideloadly，拖入 `PersonalReader-iOS.ipa`，填写普通 Apple ID 签名并安装。
  3. 安装后在 iPhone 打开 **设置 -> 通用 -> VPN与设备管理**，信任你的开发者证书即可打开（免费 Apple ID 每 7 天需续签一次，开启同 Wi-Fi 后可无线自动续签）。
- **方式 B：使用 AltStore / SideStore**
  - 在 Windows 部署 AltServer 后通过同局域网自动安装和定期无线续签。
- **方式 C：TrollStore（如设备系统版本支持）**
  - 直接通过 TrollStore 安装未签名 `.ipa`，永久有效、无需 7 天续签。
- **方式 D：如果你后续换到 macOS + Xcode**
  - 直接用 Xcode 打开 `Legado.xcodeproj`，在 `Signing & Capabilities` 选择你的 Apple Developer Team，即可真机一键运行。
