import SwiftUI

struct BauhausGlyphGrid: View {
    static let entry = Entry(
        id: "bauhaus-glyph-grid",
        title: "Bauhaus Glyph Grid",
        summary: "包豪斯三层叠构几何图元网格：9 种原型、出头墨线与克制四色。",
        tags: ["svg", "generative", "grid", "bauhaus"]
    ) {
        BauhausGlyphGrid()
    }

    private enum LayoutMode: String, CaseIterable {
        case structured = "原图韵律"
        case random = "随机种子"
    }

    private struct CellSpec: Identifiable {
        let id: Int
        let motif: Int
        var rotation: Int // 0, 90, 180, 270
        let flipX: Bool
        let colorIndices: [Int]
    }

    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var mode: LayoutMode = .structured
    @State private var cols: Int = 6
    @State private var strokeWidth: CGFloat = 2.5
    @State private var darkSurface: Bool = false
    @State private var initializedScheme = false
    @State private var seed: UInt64 = 213061
    @State private var cells: [CellSpec] = []

    var body: some View {
        let palette = BauhausPalette(dark: darkSurface)

        VStack(spacing: 20) {
            HStack(spacing: 12) {
                Picker("排布", selection: $mode) {
                    ForEach(LayoutMode.allCases, id: \.self) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 180)

                Picker("密度", selection: $cols) {
                    Text("3×3").tag(3)
                    Text("4×4").tag(4)
                    Text("6×6").tag(6)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 150)

                Picker("线宽", selection: $strokeWidth) {
                    Text("细").tag(CGFloat(1.9))
                    Text("标准").tag(CGFloat(2.5))
                    Text("粗").tag(CGFloat(3.3))
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 140)

                Picker("底色", selection: $darkSurface) {
                    Text("纸面").tag(false)
                    Text("暗底").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 110)

                Button("重抽种子") {
                    seed = UInt64.random(in: 1...999_999)
                    regenerate()
                }
                .buttonStyle(.bordered)
            }
            .labelsHidden()

            let columns = Array(repeating: GridItem(.flexible(), spacing: cols == 6 ? 12 : 18), count: cols)

            LazyVGrid(columns: columns, spacing: cols == 6 ? 12 : 18) {
                ForEach(cells) { cell in
                    BauhausGlyphCanvas(
                        motif: cell.motif,
                        rotation: cell.rotation,
                        flipX: cell.flipX,
                        colorIndices: cell.colorIndices,
                        strokeWidth: strokeWidth,
                        palette: palette
                    )
                    .aspectRatio(1, contentMode: .fit)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard let idx = cells.firstIndex(where: { $0.id == cell.id }) else { return }
                        if reduceMotion {
                            cells[idx].rotation = (cells[idx].rotation + 90) % 360
                        } else {
                            withAnimation(.spring(duration: 0.28, bounce: 0.15)) {
                                cells[idx].rotation = (cells[idx].rotation + 90) % 360
                            }
                        }
                    }
                    .help("点击顺时针旋转 90°")
                }
            }
            .padding(44)
            .frame(maxWidth: 540, maxHeight: 540)
            .background(palette.paper)
            .overlay(Rectangle().strokeBorder(palette.ink.opacity(0.12), lineWidth: 1))

            HStack(spacing: 14) {
                Text("点击任意图元旋转 90°")
                    .font(.caption)
                    .foregroundStyle(palette.ink.opacity(0.6))

                HStack(spacing: 8) {
                    ForEach(Array(palette.colors.enumerated()), id: \.offset) { _, color in
                        Circle()
                            .fill(color)
                            .frame(width: 9, height: 9)
                    }
                }

                if let url = URL(string: "https://x.com/okazz_/status/2130616454798307347") {
                    Link("灵感来源 · @okazz_ ↗", destination: url)
                        .font(.caption)
                        .foregroundStyle(palette.ink.opacity(0.65))
                }
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(palette.paper)
        .onAppear {
            if !initializedScheme {
                darkSurface = (systemScheme == .dark)
                initializedScheme = true
            }
            if cells.isEmpty {
                regenerate()
            }
        }
        .onChange(of: mode) { _, _ in regenerate() }
        .onChange(of: cols) { _, _ in regenerate() }
    }

    private func regenerate() {
        var rng = SplitMix64(seed: seed)
        let total = cols * cols
        var list: [CellSpec] = []
        list.reserveCapacity(total)

        for i in 0..<total {
            let row = i / cols
            let col = i % cols
            let motif = mode == .structured ? (row % 3) * 3 + (col % 3) : Int(rng.next() % 9)
            let rot = Int(rng.next() % 4) * 90
            let flip = (rng.next() % 100) > 72
            var pool = [0, 1, 2, 3]
            for j in stride(from: pool.count - 1, through: 1, by: -1) {
                let k = Int(rng.next() % UInt64(j + 1))
                pool.swapAt(j, k)
            }
            list.append(CellSpec(id: i, motif: motif, rotation: rot, flipX: flip, colorIndices: Array(pool.prefix(3))))
        }
        cells = list
    }
}

struct BauhausPalette {
    let dark: Bool

