# SeamPaper

**给分张打印的纸样找一条避开定位标记的裁切线。** A pure MoonBit prototype for choosing a straight trim line in the shared area of two printed sheets.

一张纸样横跨多张 A4 纸。两张纸重叠 10 mm，正中间恰好有定位十字。沿中线裁切会切到十字。把定位十字和预留余量一起标成保护区，SeamPaper 会返回最靠近中线的可用位置。若整条接缝无处可裁，会明确报告冲突。

## 用 1 分钟复验

使用 [MoonBit 官方工具链](https://www.moonbitlang.com/download)，已测 moon 0.1.20261207 和 moonc v1.0.0-rc2。无需额外包。JS 测试另需 Node.js。

```sh
moon check --deny-warn
moon test --target wasm-gc
moon run cmd/demo
moon test --target js
```

示例输出 `Trim at x = 1939 ticks (0.1 mm each)`。坐标原点是整张图的左上角。换算到纸上时须减去该页在图中的起点，再加可打印区域的左边距。

| 参数 | 本例取值 | 含义 |
| --- | --- | --- |
| 裁切窗口 | [1900, 2000] | 两张纸都覆盖的 190–200 mm |
| 禁切区 | [1940, 1960] | 194–196 mm，含两端，已计入所需余量 |
| 结果 | 1939 | 193.9 mm 和 196.1 mm 等距，取较小值 |

## 当前公开接口

`choose_cut(lo, hi, marks)` 只求一条直线。传入同一单位的整数，范围 0 到 1,000,000,000。所有区间都是闭区间，允许单点。调用者负责识别标记并将其投影到对应坐标轴，预先按裁切误差扩大禁切区。纵向接缝比较 x，横向接缝比较 y。

- `Cut(x)` 给出全图坐标。在演示中将标记列表改为 `[]`，结果应为 1950。
- `Blocked` 表示窗口内没有允许的整数。改成 `[(1900, 2000)]` 可复验。此时需调整分页或标记。
- `InvalidInput` 表示越界或端点颠倒。改成 `[(1960, 1940)]` 可复验。

实现复制输入、排序并扫描禁切区间。在中点两侧各保留一个最近的可行坐标，用到两端的距离比较，避免浮点舍入。时间由排序主导，额外空间 O(n)，与纸张宽度无关。[测试](seam_test.mbt)用不同算法逐点判断，在 0 到 7 的所有闭区间中任选一个窗口、两个有序的保护区，共 36³ = 46,656 组，另测非法输入和坐标上界。

## 下一步

目前是单条接缝的可行性原型。尚未生成整套纸张、解析 PDF、控制打印机或做实体试印。详见[设计与验收计划](DESIGN.md)。此仓库未发布到 Mooncakes。

## 来源与 AI 协作

场景参考 [Adobe 分张打印说明](https://helpx.adobe.com/au/acrobat/desktop/print-documents/set-up-and-print-pdfs/large-documents.html)。[PosteRazor](https://github.com/aportale/posterazor) 与 [tiler](https://github.com/hriday880/tiler) 可生成分张文档。本项目独立实现标记避让的几何判定，未移植上述项目源码。采用 [Apache-2.0](LICENSE)。

AI 助手 Codex 完成初版调研、方案设计、MoonBit 代码、测试、文档和本地命令验证。维护者的使用场景确认、技术复核与实物验证仍待进行。
