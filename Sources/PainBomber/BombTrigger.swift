import Foundation
import SwiftUI
import UserNotifications
import UIKit

@MainActor
final class BombTrigger: ObservableObject {
    static let shared = BombTrigger()

    @Published var isBombing: Bool = false
    @Published var countdownActive: Bool = false
    @Published var countdownSecondsRemaining: Int = 0
    @Published var currentInsult: String = ""

    private var countdownTimer: Timer?
    private var bombingTask: Task<Void, Never>?
    private var bombStartedAt: Date?

    private let pendingNotificationId = "pb.bomb.fire"

    var countdownDisplay: String {
        let m = max(0, countdownSecondsRemaining) / 60
        let s = max(0, countdownSecondsRemaining) % 60
        return String(format: "%02d:%02d", m, s)
    }

    func requestNotificationPermissionIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge, .timeSensitive])
        }
    }

    func startCountdown() {
        let minutes = Storage.shared.bombDurationMinutes
        countdownSecondsRemaining = minutes * 60
        countdownActive = true
        scheduleNotification(after: TimeInterval(countdownSecondsRemaining))

        SpeechManager.shared.beginBombingAudio()

        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.countdownSecondsRemaining -= 1
                if self.countdownSecondsRemaining <= 0 {
                    self.countdownTimer?.invalidate()
                    self.countdownActive = false
                    await self.triggerBombNow()
                }
            }
        }
    }

    func cancelCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        countdownActive = false
        countdownSecondsRemaining = 0
        if !isBombing {
            SpeechManager.shared.endBombingAudio()
        }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [pendingNotificationId])
    }

    func triggerBombNow() async {
        guard !isBombing else { return }
        cancelCountdown()

        SpeechManager.shared.beginBombingAudio()

        let insult = await generateInsult()
        currentInsult = insult
        Storage.shared.appendChat(ChatMessage(role: .ai, text: insult))

        isBombing = true
        bombStartedAt = Date()

        let summary = Storage.shared.unfinishedTodos.prefix(3).map { "・\($0.text)" }.joined(separator: "\n")
        await LiveActivityManager.shared.start(insult: insult, todoSummary: summary)

        sendInsultNotification(insult)
        triggerHapticBurst()
        startBombingLoop(firstInsult: insult)
    }

    private func startBombingLoop(firstInsult: String) {
        bombingTask?.cancel()
        bombingTask = Task { [weak self] in
            guard let self else { return }
            await SpeechManager.shared.speakAndWait(firstInsult)

            while !Task.isCancelled, await self.isBombing {
                try? await Task.sleep(nanoseconds: 600_000_000)
                if Task.isCancelled { break }
                let isStillBombing = await self.isBombing
                if !isStillBombing { break }

                let next = await self.generateInsult()
                if Task.isCancelled { break }

                await MainActor.run {
                    self.currentInsult = next
                    Storage.shared.appendChat(ChatMessage(role: .ai, text: next))
                    self.sendInsultNotification(next)
                    self.triggerHapticBurst()
                }

                let elapsed = Int(Date().timeIntervalSince(self.bombStartedAt ?? Date()))
                await LiveActivityManager.shared.update(
                    insult: next,
                    elapsedSeconds: elapsed,
                    stage: elapsed > 120 ? .escalating : .bombing
                )

                await SpeechManager.shared.speakAndWait(next)
            }
        }
    }

    func stopBomb(reason: String) async {
        isBombing = false
        bombingTask?.cancel()
        bombingTask = nil
        bombStartedAt = nil
        currentInsult = ""
        SpeechManager.shared.endBombingAudio()
        await LiveActivityManager.shared.end()
        Storage.shared.appendChat(ChatMessage(role: .system, text: "轰炸结束 (\(reason))"))
    }

    func replyToArgument(userText: String) async {
        let client = DeepSeekClient(apiKey: Storage.shared.apiKey)
        var messages: [DeepSeekClient.Message] = [
            .init(role: "system", content: DeepSeekClient.arguingSystemPrompt),
            .init(role: "system", content: buildContextDescription())
        ]
        let recent = Storage.shared.chatMessages.suffix(12)
        for m in recent where m.role != .system {
            let role = m.role == .user ? "user" : "assistant"
            messages.append(.init(role: role, content: m.text))
        }
        do {
            let reply = try await client.chat(messages: messages, temperature: 1.1, maxTokens: 200)
            currentInsult = reply
            Storage.shared.appendChat(ChatMessage(role: .ai, text: reply))
            let elapsed = Int(Date().timeIntervalSince(bombStartedAt ?? Date()))
            await LiveActivityManager.shared.update(
                insult: reply,
                elapsedSeconds: elapsed,
                stage: .escalating
            )
            sendInsultNotification(reply)
            Task { await SpeechManager.shared.speakAndWait(reply) }
            triggerHapticBurst()
        } catch {
            Storage.shared.appendChat(ChatMessage(role: .system, text: "AI 调用失败: \(error.localizedDescription)"))
        }
    }

    private func generateInsult() async -> String {
        let client = DeepSeekClient(apiKey: Storage.shared.apiKey)
        let messages: [DeepSeekClient.Message] = [
            .init(role: "system", content: DeepSeekClient.insultSystemPrompt),
            .init(role: "user", content: buildContextDescription() + "\n\n现在生成一句辱骂，逼我立刻关掉抖音去做未完成的待办。")
        ]
        do {
            return try await client.chat(messages: messages, temperature: 1.2, maxTokens: 200)
        } catch {
            let todo = Storage.shared.unfinishedTodos.first?.text ?? "今天该做的事"
            let sore = Storage.shared.sorePoints.randomElement()?.text ?? "你以为你还有时间"
            return "「\(todo)」还没做你还在这刷？\(sore)！"
        }
    }

    private func buildContextDescription() -> String {
        let todos = Storage.shared.unfinishedTodos.prefix(5).map { "- \($0.text)" }.joined(separator: "\n")
        let sores = Storage.shared.sorePoints.map { "- \($0.text)" }.joined(separator: "\n")
        return """
        我的未完成待办：
        \(todos.isEmpty ? "(无)" : todos)

        我承认的痛点/软肋：
        \(sores.isEmpty ? "(无)" : sores)
        """
    }

    private func triggerHapticBurst() {
        let gen = UINotificationFeedbackGenerator()
        gen.prepare()
        gen.notificationOccurred(.warning)
        Task {
            for _ in 0..<4 {
                try? await Task.sleep(nanoseconds: 220_000_000)
                gen.notificationOccurred(.error)
            }
        }
    }

    private func sendInsultNotification(_ text: String) {
        let content = UNMutableNotificationContent()
        content.title = "AI 痛处轰炸"
        content.body = text
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        let id = "pb.bomb.insult.\(UUID().uuidString)"
        let req = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req) { err in
            if let err { print("[Notification] insult failed:", err) }
        }
    }

    private func scheduleNotification(after seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "时间到了"
        content.subtitle = "痛处轰炸机"
        content.body = "你已经刷了 \(Storage.shared.bombDurationMinutes) 分钟。点开挨骂。"
        content.sound = .defaultCritical
        content.interruptionLevel = .timeSensitive
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(seconds, 1), repeats: false)
        let req = UNNotificationRequest(identifier: pendingNotificationId, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req) { err in
            if let err { print("[Notification] schedule failed:", err) }
        }
    }
}
