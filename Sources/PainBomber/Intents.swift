import AppIntents
import Foundation

struct StartCountdownIntent: AppIntent {
    static var title: LocalizedStringResource = "开始倒计时"
    static var description = IntentDescription("启动痛处轰炸机的倒计时，不打开 App 界面")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            let trigger = BombTrigger.shared
            if !trigger.countdownActive && !trigger.isBombing {
                trigger.startCountdown()
            }
        }
        return .result()
    }
}

struct TriggerBombIntent: AppIntent {
    static var title: LocalizedStringResource = "立即轰炸"
    static var description = IntentDescription("立刻触发 AI 痛处轰炸，跳过倒计时")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        await BombTrigger.shared.triggerBombNow()
        return .result()
    }
}

struct StopBombIntent: AppIntent {
    static var title: LocalizedStringResource = "结束轰炸"
    static var description = IntentDescription("停止当前的轰炸或倒计时")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult {
        await BombTrigger.shared.stopBomb(reason: "app_intent")
        await MainActor.run {
            BombTrigger.shared.cancelCountdown()
        }
        return .result()
    }
}

struct PainBomberShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartCountdownIntent(),
            phrases: [
                "用 \(.applicationName) 开始倒计时",
                "\(.applicationName) 开始倒计时",
                "启动 \(.applicationName) 倒计时"
            ],
            shortTitle: "开始倒计时",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: TriggerBombIntent(),
            phrases: [
                "用 \(.applicationName) 立即轰炸",
                "\(.applicationName) 立即轰炸"
            ],
            shortTitle: "立即轰炸",
            systemImageName: "flame.fill"
        )
        AppShortcut(
            intent: StopBombIntent(),
            phrases: [
                "停止 \(.applicationName)",
                "\(.applicationName) 停止"
            ],
            shortTitle: "结束轰炸",
            systemImageName: "stop.fill"
        )
    }
}