    var paper: Color {
        dark
            ? Color(red: 20 / 255, green: 20 / 255, blue: 20 / 255)
            : Color(red: 243 / 255, green: 243 / 255, blue: 243 / 255)
    }

    var ink: Color {
        dark
            ? Color(red: 236 / 255, green: 236 / 255, blue: 236 / 255)
            : Color(red: 18 / 255, green: 18 / 255, blue: 18 / 255)
    }

    var red: Color {
        dark
            ? Color(red: 239 / 255, green: 91 / 255, blue: 81 / 255)
            : Color(red: 230 / 255, green: 78 / 255, blue: 68 / 255)
    }

    var yellow: Color {
        dark
            ? Color(red: 255 / 255, green: 209 / 255, blue: 102 / 255)
            : Color(red: 254 / 255, green: 203 / 255, blue: 88 / 255)
    }

    var deepBlue: Color {
        dark
            ? Color(red: 70 / 255, green: 104 / 255, blue: 189 / 255)
            : Color(red: 49 / 255, green: 77 / 255, blue: 148 / 255)
    }

    var skyBlue: Color {
        dark
            ? Color(red: 92 / 255, green: 192 / 255, blue: 239 / 255)
            : Color(red: 75 / 255, green: 171 / 255, blue: 219 / 255)
    }

    var colors: [Color] { [red, yellow, deepBlue, skyBlue] }
}

struct BauhausGlyphCanvas: View {
    let motif: Int
    let rotation: Int
    let flipX: Bool
    let colorIndices: [Int]
    let strokeWidth: CGFloat
    let palette: BauhausPalette

    var body: some View {
        Canvas { ctx, size in
            let side = min(size.width, size.height)
            let scale = side / 100.0
            let ox = (size.width - side) / 2
            let oy = (size.height - side) / 2

            ctx.translateBy(x: ox + side / 2, y: oy + side / 2)
            ctx.rotate(by: .degrees(Double(rotation)))
            if flipX {
                ctx.scaleBy(x: -1, y: 1)
            }
            ctx.scaleBy(x: scale, y: scale)
            ctx.translateBy(x: -50, y: -50)

            let c1 = palette.colors[colorIndices[0] % 4]
            let c2 = palette.colors[colorIndices[1] % 4]
            let c3 = palette.colors[colorIndices[2] % 4]
            let style = StrokeStyle(lineWidth: strokeWidth, lineCap: .butt, lineJoin: .miter)

            func fillCircle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ color: Color) {
                let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: rect), with: .color(color))
            }

            func strokeLine(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
                var p = Path()
                p.move(to: CGPoint(x: x1, y: y1))
                p.addLine(to: CGPoint(x: x2, y: y2))
                ctx.stroke(p, with: .color(palette.ink), style: style)
            }

            func strokeArc(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ startDeg: Double, _ endDeg: Double) {
                var p = Path()
                p.addArc(
                    center: CGPoint(x: cx, y: cy),
                    radius: r,
                    startAngle: .degrees(startDeg),
                    endAngle: .degrees(endDeg),
                    clockwise: false
                )
                ctx.stroke(p, with: .color(palette.ink), style: style)
            }

