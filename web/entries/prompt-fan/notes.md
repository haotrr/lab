# Prompt Fan（扇形提示卡）

## 效果

三张白卡片叠在一起，后面两张分别转 5° 和 10°。点最前面的一张，它沿 Y 轴翻过来，露出灰色的问题。右下角的折返箭头表示这一面还能翻。

参考：<https://mindsera.com/> 首页建议卡动画 `da-tip`（2026-12-08）。

## 从原站取到的值

原站把卡片画在一个 `container-type: inline-size` 的图形里，单位是极小的 `em`。比例换到大约 280×210 的卡片上是：

| 元素 | 原站 | 本条目 |
| --- | --- | --- |
| 圆角 | `2.2em`，大约是卡片短边的 9% | 22px |
| 阴影 | `0 1.2em 3.6em #0006` | `0 18px 44px rgba(0,0,0,.22)`。原站 alpha 是 0.4，小图上合适，放大后改轻，否则会发脏 |
| 后两张 | `rotate(5deg)`、`rotate(10deg)` | 同左，并分别平移 `(22px,-16px)`、`(46px,-34px)` |
| 标题 | `#1f1f1f`，行高 1.2 | 26px，字距 `-0.02em` |
| 背面 | `#676d74`，行高 1.62 | 16px |
| 入场 | 前卡上移并淡入，中卡转到 5°，后卡转到 10° | 同结构，720ms，`--ease-out` |
| 翻转 | `rotateY(0)` 到 `rotateY(180deg)`，背面从 `-180deg` 转到 `0` | 同左，700ms |

入场在原站只播放一轮。翻转发生在时间线后段，并带一个缩放的光标。这里改成点击翻面，用「下一张」轮换三张的内容。

## 原理

- 前面的按钮自己 `perspective: 900px`。里面的 `.rotor` 设 `transform-style: preserve-3d`，翻的是这一层。
- 正反两面都是绝对定位。背面预先 `rotateY(180deg)`，并加 `backface-visibility: hidden`。背面在翻开之前是 `opacity: 0`，翻到一半才换成问题，这样即使浏览器不剔除背面，静止时也不会压住标题。
- 后面两张 `pointer-events: none`。它们转开之后会露出一角，不能把点击吃掉。
- 减少动态时去掉入场和翻转动画：翻面只是把正面藏起来、把背面的预旋转清掉，字仍然是正的。

## 兼容性

`transform-style: preserve-3d`、`backface-visibility`、`perspective` 在当前浏览器可用。减少动态的那条媒体查询不依赖这些属性。

## macOS 对应

`macos/Sources/LabGallery/Entries/PromptFan.swift`：`rotation3DEffect`。SwiftUI 没有背面剔除，所以翻到一半时交换正反面的透明度，并把背面预先转 180°。
