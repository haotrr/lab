# Scroll Ambient Transition

参考豆瓣 2026 年度读书榜单《水何澹澹》的 `page-transition` 背景系统，复刻「多章节无硬切缝滚动氛围过渡」效果。

## 核心原理

1. **前景透明 + 底层固定画布**：所有内容章节本身不设置实色背景，而是浮在一个 `position: fixed; pointer-events: none` 的背景容器之上。
2. **三层叠加渐变**：
   - `.ambient-start`：铺满当前章节的底色 `--color-current`。
   - `.ambient-end`：用 `linear-gradient(to bottom, transparent 18%, var(--color-next) 100%)` 叠加下一章节底色，随滚动进度 `--blend`（经 smoothstep 缓动）从视口下方自然漫入，避免整屏背景色突变。
   - `.ambient-cover` + `.ambient-waves`：叠加四向极弱暗角与缓慢视差的水波纹肌理，拉出层次与纸/水氛围。
3. **顶部消融导航**：顶部栏采用 `linear-gradient(to bottom, var(--header-fade), transparent)`，内容向上滚出视口时自然隐入黑雾（浅色模式隐入素纸雾）。

## 实现要点

- 滚动监听使用 `{ passive: true }` + `requestAnimationFrame` 合帧，只写入 `--color-current`、`--color-next`、`--blend`、`--wave-shift` 四个 CSS 变量，避免触发布局重排。
- 每个 `<section>` 通过 `data-dark` 与 `data-light` 声明双主题色板，自动响应 `prefers-color-scheme`。
- 在 `prefers-reduced-motion: reduce` 下关闭水纹视差并改为直接切色，避免不必要的视觉晃动。
