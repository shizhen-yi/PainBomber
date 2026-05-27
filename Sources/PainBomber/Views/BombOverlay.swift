import SwiftUI

struct BombOverlay: View {
    @EnvironmentObject var trigger: BombTrigger

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.white)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text("AI 痛处轰炸机")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.85))
                    Text(trigger.currentInsult.isEmpty ? "正在生成辱骂..." : trigger.currentInsult)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(LinearGradient(colors: [.red, .pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))

            Spacer(minLength: 0)
        }
        .allowsHitTesting(false)
    }
}
