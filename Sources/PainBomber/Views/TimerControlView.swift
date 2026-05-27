import SwiftUI

struct TimerControlView: View {
    @EnvironmentObject var storage: Storage
    @EnvironmentObject var trigger: BombTrigger

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    explanationCard

                    if trigger.countdownActive {
                        countdownCard
                    } else if trigger.isBombing {
                        bombingCard
                    } else {
                        idleCard
                    }

                    debugSection
                }
                .padding()
            }
            .navigationTitle("刷抖音")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var explanationCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("为什么是按钮", systemImage: "info.circle")
                .font(.subheadline.bold())
            Text("iOS 不允许第三方 App 监测抖音是否在前台。所以这里改成：你即将去刷之前，按下按钮启动倒计时。\(storage.bombDurationMinutes) 分钟后我会假定你还在刷，开始轰炸。\n\n等以后你公司主体能申请到 Apple Family Controls 特权，再换成自动监测。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var idleCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "play.tv.fill")
                .font(.system(size: 64))
                .foregroundStyle(.red)

            Text("我现在去刷抖音")
                .font(.title2.bold())

            Text("启动后 \(storage.bombDurationMinutes) 分钟开始轰炸")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button {
                trigger.startCountdown()
            } label: {
                Text("启动倒计时")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
            }
            .disabled(storage.unfinishedTodos.isEmpty || storage.apiKey.isEmpty)

            if storage.unfinishedTodos.isEmpty {
                Text("先去「聊天」加几条待办，否则没东西骂你")
                    .font(.caption)
                    .foregroundStyle(.orange)
            } else if storage.apiKey.isEmpty {
                Text("先去「设置」配 DeepSeek API Key")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var countdownCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "timer")
                .font(.system(size: 48))
                .foregroundStyle(.orange)
            Text("倒计时进行中")
                .font(.headline)
            Text(trigger.countdownDisplay)
                .font(.system(size: 56, weight: .bold, design: .monospaced))
                .foregroundStyle(.red)
            Text("现在你应该已经打开了抖音。等这个数走完，开始轰炸。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("我提前停下来了，取消轰炸") {
                trigger.cancelCountdown()
            }
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var bombingCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.system(size: 48))
                .foregroundStyle(.red)
            Text("正在轰炸中")
                .font(.headline)
            Text("去「聊天」tab 查看 AI 骂你的内容，或者跟它顶嘴。")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button {
                Task { await trigger.stopBomb(reason: "user_stopped_from_timer") }
            } label: {
                Text("结束轰炸，我去干活了")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.green, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private var debugSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("调试")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            Button {
                Task { await trigger.triggerBombNow() }
            } label: {
                Label("立即触发轰炸（跳过倒计时）", systemImage: "bolt.fill")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.purple.opacity(0.2), in: RoundedRectangle(cornerRadius: 10))
                    .foregroundStyle(.purple)
            }
            .disabled(storage.apiKey.isEmpty || trigger.isBombing)
        }
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