            switch motif % 9 {
            case 0: // A: 十字准星 + 实心方块 + 双点
                ctx.fill(Path(CGRect(x: 28, y: 28, width: 52, height: 52)), with: .color(c1))
                strokeLine(18, 8, 18, 88)
                strokeLine(8, 18, 62, 18)
                fillCircle(70, 18, 3.1, c2)
                fillCircle(79, 18, 3.1, c2)

            case 1: // B: 270° 开口圆弧 + 针脚 + 端头点
                strokeArc(50, 52, 37, -90, 180)
                strokeLine(50, 15, 50, 57)
                strokeLine(87, 52, 64, 52)
                strokeLine(27, 81, 27, 35)
                strokeLine(39, 87, 39, 27)
                fillCircle(50, 57, 4.1, c1)
                fillCircle(64, 52, 4.1, c2)
                fillCircle(27, 35, 4.1, c3)
                fillCircle(39, 27, 4.1, c3)

            case 2: // C: 基线 + 两级阶梯方块 + 三连点
                ctx.fill(Path(CGRect(x: 14, y: 20, width: 20, height: 20)), with: .color(c1))
                ctx.fill(Path(CGRect(x: 34, y: 40, width: 20, height: 20)), with: .color(c2))
                strokeLine(12, 60, 88, 60)
                fillCircle(52, 72, 4.2, c3)
                fillCircle(66, 72, 4.2, c3)
                fillCircle(80, 72, 4.2, c3)

            case 3: // D: 大实心圆 + 交叉弧线轨道
                fillCircle(46, 54, 31, c1)
                strokeArc(46, 54, 41, -88, -4)
                var q1 = Path()
                q1.move(to: CGPoint(x: 55, y: 18))
                q1.addQuadCurve(to: CGPoint(x: 82, y: 40), control: CGPoint(x: 66, y: 32))
                ctx.stroke(q1, with: .color(palette.ink), style: style)

                var q2 = Path()
                q2.move(to: CGPoint(x: 73, y: 14))
                q2.addQuadCurve(to: CGPoint(x: 58, y: 43), control: CGPoint(x: 63, y: 29))
                ctx.stroke(q2, with: .color(palette.ink), style: style)

                var q3 = Path()
                q3.move(to: CGPoint(x: 85, y: 25))
                q3.addQuadCurve(to: CGPoint(x: 62, y: 47), control: CGPoint(x: 72, y: 34))
                ctx.stroke(q3, with: .color(palette.ink), style: style)

            case 4: // E: 同心开口环 + 实心内圆 + 缺口双点
                fillCircle(50, 50, 20.5, c1)
                strokeArc(50, 50, 33, 6, 276)
                for deg in [-24.0, -56.0] {
                    let rad = deg * .pi / 180
                    fillCircle(50 + 33 * cos(rad), 50 + 33 * sin(rad), 3.9, c2)
                }

            case 5: // F: 出头直角三角线框 + 内嵌小方块
                ctx.fill(Path(CGRect(x: 29, y: 29, width: 18, height: 18)), with: .color(c1))
                strokeLine(10, 26, 88, 26)
                strokeLine(26, 10, 26, 88)
                strokeLine(84, 26, 26, 84)
                strokeLine(47, 12, 47, 84)

            case 6: // G: 大实心圆 + 3×3 阶梯网
                fillCircle(55, 45, 33, c1)
                strokeLine(11, 33, 36, 33)
                strokeLine(11, 51, 54, 51)
                strokeLine(11, 69, 72, 69)
                strokeLine(30, 33, 30, 87)
                strokeLine(48, 51, 48, 87)
                strokeLine(66, 69, 66, 87)

            case 7: // H: 双向穿透空心箭头 + 双点
                strokeLine(12, 36, 62, 36)
                var a1 = Path()
                a1.move(to: CGPoint(x: 46, y: 21))
                a1.addLine(to: CGPoint(x: 63, y: 36))
                a1.addLine(to: CGPoint(x: 46, y: 51))
                a1.closeSubpath()
                ctx.stroke(a1, with: .color(palette.ink), style: style)

                strokeLine(38, 64, 88, 64)
                var a2 = Path()
                a2.move(to: CGPoint(x: 54, y: 49))
                a2.addLine(to: CGPoint(x: 37, y: 64))
                a2.addLine(to: CGPoint(x: 54, y: 79))
                a2.closeSubpath()
                ctx.stroke(a2, with: .color(palette.ink), style: style)

                fillCircle(72, 36, 2.8, c1)
                fillCircle(81, 36, 2.8, c1)
                fillCircle(24, 64, 2.6, c2)

            default: // I: L型折线 + 贴边大圆 + 端头圆点
                fillCircle(65, 40, 24, c1)
                var poly = Path()
                poly.move(to: CGPoint(x: 20, y: 81))
                poly.addLine(to: CGPoint(x: 20, y: 21))
                poly.addLine(to: CGPoint(x: 82, y: 21))
                ctx.stroke(poly, with: .color(palette.ink), style: style)
                fillCircle(20, 82, 5.1, c2)
                fillCircle(13, 14, 2.5, c3)
            }
        }
    }
}

private struct SplitMix64 {
    var state: UInt64
    init(seed: UInt64) { self.state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
