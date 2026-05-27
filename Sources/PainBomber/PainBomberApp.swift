import SwiftUI
import UserNotifications
import UIKit

@main
struct PainBomberApp: App {
    @StateObject private var storage = Storage.shared
    @StateObject private var trigger = BombTrigger.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(storage)
                .environmentObject(trigger)
                .preferredColorScheme(.dark)
                .task {
                    UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
                    await trigger.requestNotificationPermissionIfNeeded()
                    if !trigger.isBombing {
                        await LiveActivityManager.shared.cleanupOrphaned()
                    }
                    NotificationCenter.default.addObserver(
                        forName: UIApplication.willTerminateNotification,
                        object: nil,
                        queue: .main
                    ) { _ in
                        Task { @MainActor in
                            await LiveActivityManager.shared.cleanupOrphaned()
                        }
                    }
                }
                .onOpenURL { url in
                    handleURL(url)
                }
        }
    }

    private func handleURL(_ url: URL) {
        guard url.scheme == "painbomber" else { return }
        let action = url.host ?? ""
        switch action {
        case "start":
            if !trigger.countdownActive && !trigger.isBombing {
                trigger.startCountdown()
            }
        case "bomb":
            Task { await trigger.triggerBombNow() }
        case "stop":
            Task { await trigger.stopBomb(reason: "url_scheme") }
        default:
            break
        }
    }
}
