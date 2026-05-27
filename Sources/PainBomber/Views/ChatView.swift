import SwiftUI

struct ChatView: View {
    @EnvironmentObject var storage: Storage
    @EnvironmentObject var trigger: BombTrigger
    @State private var input = ""
    @State private var sending = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if trigger.isBombing {
                    bombingBanner
                }

                messageList

                inputBar
            }
            .navigationTitle(trigger.isBombing ? "对骂模式" : "聊天")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(.systemGroupedBackground))
        }
    }

    private var bombingBanner: some View {
        HStack {
            Image(systemName: "flame.fill")
                .foregroundStyle(.white)
            Text("正在轰炸 — 你的话会被 AI 回怼")
                .font(.subheadline.bold())
                .foregroundStyle(.white)
            Spacer()
            Button {
                Task { await trigger.stopBomb(reason: "user_dismissed") }
            } label: {
                Text("我去干活了")
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.25), in: Capsule())
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing))
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    if storage.chatMessages.isEmpty {
                        emptyHint
                    } else {
                        ForEach(storage.chatMessages) { msg in
                            MessageBubble(message: msg)
                                .id(msg.id)
                        }
                    }
                    if sending {
                        HStack {
                            ProgressView().controlSize(.small)
                            Text("AI 正在编排辱骂…").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 12)
            }
            .onChange(of: storage.chatMessages.count) { _, _ in
                if let last = storage.chatMessages.last {
                    withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                }
            }
            .onAppear {
                if let last = storage.chatMessages.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private var emptyHint: some View {
        VStack(spacing: 8) {
            Image(systemName: "text.bubble")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("把今天要做的事像发微信一样发过来")
                .font(.headline)
            Text("普通模式下我不会回你，但每条都会被记成待办。\n被轰炸的时候，再来跟我对骂。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
        .padding(.horizontal, 40)
    }

    private var inputBar: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField(trigger.isBombing ? "顶嘴试试？" : "今天要做什么…", text: $input, axis: .vertical)
                .lineLimit(1...5)
                .padding(10)
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 18))
                .focused($focused)
                .submitLabel(.send)

            Button {
                Task { await send() }
            } label: {
                Image(systemName: trigger.isBombing ? "paperplane.circle.fill" : "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(input.trimmingCharacters(in: .whitespaces).isEmpty ? .gray : (trigger.isBombing ? .red : .accentColor))
            }
            .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty || sending)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(.systemGroupedBackground))
    }

    private func send() async {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        input = ""

        let userMsg = ChatMessage(role: .user, text: text)
        storage.appendChat(userMsg)

        if trigger.isBombing {
            sending = true
            defer { sending = false }
            await trigger.replyToArgument(userText: text)
        } else {
            storage.addTodo(text)
            let ack = ChatMessage(role: .system, text: "已记为待办")
            try? await Task.sleep(nanoseconds: 200_000_000)
            storage.appendChat(ack)
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .top) {
            switch message.role {
            case .user:
                Spacer(minLength: 60)
                bubble(bg: Color.accentColor, fg: .white, alignment: .trailing)
            case .ai:
                bubble(bg: Color.red.opacity(0.18), fg: .primary, alignment: .leading, border: Color.red.opacity(0.4))
                Spacer(minLength: 40)
            case .system:
                Spacer()
                Text(message.text)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(.systemBackground).opacity(0.7), in: Capsule())
                Spacer()
            }
        }
        .padding(.horizontal, 12)
    }

    private func bubble(bg: Color, fg: Color, alignment: HorizontalAlignment, border: Color? = nil) -> some View {
        VStack(alignment: alignment, spacing: 4) {
            Text(message.text)
                .foregroundStyle(fg)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(bg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(border ?? .clear, lineWidth: border == nil ? 0 : 1)
                )
            Text(message.createdAt, style: .time)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
        }
    }
}
