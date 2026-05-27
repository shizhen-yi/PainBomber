# PainBomber

痛点攻击助手：一个伪装成聊天框的 iOS 自我监督工具。用户把待办事项和自己的“痛点”录入应用后，可以启动倒计时；超时后应用会通过通知、震动、Live Activity / 灵动岛和 AI 文案提醒用户回到正事上。

> 这是一个个人实验项目，重点验证 SwiftUI、ActivityKit、Widget Extension、App Intents、本地存储和 DeepSeek API 的组合玩法。

## 功能

- 聊天式待办录入：像发消息一样记录待办。
- 痛点管理：维护会刺激自己行动的提醒素材。
- 倒计时触发：到点后触发通知、震动和轰炸状态。
- Live Activity / 灵动岛：显示当前提醒文案和未完成待办。
- AI 文案：通过 DeepSeek Chat Completions 生成个性化提醒。
- 本地存储：待办、痛点、聊天记录和 API Key 保存在本机。
- App Intents：支持通过系统快捷方式启动/停止。

## 技术栈

- SwiftUI
- ActivityKit / WidgetKit
- AppIntents
- UserNotifications
- AVFoundation
- DeepSeek API
- XcodeGen

## 环境要求

- Xcode 16 或更新版本
- iOS 17 或更新版本
- 如需体验灵动岛：iPhone 14 Pro 或更新的 Pro 机型
- DeepSeek API Key，可在 `https://platform.deepseek.com` 获取

## 运行

如果你只想直接打开项目：

```bash
open PainBomber.xcodeproj
```

如果你修改了 `project.yml`，用 XcodeGen 重新生成工程：

```bash
xcodegen generate
```

然后在 Xcode 中完成签名配置：

1. 选择 `PainBomber` target。
2. 在 `Signing & Capabilities` 中选择自己的 Team。
3. 将 Bundle Identifier 改成唯一值，例如 `com.yourname.painbomber`。
4. 对 `PainBomberWidget` target 做同样设置，并保持后缀为 `.widget`。

Widget 的 Bundle Identifier 应该是主 App Bundle Identifier 后面加 `.widget`。

## DeepSeek API Key

App 内设置页会要求填写 DeepSeek API Key。代码中没有内置 Key，开源仓库也不应该提交任何真实 Key。

## 项目结构

```text
PainBomber/
├── project.yml
├── PainBomber.xcodeproj
├── README.md
└── Sources/
    ├── Shared/
    │   ├── BombAttributes.swift
    │   └── Models.swift
    ├── PainBomber/
    │   ├── PainBomberApp.swift
    │   ├── ContentView.swift
    │   ├── Storage.swift
    │   ├── DeepSeekClient.swift
    │   ├── BombTrigger.swift
    │   ├── LiveActivityManager.swift
    │   ├── SpeechManager.swift
    │   ├── Intents.swift
    │   └── Views/
    └── PainBomberWidget/
        ├── PainBomberWidget.swift
        └── BombLiveActivity.swift
```

## 已知限制

- 不会真正检测抖音或其他 App 是否在前台。
- Live Activity 在 App 完全未运行时无法持续生成新 AI 文案。
- 真机运行需要开发者自己配置签名和 Bundle Identifier。
- AI 文案风格偏激，公开使用前建议根据自己的场景调整 prompt。

## 验证

本项目已通过 simulator build：

```bash
xcodebuild -project PainBomber.xcodeproj \
  -scheme PainBomber \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' \
  CODE_SIGNING_ALLOWED=NO \
  build
```
