import Foundation
import ActivityKit

@MainActor
final class LiveActivityManager {
    static let shared = LiveActivityManager()

    private var activity: Activity<BombAttributes>?
    private var currentTodoSummary: String = ""

    func start(insult: String, todoSummary: String) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("[LiveActivity] disabled in system settings")
            return
        }

        currentTodoSummary = todoSummary
        let attrs = BombAttributes(startedAt: Date())
        let state = BombAttributes.State(
            insult: insult,
            todoSummary: todoSummary,
            elapsedSeconds: 0,
            stage: .bombing
        )

        do {
            if #available(iOS 16.2, *) {
                activity = try Activity<BombAttributes>.request(
                    attributes: attrs,
                    content: .init(state: state, staleDate: Date().addingTimeInterval(60 * 60))
                )
            } else {
                activity = try Activity<BombAttributes>.request(
                    attributes: attrs,
                    contentState: state
                )
            }
        } catch {
            print("[LiveActivity] start failed:", error)
        }
    }

    func update(insult: String, elapsedSeconds: Int, stage: BombAttributes.State.Stage) async {
        guard let activity else { return }
        let state = BombAttributes.State(
            insult: insult,
            todoSummary: currentTodoSummary,
            elapsedSeconds: elapsedSeconds,
            stage: stage
        )
        if #available(iOS 16.2, *) {
            await activity.update(.init(state: state, staleDate: Date().addingTimeInterval(60 * 60)))
        } else {
            await activity.update(using: state)
        }
    }

    func end() async {
        guard let activity else { return }
        if #available(iOS 16.2, *) {
            await activity.end(dismissalPolicy: .immediate)
        } else {
            await activity.end(dismissalPolicy: .immediate)
        }
        self.activity = nil
    }

    func cleanupOrphaned() async {
        for act in Activity<BombAttributes>.activities {
            if #available(iOS 16.2, *) {
                await act.end(nil, dismissalPolicy: .immediate)
            } else {
                await act.end(dismissalPolicy: .immediate)
            }
        }
        self.activity = nil
    }
}
