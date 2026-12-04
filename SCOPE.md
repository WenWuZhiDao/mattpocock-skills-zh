# 范围

本仓库收录我每天使用的一组技能。内容经过筛选：欢迎提出想法，每个想法都按下述标准评判。Issues 用来追踪对技能的修改。问题和讨论请前往 [GitHub Discussions](https://github.com/mattpocock/skills/discussions)。

## 评判标准

一个想法或反馈 issue 只有**同时**满足以下两条，才会保持开启：

1. **观察到的失败。** 它描述真实会话中出错的事情：你运行了什么、技能做了什么、你预期什么。假设性的改进（「如果……会更好」）不符合这条标准。
2. **符合理念。** 它不属于 [`.out-of-scope/`](./.out-of-scope/) 中的任何条目或过去被拒绝的请求，也不是一个配置选项、针对特定运行环境的分支，或为了适配某个人工作流的调整。这些内容应该放在你自己的 `CLAUDE.md` / `AGENTS.md` 或 fork 中（skills.sh 会给你一份可编辑的副本）。

改动大小无关紧要：改一个词与整篇重写面对的是同一套标准。表情反应和 +1 评论不计入评判。

## 按分桶划分

- **`engineering/`、`productivity/`、`in-progress/`**：适用上述标准。
- **`misc/`**：冻结且不再维护。所有相关 issue 都会关闭。见 [`frozen-misc-skills.md`](./.out-of-scope/frozen-misc-skills.md)。
- **新增技能**：不接受提案和贡献。如果行为可以由现有技能组合出来，就不会为其新增技能。见 [`new-skills.md`](./.out-of-scope/new-skills.md)。

## 已有决定

[`.out-of-scope/`](./.out-of-scope/) 中每个文件都记录了一个被拒绝的概念及其原因。提交前请阅读：

- [`frozen-misc-skills.md`](./.out-of-scope/frozen-misc-skills.md)
- [`harness-name-collisions.md`](./.out-of-scope/harness-name-collisions.md)
- [`mainstream-issue-trackers-only.md`](./.out-of-scope/mainstream-issue-trackers-only.md)
- [`native-question-tool.md`](./.out-of-scope/native-question-tool.md)
- [`new-skills.md`](./.out-of-scope/new-skills.md)
- [`question-limits.md`](./.out-of-scope/question-limits.md)
- [`setup-skill-verify-mode.md`](./.out-of-scope/setup-skill-verify-mode.md)
- [`subagent-recursion.md`](./.out-of-scope/subagent-recursion.md)

## 描述不清的 issue

无法按上述标准评判的 issue 会收到一轮提问，并标记 `needs-info`。报告者 14 天内未回复，就会被关闭。拒绝的请求以「not planned」关闭。
