---
"mattpocock-skills": patch
---

`setup-matt-pocock-skills` 的 GitHub 前沿查询现在通过 API 读取地图的子 issue，而不再使用 `gh issue list`，后者无法限定到某张地图，且默认只返回 30 个 issue（[#1490](https://github.com/mattpocock/skills/issues/1490)）。感谢 @mfroembgen。
