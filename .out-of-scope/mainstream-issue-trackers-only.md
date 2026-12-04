# 问题追踪器集成：仅 GitHub、GitLab 和本地 Markdown

`setup-matt-pocock-skills` 恰好为三种问题追踪器提供一等支持，每种对应 `skills/engineering/setup-matt-pocock-skills/` 中的一个种子模板：

- **GitHub**（`issue-tracker-github.md`，通过 `gh`）
- **GitLab**（`issue-tracker-gitlab.md`，通过 `glab`）
- **本地 Markdown**（`issue-tracker-local.md`，文件位于 `.scratch/` 下）

要求为其他任何追踪器添加一等后端支持，都不在范围内。包括 Jira、Linear、Azure DevOps、Trello、YouTrack，以及新出现的面向智能体的追踪器。

## 为什么不在范围内

每个问题追踪器后端都会把一种 CLI 形态硬编码进技能（命令、标志、输出解析）。每个新后端都是永久的维护面，因为工具的 CLI 演进时它仍必须正常工作，还必须持续与 `/to-spec`、`/to-tickets`、`/triage` 等技能一起测试。我使用 GitHub，因此这是我能持续保证正确的后端。GitLab 的形态足够接近，可以一并支持；本地 Markdown 则根本不需要 CLI。

流行程度不会改变这一点。Jira 使用广泛，也有官方 CLI（`acli`），但仍然不会获得模板：它是一个我不使用的后端，有自己的链接语义、工作流状态和 CLI 特性，需要持续测试。无论工具是否主流，成本最终都落在我身上。

其他所有追踪器都走 `/setup-matt-pocock-skills` 的 **Other** 选项：用一段话描述你的工作流，技能会把它作为散文记录到 `docs/agents/issue-tracker.md`。这个文件属于你。如果你已经打磨出可行的 Jira 或 Linear 工作流，请保留在自己的仓库中或发布出来，并让 setup 指向它。

## 以往请求

- #99: "Add dex as an issue tracker backend"（提出请求时 dex 约发布了 3 个月、约有 300 颗星）
- #258: "Add Jira as first-class issue tracker via Rovo MCP"
- #1137: "Add Jira as a first-class issue tracker, via Atlassian's official CLI (`acli`)"
