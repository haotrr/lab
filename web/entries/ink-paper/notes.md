# Ink Paper（纸面墨色）

## 效果

营销页的底、标题和按钮：从下往上的浅灰纸面，标题前半段是银到灰的幽灵渐变，后半段是实色并向上滚一句，下面是黑胶囊、白描边胶囊，以及磨砂圆条里的黑按钮。

参考：<https://mindsera.com/>（2026-12-08 抓取样式）。

## 从原站取到的值

`:root` 里命名过的一套，和页面上实际用到的并不完全是同一层。演示采用两边里仍然能单独复用的部分。

| 用途 | 原站 | 本条目 |
| --- | --- | --- |
| 墨色 | `--ms-ink: #141414` | 同左 |
| 正文灰 | `--ms-ink-muted: rgba(20,20,20,.62)` | 导语、未选中的分段 |
| 眉题 | 12px、字重 500、字距 `0.08em`、全大写 | 同左，颜色用 muted 而不是 `0.5` 的 soft，保证对比度 |
| 标题 | `--ms-ls-title: -0.035em`，`--ms-lh-title: 1.1` | 字距 `-0.035em`，行高 `1.05` |
| 正文 | 20px / 行高 1.44 / 字重 300 | 20px / 1.44；字重用 400，见下方字体 |
| 纸面 | `linear-gradient(0deg, #f2f2f2, #fdfdfd)` | 同左 |
| 暗底 | `linear-gradient(#161616, #010101)` | 同左，分段「暗底」 |
| 幽灵标题 | `linear-gradient(#e4e4e4, #cfcfcf)` 裁成文字 | 同左 |
| 暗底幽灵标题 | `linear-gradient(#d6e4ff, #87a0ff)` 这一档蓝 | 同左 |
| 实心胶囊 | 黑底白字，圆角 `100em`，字重 300 | 同左，字重 400 |
| 描边胶囊 | 白底，`inset 0 0 0 1px #d9d9d9`，悬停 `#eee` | 同左 |
| 磨砂条 | 底 `#f4f4f48c`，`backdrop-filter: blur(14px)`，内按钮黑底、悬停放大到 1.02 | 同左 |
| 连续打卡 | 底 `#eef4fe`，字 `#3a6bd5` | 字改成同站的 `#3054bd`，对比度过 4.5:1 |
| 已解锁 | 底 `#3066d1`，白字 | 同左 |

原站正文是 `font-size: 1vw`，标题 `5.61em`，所以在 1440px 宽的屏幕上标题大约 81px。这里用 `clamp(40px, 5.6vw, 68px)`，避免在实验室的窄栏里撑破。

## 原理

- 幽灵字是 `background-clip: text` 加透明字色。渐变很浅，前半句退到纸面里，后半句的实色才是要读的话。
- 后半句放在 `overflow: hidden` 的一行高窗口里。轨道用 `translateY(calc(n * -1.05em))` 上移。最后一项是第一句的副本，过渡结束后关掉动画跳回 0，循环才没有空档。
- 宽度在运行时量每句的最大宽度，字距和字体变化时不会裁切，也不会跟着句子长短跳动。
- 磨砂条是半透明灰加 `backdrop-filter`。不支持模糊时，那层灰仍然能把按钮托起来。

## 字体

原站是 Brandon Grotesque（字重 300 的 Light 用于正文和大标题）。这是商业字体，条目里不附带字体文件。

演示用 `"Avenir Next", Avenir, "Century Gothic", "PingFang SC"`。Avenir Next 是 macOS 上同样偏几何的无衬线，但没有 Brandon Light 那么细，所以字重用 400，而不是原站的 300。

## 交互

- 每 2.8 秒换一句。指针在画面上时暂停，离开继续。
- 「Next line」立即换下一句。
- `prefers-reduced-motion: reduce` 时不自动播放，轨道也不做位移动画，仍可用按钮切换。
- 自动播放的句子放在 `aria-hidden` 的窗口里，当前句写进视觉上隐藏的文本，避免读屏把每一轮都念出来。

## 兼容性

`background-clip: text`、`backdrop-filter`、`color-mix()` 在当前主流浏览器可用。没有 `backdrop-filter` 时磨砂条只剩半透明灰。

## macOS 对应

`macos/Sources/LabGallery/Entries/InkPaper.swift`。
