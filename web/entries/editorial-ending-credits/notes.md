# Editorial Ending Credits

参考豆瓣 2026 年度读书榜单结尾屏的电影片尾字幕式收束。

## 核心原理

1. **精确等宽分散对齐**：中文排版中 `text-align-last: justify` 在 Safari / 移动端行为不一致，且对 2 字行（如「这　　座」）容易失效。这里将每行文字拆成独立 `<span>`，在定宽容器内用 `display: flex; justify-content: space-between`，无论 2 字、4 字还是 5 字都能刀切般齐整（可点击右下角「对齐辅助线」验证）。
2. **纯黑压顶 + 底部深松绿反光**：使用豆瓣原版 `linear-gradient(#000 0%, #000 56%, rgb(19, 43, 24) 94%)`，上半屏纯黑让白字字幕获得最高对比度，下半屏透出深绿微光托起底部纪念卡片。
3. **柔焦逐行渐显**：每行通过 `--delay` 错开 160ms，联合过渡 `opacity`、`translate3d` 与微弱 `filter: blur(4px → 0)`，形成缓慢浮现的片尾呼吸感；`prefers-reduced-motion` 下直接静态呈现。
