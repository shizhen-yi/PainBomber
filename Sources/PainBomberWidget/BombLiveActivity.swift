import ActivityKit
import WidgetKit
import SwiftUI

struct BombLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BombAttributes.self) { context in
            BombLockScreenView(state: context.state)
                .activityBackgroundTint(Color.black)
                .activitySystemActionForegroundColor(Color.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Image(systemName: "flame.fill")
                            .font(.title)
                            .foregroundStyle(.red)
                        Text("AI 轰炸")
                            .font(.caption2.bold())
                            .foregroundStyle(.red)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(elapsedString(context.state.elapsedSeconds))
                            .font(.title3.bold().monospacedDigit())
                            .foregroundStyle(.orange)
                        Text(stageLabel(context.state.stage))
                            .font(.caption2.bold())
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(context.state.insult)
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                            .lineLimit(5)
                            .minimumScaleFactor(0.7)

                        if !context.state.todoSummary.isEmpty {
                            Text(context.state.todoSummary)
                                .font(.caption.bold())
                                .foregroundStyle(.orange.opacity(0.9))
                                .lineLimit(3)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.red)
                    .font(.body)
            } compactTrailing: {
                Text(shortInsult(context.state.insult))
                    .font(.caption.bold())
                    .foregroundStyle(.red)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: 100)
            } minimal: {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.red)
            }
            .keylineTint(.red)
        }
    }

    private func elapsedString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func shortInsult(_ s: String) -> String {
        let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 6 { return trimmed }
        return String(trimmed.prefix(6)) + "…"
    }

    private func stageLabel(_ stage: BombAttributes.State.Stage) -> String {
        switch stage {
        case .warming: return "倒计时"
        case .bombing: return "轰炸中"
        case .escalating: return "升级中"
        }
    }
}

struct BombLockScreenView: View {
    let state: BombAttributes.State

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.red)
                    .font(.title2)
                Text("AI 痛处轰炸机")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                Text(stageLabel)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(stageColor.opacity(0.3), in: Capsule())
                    .foregroundStyle(stageColor)
            }

            Text(state.insult)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(6)
                .minimumScaleFactor(0.75)
                .fixedSize(horizontal: false, vertical: true)

            if !state.todoSummary.isEmpty {
                Divider().background(Color.white.opacity(0.2))
                Text("未完成：")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.5))
                Text(state.todoSummary)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.red.opacity(0.5), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private var stageLabel: String {
        switch state.stage {
        case .warming: return "倒计时"
        case .bombing: return "轰炸中"
        case .escalating: return "升级中"
        }
    }

    private var stageColor: Color {
        switch state.stage {
        case .warming: return .orange
        case .bombing: return .red
        case .escalating: return .pink
        }
    }
}
