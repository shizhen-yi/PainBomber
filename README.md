# PainBomber

<p align="center">
  <img src="Sources/PainBomber/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="PainBomber 图标" width="128">
</p>

> 痛点攻击助手：一个伪装成聊天框的 iOS 自我监督工具。先把待办和自己的“痛点”录进去，再启动倒计时；超时后用通知、震动、Live Activity / 灵动岛和 AI 文案把你拉回正事。

## 它能做什么

- **聊天式待办**：像发消息一样记录“写周报”“复习论文”等待办。
- **痛点管理**：维护会刺激自己行动的提醒素材。
- **倒计时轰炸**：到点后触发通知、震动和轰炸状态。
- **灵动岛 / 锁屏卡片**：用 Live Activity 展示提醒文案和未完成待办。
- **AI 文案**：通过 DeepSeek Chat Completions 生成个性化提醒。
- **本地存储**：待办、痛点、聊天记录和 API Key 保存在本机。
- **App Intents**：支持通过系统快捷方式启动/停止。

## 使用流程

```mermaid
flowchart TD
    Start([打开 PainBomber]) --> Todo["聊天式录入待办"]
    Start --> Pain["录入痛点素材"]
    Todo --> Timer["启动倒计时"]
    Pain --> Timer
    Timer --> Leave["切到其他 App"]
    Leave --> Fire{"时间到了"}
    Fire --> Notify["通知 + 震动"]
    Fire --> Live["灵动岛 / 锁屏 Live Activity"]
    Fire --> AI["DeepSeek 生成提醒文案"]
    Notify --> Back["回到 App"]
    Live --> Back
    AI --> Back
    Back --> Stop["按“我去干活了”停止"]
```

## 快速开始

### 1. 打开 Xcode 项目

```bash
open PainBomber.xcodeproj
```

### 2. 配置签名

在 Xcode 中分别配置两个 target：

1. 选择 `PainBomber` target。
2. 进入 `Signing & Capabilities`。
3. 选择自己的 Team。
4. 将 Bundle Identifier 改成唯一值，例如 `com.yourname.painbomber`。
5. 对 `PainBomberWidget` target 做同样设置，Bundle Identifier 保持为主 App 后面加 `.widget`。

### 3. 运行到真机或 simulator

选择设备后按 `Cmd + R`。

如果你修改了 `project.yml`，用 XcodeGen 重新生成工程：

```bash
xcodegen generate
```

## DeepSeek API Key

App 内设置页会要求填写 DeepSeek API Key。代码中没有内置 Key，开源仓库也不应该提交任何真实 Key。

获取方式：

1. 去 `https://platform.deepseek.com` 注册。
2. 创建 API Key。
3. 打开 PainBomber 设置页。
4. 粘贴 Key 并保存。

## 技术栈

- SwiftUI
- ActivityKit / WidgetKit
- AppIntents
- UserNotifications
- AVFoundation
- DeepSeek API
- XcodeGen

## 文件结构

```text
PainBomber/
├── project.yml
├── PainBomber.xcodeproj
├── Sources/
│   ├── Shared/                  # 主 App 和 Widget 共享模型
│   ├── PainBomber/              # 主 App
│   └── PainBomberWidget/        # Live Activity / Widget Extension
├── LICENSE
└── README.md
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

## License

MIT License.
