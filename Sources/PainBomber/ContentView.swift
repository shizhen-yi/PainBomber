import SwiftUI

struct ContentView: View {
    @EnvironmentObject var storage: Storage
    @EnvironmentObject var trigger: BombTrigger
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                ChatView()
                    .tabItem { Label("聊天", systemImage: "bubble.left.and.bubble.right.fill") }
                    .tag(0)

                SorePointsView()
                    .tabItem { Label("软肋", systemImage: "heart.slash.fill") }
                    .tag(1)

                TimerControlView()
                    .tabItem { Label("刷抖音", systemImage: "play.rectangle.fill") }
                    .tag(2)

                SettingsView()
                    .tabItem { Label("设置", systemImage: "gearshape.fill") }
                    .tag(3)
            }
            .tint(.red)

            if trigger.isBombing {
                BombOverlay()
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(100)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: trigger.isBombing)
    }
}

struct SettingsView: View {
    @EnvironmentObject var storage: Storage
    @State private var keyInput = ""
    @State private var durationInput = "10"
    @State private var saved = false

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("DeepSeek API Key"), footer: Text("不上传任何地方，仅本机存储。去 platform.deepseek.com 注册免费获取。")) {
                    SecureField("sk-xxxxxxxxxxxx", text: $keyInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button {
                        storage.setApiKey(keyInput.trimmingCharacters(in: .whitespacesAndNewlines))
                        saved = true
                        Task { try? await Task.sleep(nanoseconds: 1_500_000_000); saved = false }
                    } label: {
                        Text(saved ? "已保存 ✓" : "保存 Key")
                    }
                    .disabled(keyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if !storage.apiKey.isEmpty {
                        Text("当前 Key: \(storage.apiKey.prefix(8))…\(storage.apiKey.suffix(4))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section(header: Text("轰炸触发倒计时（分钟）"), footer: Text("到点后开始狂轰滥炸。建议正常用 10 分钟，调试时可以设 1 分钟。")) {
                    TextField("10", text: $durationInput)
                        .keyboardType(.numberPad)
                    Button("保存倒计时") {
                        if let n = Int(durationInput.trimmingCharacters(in: .whitespaces)) {
                            storage.setBombDuration(n)
                        }
                    }
                }

                Section(header: Text("危险区")) {
                    Button("清空所有待办", role: .destructive) {
                        for t in storage.todos { storage.deleteTodo(t.id) }
                    }
                    Button("清空对话记录", role: .destructive) {
                        storage.clearChat()
                    }
                }
            }
            .navigationTitle("设置")
            .onAppear {
                keyInput = storage.apiKey
                durationInput = "\(storage.bombDurationMinutes)"
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(Storage.shared)
        .environmentObject(BombTrigger.shared)
}
