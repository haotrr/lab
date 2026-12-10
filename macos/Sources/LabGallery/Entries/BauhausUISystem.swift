import SwiftUI

struct BauhausUISystem: View {
    static let entry = Entry(
        id: "bauhaus-ui-system",
        title: "Bauhaus UI System",
        summary: "从包豪斯几何图元延展的纯平制图 UI 规范：四色 Token、出头角标卡片、Identicon 与空状态。",
        tags: ["design-system", "card", "button", "bauhaus"]
    ) {
        BauhausUISystem()
    }

    private enum EmptyKind: String, CaseIterable {
        case sync = "等待同步"
        case canvas = "空白画布"
        case search = "无匹配结果"

        var motif: Int {
            switch self {
            case .sync: return 7
            case .canvas: return 0
            case .search: return 4
            }
        }

        var colors: [Int] {
            switch self {
            case .sync: return [2, 3, 1]
            case .canvas: return [0, 3, 2]
            case .search: return [1, 0, 2]
            }
        }

        var desc: String {
            switch self {
            case .sync: return "当前工作区尚未连接远端节点，建立连接后将自动同步。"
            case .canvas: return "以十字准星为起点创建模块，所有元素自动吸附至 8pt 网格。"
            case .search: return "尝试缩短关键词，或切换筛选色标查看全部记录。"
            }
        }
    }

    @Environment(\.colorScheme) private var systemScheme
    @State private var darkSurface = false
    @State private var initializedScheme = false
    @State private var activeStep = 2
    @State private var identText = "haotrr/lab"
    @State private var emptyKind: EmptyKind = .sync

