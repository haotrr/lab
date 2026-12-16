# Scroll Blur Reveal

参考豆瓣 2026 年度读书榜单开屏（`neu-widget-intro-d`）的景深模糊揭示效果，用纯原生 CSS `position: sticky` + `backdrop-filter` 替代 GSAP ScrollTrigger `pin`。

## 核心原理

1. **无痛 Sticky 钉住**：外层 `.intro-track` 提供 `360vh` 的滚动行程，内层 `.intro-stage` 设置 `position: sticky; top: 0; height: 100dvh`。滚动进度直接由 `-track.getBoundingClientRect().top / (track.offsetHeight - window.innerHeight)` 计算得到 `p ∈ [0, 1]`。
2. **三段式进度编排**：
   - `0.00 → 0.26`：开屏主标题上浮并淡出；
   - `0.06 → 0.46`：景深遮罩的 `backdrop-filter: blur()` 从 `0px` 线性递增到 `64px`，叠加柔和暗化层，把背景画幅揉成散景；
   - `0.22 → 0.90`：各段寄语通过 `data-start` / `data-end` 错峰触发 `opacity` 与 `translate3d`，形成错落有致的呼吸感。
3. **散景层次来源**：纯色背景做 `blur()` 几乎看不出变化，因此底层画幅故意放置了高对比的径向光斑与细线轮廓，虚化后才能呈现出通透的电影散景质感。

## 实现要点

- 使用 `overflow-x: clip` 而非 `overflow-x: hidden`，避免破坏 `position: sticky` 的生效条件。
- 在 `prefers-reduced-motion: reduce` 下取消 `360vh` 滚动锁定，直接以静态柔和模糊 + 完整诗行呈现，保证阅读无障碍。
