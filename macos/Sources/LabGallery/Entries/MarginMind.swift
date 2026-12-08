import SwiftUI

struct MarginMind: View {
    static let entry = Entry(
        id: "margin-mind",
        title: "Margin Mind",
        summary: "整行淡蓝高亮，页边浮出批注卡，并可展开蓝色回信。",
        tags: ["journal", "card", "highlight"]
    ) {
        MarginMind()
    }

    private struct Note {
        var line: String
        var name: String
        var text: String
        var extra: String
    }

    private let notes = [
        Note(
            line: "今天的会开得很长。我说了几点，没有人接。",
            name: "第二视角",
            text: "没人接，不一定是那句话没有价值。议程可能已经往前走了。你真正想被接住的是哪一句？",
            extra: "如果只能把其中一句再讲一遍，你会选最短的那句，还是最在意的那句？"
        ),
        Note(
            line: "开始怀疑是不是不该开口，把想法留在自己这边更安全。",
            name: "假设",
            text: "“不该开口”把一次沉默写成了结论。如果这只是时机，而不是许可，下一句你会怎么起头？",
            extra: "把“不该”换成“这次没赶上”，这句话还剩下多少分量？"
        ),
        Note(
            line: "散会之后还在想那几分钟。不是生气，是空。",
            name: "身体",
            text: "你写的是空，不是怒。空往往是能量用完了。今晚要补的是解释，还是休息？",
            extra: "先离开这页十分钟，回来时如果还想写，就只写下一件最小的事。"
        ),
    ]

    @State private var current = 0
    @State private var showExtra = false
    @State private var showCompanion = false
    @State private var draft = ""
    @State private var reply = ""

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 28) { page; card }
            VStack(alignment: .leading, spacing: 20) { page; card }
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(
            LinearGradient(
                colors: [Color(red: 253 / 255, green: 253 / 255, blue: 253 / 255), Color(red: 242 / 255, green: 242 / 255, blue: 242 / 255)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TODAY")
                .font(.caption.weight(.medium))
                .tracking(1)
                .foregroundStyle(Color(red: 20 / 255, green: 20 / 255, blue: 20 / 255).opacity(0.62))

            ForEach(notes.indices, id: \.self) { index in
                Button {
                    current = index
                    showExtra = false
                    reply = ""
                    draft = ""
                } label: {
                    Text(notes[index].line)
                        .font(.system(size: 18))
                        .foregroundStyle(Color(red: 31 / 255, green: 31 / 255, blue: 31 / 255))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(index == current ? Color(red: 211 / 255, green: 222 / 255, blue: 246 / 255) : .clear, in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }

            Button(showCompanion ? "收起" : "再往下问") {
                showCompanion.toggle()
            }
            .buttonStyle(.plain)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(height: 40)
            .background(Color(red: 35 / 255, green: 35 / 255, blue: 35 / 255), in: Capsule())
            .padding(.top, 8)

            if showCompanion {
                Text("沉默被读成了否定。还有一种读法：那些话落在一个已经往前走的议程里。你要的是被接住，还是把那一点说完？")
                    .font(.system(size: 17))
                    .foregroundStyle(Color(red: 59 / 255, green: 111 / 255, blue: 217 / 255))
                    .lineSpacing(4)
            }
        }
        .padding(24)
        .frame(maxWidth: 460, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(Color.black.opacity(0.06)))
    }

    private var card: some View {
        let note = notes[current]
        return VStack(alignment: .leading, spacing: 12) {
            Text(note.name).font(.system(size: 15, weight: .bold)).foregroundStyle(Color(red: 58 / 255, green: 58 / 255, blue: 58 / 255))
            Text(note.text).font(.system(size: 15)).foregroundStyle(Color(red: 90 / 255, green: 90 / 255, blue: 90 / 255)).lineSpacing(3)
            if showExtra {
                Text(note.extra).font(.system(size: 15)).foregroundStyle(Color(red: 90 / 255, green: 90 / 255, blue: 90 / 255)).lineSpacing(3)
            }
            if !reply.isEmpty {
                Text("你 \(reply)").font(.system(size: 15))
            }
            Button(showExtra ? "收起这一条" : "再写一条") { showExtra.toggle() }
                .buttonStyle(.plain)
                .font(.system(size: 14))
                .foregroundStyle(Color(red: 90 / 255, green: 90 / 255, blue: 90 / 255))
                .frame(maxWidth: .infinity, minHeight: 36)
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color(red: 214 / 255, green: 214 / 255, blue: 214 / 255), style: StrokeStyle(lineWidth: 1, dash: [4, 3])))

            HStack(spacing: 8) {
                TextField("写一句回应", text: $draft)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(Color(red: 244 / 255, green: 244 / 255, blue: 244 / 255), in: Capsule())
                    .onSubmit(send)
                Button(action: send) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(draft.trimmingCharacters(in: .whitespaces).isEmpty ? Color(red: 90 / 255, green: 90 / 255, blue: 90 / 255) : .white)
                        .frame(width: 32, height: 32)
                        .background(draft.trimmingCharacters(in: .whitespaces).isEmpty ? Color(red: 226 / 255, green: 226 / 255, blue: 226 / 255) : Color(red: 48 / 255, green: 102 / 255, blue: 209 / 255), in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(16)
        .frame(width: 280, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.09), radius: 16, y: 6)
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Color.black.opacity(0.03)))
    }

    private func send() {
        let value = draft.trimmingCharacters(in: .whitespaces)
        guard !value.isEmpty else { return }
        reply = value
        draft = ""
    }
}

#Preview {
    MarginMind.entry.content()
}
