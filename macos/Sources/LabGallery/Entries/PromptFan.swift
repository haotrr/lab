import SwiftUI

struct PromptFan: View {
    static let entry = Entry(
        id: "prompt-fan",
        title: "Prompt Fan",
        summary: "三张提示卡扇开，点击正面翻到问题。",
        tags: ["card", "motion", "3d"]
    ) {
        PromptFan()
    }

    private struct Prompt {
        var title: String
        var body: String
    }

    private let prompts = [
        Prompt(title: "Name the assumption", body: "Which part of this are you treating as a fact, when it is only the way you usually explain it?"),
        Prompt(title: "Shrink the scope", body: "What would a useful version of this look like if it had to fit in one afternoon?"),
        Prompt(title: "Keep one thread", body: "If you could continue only one sentence from this page tomorrow, which one would you keep?"),
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var order = 0
    @State private var flipped = false

    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                layer(depth: 2)
                layer(depth: 1)
                layer(depth: 0)
            }
            .frame(width: 420, height: 300)

            Button("下一张") {
                order += 1
                flipped = false
            }
            .buttonStyle(.plain)
            .font(.custom("Avenir Next", size: 16))
            .padding(.horizontal, 18)
            .frame(height: 44)
            .background(Color.white, in: Capsule())
            .overlay(Capsule().strokeBorder(Color(red: 217 / 255, green: 217 / 255, blue: 217 / 255)))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [Color(red: 253 / 255, green: 253 / 255, blue: 253 / 255), Color(red: 242 / 255, green: 242 / 255, blue: 242 / 255)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .animation(reduceMotion ? nil : .timingCurve(0.77, 0, 0.175, 1, duration: 0.7), value: flipped)
    }

    private func prompt(at depth: Int) -> Prompt {
        prompts[(order + depth) % prompts.count]
    }

    private func layer(depth: Int) -> some View {
        let prompt = prompt(at: depth)
        let angle = depth == 0 && flipped ? 180.0 : 0
        return ZStack {
            face(title: prompt.title, body: nil)
                .opacity(depth == 0 && flipped ? 0 : 1)
            face(title: nil, body: prompt.body)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(depth == 0 && flipped ? 1 : 0)
        }
        .frame(width: 280, height: 210)
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
        .rotationEffect(.degrees(depth == 1 ? 5 : depth == 2 ? 10 : 0))
        .offset(x: CGFloat(depth) * 22, y: CGFloat(depth) * -16)
        .onTapGesture {
            guard depth == 0 else { return }
            flipped.toggle()
        }
    }

    private func face(title: String?, body: String?) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white)
                .shadow(color: .black.opacity(0.22), radius: 22, y: 18)
            if let title {
                Text(title)
                    .font(.custom("Avenir Next", size: 26))
                    .foregroundStyle(Color(red: 31 / 255, green: 31 / 255, blue: 31 / 255))
                    .padding(22)
            }
            if let body {
                Text(body)
                    .font(.custom("Avenir Next", size: 16))
                    .foregroundStyle(Color(red: 103 / 255, green: 109 / 255, blue: 116 / 255))
                    .padding(22)
            }
        }
    }
}

#Preview {
    PromptFan.entry.content()
}