    var body: some View {
        let palette = BauhausPalette(dark: darkSurface)
        let cardBg = darkSurface
            ? Color(red: 28 / 255, green: 28 / 255, blue: 30 / 255)
            : Color.white
        let hairline = palette.ink.opacity(0.16)

        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                // Header
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text("DRAFTING MODERNISM · SPEC 01")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(palette.ink.opacity(0.6))
                            HStack(spacing: 4) {
                                ForEach(Array(palette.colors.enumerated()), id: \.offset) { _, c in
                                    Circle().fill(c).frame(width: 6, height: 6)
                                }
                            }
                        }
                        Text("包豪斯制图 UI 规范")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(palette.ink)
                    }
                    Spacer()
                    Picker("底色", selection: $darkSurface) {
                        Text("纸面").tag(false)
                        Text("暗底").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(width: 120)
                }
                .padding(.bottom, 12)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(palette.ink).frame(height: 1.5)
                }

                // 01 Tokens
                sectionHeader("01", "色彩与语义 Token", palette: palette, hairline: hairline)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                    tokenTile("纸面", darkSurface ? "#141414" : "#F3F3F3", palette.paper, cardBg, palette.ink, hairline)
                    tokenTile("墨线", darkSurface ? "#ECECEC" : "#121212", palette.ink, cardBg, palette.ink, hairline)
                    tokenTile("钴蓝", darkSurface ? "#4668BD" : "#314D94", palette.deepBlue, cardBg, palette.ink, hairline)
                    tokenTile("朱红", darkSurface ? "#EF5B51" : "#E64E44", palette.red, cardBg, palette.ink, hairline)
                    tokenTile("天蓝", darkSurface ? "#5CC0EF" : "#4BABDB", palette.skyBlue, cardBg, palette.ink, hairline)
                    tokenTile("铬黄", darkSurface ? "#FFD166" : "#FECB58", palette.yellow, cardBg, palette.ink, hairline)
                }

                // 02 Drafting Card & Controls
                sectionHeader("02", "控件与制图角标卡片", palette: palette, hairline: hairline)
                HStack(alignment: .top, spacing: 16) {
                    draftingCard(bg: cardBg, ink: palette.ink) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 10) {
                                Text("发布版本 →")
                                    .font(.system(size: 13, weight: .semibold))
                                    .padding(.horizontal, 14)
                                    .frame(height: 36)
                                    .background(palette.ink)
                                    .foregroundStyle(palette.paper)

                                Text("导出规格")
                                    .font(.system(size: 13, weight: .semibold))
                                    .padding(.horizontal, 14)
                                    .frame(height: 36)
                                    .foregroundStyle(palette.ink)
                                    .overlay(Rectangle().strokeBorder(palette.ink, lineWidth: 1.5))

                                Text("关键行动")
                                    .font(.system(size: 13, weight: .semibold))
                                    .padding(.horizontal, 14)
                                    .frame(height: 36)
                                    .background(palette.red)
                                    .foregroundStyle(.white)
                            }

                            HStack(spacing: 8) {
                                ForEach(1...3, id: \.self) { step in
                                    Button {
                                        activeStep = step
                                    } label: {
                                        VStack(alignment: .leading, spacing: 5) {
                                            Rectangle()
                                                .fill(step < activeStep ? palette.deepBlue : (step == activeStep ? palette.red : hairline))
                                                .frame(height: 6)
                                            Text("0\(step)")
                                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                                .foregroundStyle(step <= activeStep ? palette.ink : palette.ink.opacity(0.5))
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    draftingCard(bg: cardBg, ink: palette.ink) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("SPEC / B-042")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(palette.ink.opacity(0.6))
                                Spacer()
                                HStack(spacing: 4) {
                                    Circle().fill(palette.deepBlue).frame(width: 6, height: 6)
                                    Circle().fill(palette.skyBlue).frame(width: 6, height: 6)
                                    Circle().fill(hairline).frame(width: 6, height: 6)
                                }
                            }
                            Text("零阴影纯平卡片与出头角标")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(palette.ink)
                            Text("放弃弥散阴影，改用 1.5pt 墨线与对角出头裁切线建立空间秩序。")
                                .font(.system(size: 12))
                                .foregroundStyle(palette.ink.opacity(0.65))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                // 03 Identicon
                sectionHeader("03", "确定性几何徽章（Identicon）", palette: palette, hairline: hairline)
                draftingCard(bg: cardBg, ink: palette.ink) {
                    let spec = identiconSpec(for: identText)
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("输入任意标识实时映射为唯一包豪斯图元：")
                                .font(.system(size: 12))
                                .foregroundStyle(palette.ink.opacity(0.65))
                            TextField("输入名称", text: $identText)
                                .textFieldStyle(.plain)
                                .font(.system(size: 14, design: .monospaced))
                                .padding(.horizontal, 10)
                                .frame(height: 36)
                                .background(palette.paper)
                                .foregroundStyle(palette.ink)
                                .overlay(Rectangle().strokeBorder(palette.ink, lineWidth: 1.5))
                        }
                        HStack(alignment: .bottom, spacing: 12) {
                            ForEach([64.0, 42.0, 26.0], id: \.self) { sz in
                                VStack(spacing: 4) {
                                    BauhausGlyphCanvas(
                                        motif: spec.motif,
                                        rotation: spec.rot,
                                        flipX: spec.flipX,
                                        colorIndices: spec.colors,
                                        strokeWidth: 2.8,
                                        palette: palette
                                    )
                                    .frame(width: sz, height: sz)
                                    .padding(4)
                                    .background(palette.paper)
                                    .overlay(Rectangle().strokeBorder(hairline, lineWidth: 1))
                                    Text("\(Int(sz))pt")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(palette.ink.opacity(0.55))
                                }
                            }
                        }
                    }
                }

                // 04 Empty State
                HStack {
                    sectionHeader("04", "语义空状态插画", palette: palette, hairline: hairline)
                    Picker("空状态", selection: $emptyKind) {
                        ForEach(EmptyKind.allCases, id: \.self) { kind in
                            Text(kind.rawValue).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(width: 240)
                }
                draftingCard(bg: cardBg, ink: palette.ink) {
                    VStack(spacing: 12) {
                        BauhausGlyphCanvas(
                            motif: emptyKind.motif,
                            rotation: 0,
                            flipX: false,
                            colorIndices: emptyKind.colors,
                            strokeWidth: 2.4,
                            palette: palette
                        )
                        .frame(width: 84, height: 84)
                        Text(emptyKind.rawValue)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(palette.ink)
                        Text(emptyKind.desc)
                            .font(.system(size: 12))
                            .foregroundStyle(palette.ink.opacity(0.65))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 340)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                }

                if let url = URL(string: "https://x.com/okazz_/status/2130616454798307347") {
                    HStack {
                        Text("灵感来源：")
                            .font(.caption)
                            .foregroundStyle(palette.ink.opacity(0.6))
                        Link("Okazz (@okazz_) · x.com/okazz_/status/2130616454798307347 ↗", destination: url)
                            .font(.caption)
                            .foregroundStyle(palette.ink.opacity(0.75))
                        Spacer()
                    }
                    .padding(.top, 4)
                }
            }
            .padding(32)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
        .background(palette.paper)
        .onAppear {
            if !initializedScheme {
                darkSurface = (systemScheme == .dark)
                initializedScheme = true
            }
        }
    }

    private func sectionHeader(_ num: String, _ title: String, palette: BauhausPalette, hairline: Color) -> some View {
        HStack(spacing: 10) {
            Text(num)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundStyle(palette.ink.opacity(0.55))
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(palette.ink)
            Rectangle()
                .fill(hairline)
                .frame(height: 1.5)
        }
    }

    private func tokenTile(_ name: String, _ hex: String, _ fill: Color, _ cardBg: Color, _ ink: Color, _ hairline: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Rectangle()
                .fill(fill)
                .frame(height: 36)
                .overlay(Rectangle().strokeBorder(hairline, lineWidth: 1))
            Text(name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ink)
            Text(hex)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(ink.opacity(0.6))
        }
        .padding(8)
        .background(cardBg)
        .overlay(Rectangle().strokeBorder(hairline, lineWidth: 1.5))
    }

    private func draftingCard<Content: View>(bg: Color, ink: Color, @ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(bg)
            .overlay(Rectangle().strokeBorder(ink, lineWidth: 1.5))
            .overlay(alignment: .topLeading) {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: -7))
                    p.addLine(to: CGPoint(x: 0, y: 0))
                    p.move(to: CGPoint(x: -7, y: 0))
                    p.addLine(to: CGPoint(x: 0, y: 0))
                }
                .stroke(ink, lineWidth: 1.5)
            }
            .overlay(alignment: .bottomTrailing) {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 0))
                    p.addLine(to: CGPoint(x: 0, y: 7))
                    p.move(to: CGPoint(x: 0, y: 0))
                    p.addLine(to: CGPoint(x: 7, y: 0))
                }
                .stroke(ink, lineWidth: 1.5)
                .frame(width: 1, height: 1)
            }
    }

    private func identiconSpec(for raw: String) -> (motif: Int, rot: Int, flipX: Bool, colors: [Int]) {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let source = text.isEmpty ? "bauhaus" : text
        var h: UInt32 = 2166136261
        for b in source.utf8 {
            h ^= UInt32(b)
            h = h &* 16777619
        }
        let motif = Int(h % 9)
        let rot = Int((h >> 4) % 4) * 90
        let flipX = ((h >> 7) & 1) == 1
        let c1 = Int((h >> 9) % 4)
        let c2 = (c1 + 1 + Int((h >> 11) % 3)) % 4
        let c3 = [0, 1, 2, 3].first { $0 != c1 && $0 != c2 } ?? 0
        return (motif, rot, flipX, [c1, c2, c3])
    }
}
