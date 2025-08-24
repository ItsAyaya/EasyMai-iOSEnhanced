# EasyMai iOS (SwiftUI, iOS15+)

本目录包含 SwiftUI 原生重构骨架。需在 Xcode 中创建真正的 `.xcodeproj`，并添加以下能力：

## 功能概览
- 登录 / 基础曲目搜索（示例）
- APIClient + 模型 + 缓存骨架
- Siri 快捷方式搜索意图捐献（需在 Intents 文件中定义 `SearchSongIntent`）

## 快速开始
1. 用 Xcode 15+ 创建 iOS App 工程，将本目录内容拷入或直接作为现有工程源文件。
2. 添加 Intents Definition 文件：File > New > File > SiriKit Intent Definition
   - 创建 `SearchSongIntent`，添加 `query (String, required)` 参数
   - 勾选 App & Intents Extension 目标
3. 创建 Intents Extension 目标（若需要后台处理）
4. 在主 Target `Signing & Capabilities` 添加：
   - Siri
   - Background Modes (勾选 Siri 若需要)
5. Info.plist 添加 `NSSiriUsageDescription` 描述。

## Siri 使用
```swift
// 例如在设置页面按钮
env.siriShortcutManager.donateSearchIntent(exampleKeyword: "SONG")
```
然后用户可在 “设置 > Siri 与搜索” 或直接对 Siri 说：
“查找舞萌歌曲 初音” (若配置触发短语)

## 下一步建议
- 完整移植 rating / b50 / 统计逻辑
- 网络层支持 Cookie 提取 (URLSessionTaskDelegate)
- 本地磁盘缓存 JSON
- 错误统一处理 (Toast Overlay)
- Unit Tests (AuthService / MusicService)

## 目录说明
见提交内文件注释。
