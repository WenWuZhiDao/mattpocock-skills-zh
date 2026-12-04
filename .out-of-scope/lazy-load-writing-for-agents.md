# 在评判面向智能体写作的技能中延迟加载 `writing-for-agents`

`retro` 每次运行都会加载 `writing-for-agents`，而不是仅在写作之前加载。要求把加载推迟到技能编辑某个技能、`AGENTS.md`/`CLAUDE.md` 或文档时，不在范围内。

## 为什么不在范围内

`writing-for-agents` 不只是一份风格指南。它定义了什么是空操作指令、什么是好的技能，而 `retro` 在动笔之前，就会用这些定义来评判所读的引导文件。只读取并报告的回顾仍然需要它。如果延迟加载，空操作和技能这两类候选项就会在没有衡量标准的情况下被评判。

## 以往请求

- #1238: "retro: load writing-for-agents only before writing"（已关闭）
