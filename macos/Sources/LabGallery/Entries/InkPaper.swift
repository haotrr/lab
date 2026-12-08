import SwiftUI

struct InkPaper: View {
    static let entry = Entry(
        id: "ink-paper",
        title: "Ink Paper",
        summary: "浅灰纸面、幽灵渐变标题、胶囊按钮与磨砂悬浮按钮。",
        tags: ["type", "button", "gradient"]
    ) {
        InkPaper()
    }

    private let lines = ["that answers back", "that keeps the thread", "that asks one thing"]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var dark = false

    var body: some View {
        let ink = dark ? Color.white : Color(red: 20 / 255, green: 20 / 255, blue: 20 / 255)
        let muted = ink.opacity(0.62)

        VStack(spacing: 28) {
            Picker("底色", selection: $dark) {
                Text("纸面").tag(false)
                Text("暗底").tag(true)
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 180)
            .frame(maxWidth: .infinity, alignment: .trailing)

            VStack(spacing: 18) {
                Text("JOURNAL")
                    .font(.custom("Avenir Next", size: 12).weight(.medium))
                    .tracking(1.2)
                    .foregroundStyle(muted)

                VStack(spacing: 2) {
                    Text("A quiet page")
                        .font(.custom("Avenir Next", size: 56))
                        .foregroundStyle(ghost)
                    Text(lines[index])
                        .font(.custom("Avenir Next", size: 56))
                        .foregroundStyle(ink)
                        .id(index)
                        .transition(
                            reduceMotion
                                ? .identity
                                : .asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal: .move(edge: .top).combined(with: .opacity)
                                )
                        )
                        .frame(height: 64, alignment: .top)
                        .clipped()
                }
                .multilineTextAlignment(.center)

                Text("Write the thought down. A second voice can mark one line, ask one question, and leave the rest of the page alone.")
                    .font(.custom("Avenir Next", size: 18))
                    .foregroundStyle(muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 460)

                HStack(spacing: 10) {
                    Text("Start writing")
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(dark ? Color.white : Color(red: 20 / 255, green: 20 / 255, blue: 20 / 255), in: Capsule())
                        .foregroundStyle(dark ? Color(red: 20 / 255, green: 20 / 255, blue: 20 / 255) : Color.white)

                    Button("Next line") { advance() }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .foregroundStyle(ink)
                        .background {
                            Capsule().strokeBorder(dark ? Color.white.opacity(0.28) : Color(red: 217 / 255, green: 217 / 255, blue: 217 / 255), lineWidth: 1)
                        }
                }
                .font(.custom("Avenir Next", size: 16))

                HStack(spacing: 8) {
                    Text("7 day streak")
                        .padding(.horizontal, 12)
                        .frame(height: 28)
                        .background(Color(red: 238 / 255, green: 244 / 255, blue: 254 / 255), in: Capsule())
                        .foregroundStyle(Color(red: 48 / 255, green: 84 / 255, blue: 189 / 255))
                    Text("Insights unlocked")
                        .padding(.horizontal, 12)
                        .frame(height: 28)
                        .background(Color(red: 48 / 255, green: 102 / 255, blue: 209 / 255), in: Capsule())
                        .foregroundStyle(.white)
                }
                .font(.custom("Avenir Next", size: 13))
            }

            Text("Try the page")
                .font(.custom("Avenir Next", size: 18))
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .frame(height: 48)
                .background(Color.black, in: Capsule())
                .padding(10)
                .background(.regularMaterial, in: Capsule())
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: dark
                    ? [Color(red: 22 / 255, green: 22 / 255, blue: 22 / 255), .black]
                    : [Color(red: 253 / 255, green: 253 / 255, blue: 253 / 255), Color(red: 242 / 255, green: 242 / 255, blue: 242 / 255)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .animation(reduceMotion ? nil : .timingCurve(0.77, 0, 0.175, 1, duration: 0.64), value: index)
        .task(id: reduceMotion) {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(2.8)) } catch { break }
                advance()
            }
        }
    }

    private var ghost: LinearGradient {
        LinearGradient(
            colors: dark
                ? [Color(red: 214 / 255, green: 228 / 255, blue: 1), Color(red: 135 / 255, green: 160 / 255, blue: 1)]
                : [Color(red: 228 / 255, green: 228 / 255, blue: 228 / 255), Color(red: 207 / 255, green: 207 / 255, blue: 207 / 255)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func advance() {
        index = (index + 1) % lines.count
    }
}

#Preview {
    InkPaper.entry.content()
}
