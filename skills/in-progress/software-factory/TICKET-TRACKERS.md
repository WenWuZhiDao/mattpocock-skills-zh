# 票据追踪器

> 调研于 2026-10，不保证仍为最新。用它了解大致方向，然后自行研究当前选项：产品、价格、限制和测试版变化很快。

票据追踪器是工厂的人机界面。下面每种类型都是一个起点：先读它是什么、工厂何时选择它，再对照[进一步研究](#进一步研究)中的问题检查示例产品。

## 类型

### 1. Git 托管平台内置追踪器

内置于 Git 托管平台的追踪器，因此票据、分支和 PR 共用一个产品、一套权限模型和一个身份。工厂规模小、团队已经在 Git 托管平台工作，或仓库公开时，会选择它。这就是“全部使用 GitHub”的设计：Git 托管平台的 CI 无需衔接代码就能填充编排器槽位。标签是可靠的路由依据，因为状态位于独立的看板。外部开发者在代码所在处提交；非开发者需要账号，因此由反馈按钮通过 API 提交。自托管 Git 平台也自带追踪器。

- [GitHub Issues](https://docs.github.com/en/copilot/concepts/agents/about-third-party-agents)：默认选项；可分配给 Copilot、Claude 和 Codex 代理。
- [GitLab Issues](https://about.gitlab.com/blog/how-to-use-a-work-item-created-trigger/)：从工作项触发 Duo Agent Platform 流程。
- [Forgejo](https://forgejo.org/2026-10-release-v17-0/)：自托管，兼容 Actions。

需要核实：哪些分配给代理的功能仍是预览版，哪些套餐包含它们；原生代理会读取后续评论，还是只读取分配时的票据（截至 2026-10，Copilot 只在分配时读取）。

### 2. 代理原生开发追踪器

面向软件团队的独立 SaaS 追踪器，将代理视为一等受托人，提供代理 API 和自己的编码代理。当产品、支持或设计人员安排工作，团队已经在其中工作，或需要精良的分诊和规划视图时，工厂会选择它。这是“使用 Linear 票据”的设计。状态和工作流是一等能力，因此“移入 Ready”是一个清晰的触发器。代理表现为可供人类委派的应用用户，运行可以将进度流式写入票据。这类产品的原生代理能力最深入，因此也能部分填充编排器和运行器槽位。

- [Linear](https://linear.app/developers/agents)：最贴合代理形态的追踪器。
- [Jira](https://support.atlassian.com/jira-software-cloud/docs/collaborate-on-work-items-with-ai-agents/)：按状态触发代理；适合已使用 Atlassian 的组织。
- [Shortcut](https://www.shortcut.com/help/integrations/using-ai-agents)：分配 story 或在评论中提及代理。
- [YouTrack](https://www.jetbrains.com/youtrack/)：工作流即代码；可自托管。

需要核实：代理 API 状态（截至 2026-10，Linear 的 API 为开发者预览版）；原生代理运行如何计量和定价；代理席位成本；代理 webhook 的确认时限；哪个套餐开放面向客户的表单；自托管版本的生命周期结束日期。

### 3. 开源开发追踪器

可在自身基础设施上运行的 Linear 风格追踪器，同时提供云版本。当数据必须留在内部（隔离网络、受监管），或用户希望购买产品的同时能阅读和修改追踪器源码时，工厂会选择它。按状态、标签和自定义属性路由的方式与类型 2 很相似；原生代理则更年轻。

- [Plane](https://developers.plane.so/dev-tools/agents/overview)：类似 Linear；每个应用有机器人用户；代理在评论中回复。
- [Huly](https://github.com/hcengineering/huly-selfhost)：带双向 GitHub 同步的一体化工作区；运维技术栈较重。
- [OpenProject](https://www.openproject.org/)：成熟、经典的项目管理工具。

需要核实：代理功能状态（截至 2026-10，Plane 的功能为测试版）；哪个版本包含访客角色和需求收集表单；许可证；自托管技术栈的运维成本。

### 4. 通用工作工具

工作管理或文档工具，其数据库或任务清单兼作追踪器。当工厂服务于已经使用它的非工程团队，或票据主要是内容、运维或研究而非代码时，会选择它。表单是其强项：任何拥有链接的人都可提交票据。路由依据灵活的数据库属性，因此每个工厂都发明自己的 schema。开发上下文（diff、PR）位于 Git 托管平台，点击一下才能到达。仅 SaaS。

- [Notion](https://www.notion.com/help/custom-agents)：数据库充当追踪器；代理由数据库变化触发。
- [Asana](https://asana.com/product/ai/ai-teammates)：AI Teammates 接受分配的任务。
- [ClickUp](https://clickup.com/brain/cloud-agents)：Cloud Agents 在任务讨论串中返回 PR。
- [Trello](https://developer.atlassian.com/cloud/trello/guides/rest-api/webhooks/)：看板和列表；webhook 加 Butler 自动化。

需要核实：webhook 延迟和粒度（截至 2026-10，Notion 批量处理内容更新，会延迟一两分钟到达）；哪个套餐包含代理。

### 5. 仓库原生追踪器

票据以文件（JSONL、Markdown）形式保存在仓库中，代理通过 CLI 或 MCP 服务器编辑，像代码一样合并。当一名开发者在本地驱动代理并希望计划保存在 Git 中，或作为真正追踪器之外的一次运行工作记忆时，工厂会选择它。向 Git 托管平台推送是唯一触发器，因此编排器需要比较文件以找出变化。身份来自 Git 托管平台。外部提交需要 commit 或 PR，是所有类型中最弱的，因此一旦有其他人提交票据，工厂就会升级到 Git 托管平台追踪器。

- [Beads](https://github.com/steveyegge/beads)：带依赖追踪的 JSONL，因此运行可以选择下一个不受阻的票据。
- [Backlog.md](https://github.com/MrLesk/Backlog.md)：Markdown 任务，带看板视图和 MCP 服务器。

### 6. 自建

工厂自己的应用在自己的数据库中保存票据，通常与编排器一起。这是“自建追踪器”的设计。当追踪器*就是*产品（内部平台、面向客户的支持工厂），或没有现成模型适用时，工厂会选择它。触发器变为函数调用；下面问题中的每项特性都变成需要编写和维护的代码，这也是本技能倾向购买的原因。带 webhook 的 [Airtable](https://airtable.com/developers/web/api/webhooks-overview) base 是介于两者之间的半成品方案。

## 进一步研究

对照以下问题检查每个候选产品。它们决定槽位选择：

- **触发器**：哪些票据变化（创建、打标签、状态迁移、分配、评论、提及）会发出 webhook 或事件，让编排器转成运行？速度多快、粒度多细？
- **路由**：运行能读取哪些标签、状态或字段来判断其类型（探索、实现、返工）？
- **讨论串**：人类能否在评论中回答代理，该回复是否触发下一次运行？
- **身份**：是否有 API 和机器人身份，让运行以自身身份行动，让人类区分代理与同事？机器人是否占用付费席位？
- **原生代理**：能否把票据直接分配给代理？支持哪些代理、在哪个套餐、如何计量？它读取什么：分配时的票据，还是整个讨论串？
- **外部提交**：票据来源或客户如何创建票据：表单、邮件、聊天、API？哪个套餐开放它？
- **托管**：仅 SaaS，还是可以自托管，采用什么许可证？

答案在一手来源中：API 和 webhook 参考（事件清单、载荷、投递与重试规则）、代理或应用开发者文档、定价页面和套餐对比表，以及 changelog 或发布说明。优先使用这些，而非博客文章和对比网站。

最容易过时的依次是：代理功能及其预览版或测试版状态、代理计量和点数价格、代理与表单的套餐限制、速率限制，以及自托管版本的收购、关闭和生命周期结束日期。Webhook 事件清单和路由模型变化缓慢。

## 持久的陷阱

依赖它们之前，核实每条是否仍然成立：

- **GitHub 的 `GITHUB_TOKEN` 陷阱**：使用默认 `GITHUB_TOKEN` 进行的修改不会触发新工作流运行。通过给票据打标签或评论来触发下一次运行的运行，要使用 GitHub App token。
- **分配时上下文**：某些原生代理只在分配时读取票据，因此后续上下文放在 PR 上。
- **代理 webhook 要求快速确认**：编排器立即确认，然后再启动运行。
- **通用工作工具中的批量 webhook** 到达较晚；需要及时运行的工厂应以属性变化触发，或选择另一种类型。
