# 可观测性平台

> 调研于 2026-10，不保证仍为最新。用它了解大致方向，然后自行研究当前选项：产品、价格、限制和测试版变化很快。

这份概览用于填充可观测性平台槽位，或明确决定不使用。类型按**人类需要看到一次运行内部的什么**来划分：日志、代理追踪（每次模型调用和工具调用都是一个 span），或将追踪与用户系统的其他部分关联。后三种类型都可以分为自托管和 SaaS。当运行应根据平台看到的内容行动时，让平台成为票据来源：监控器提交票据，运行读取它。

## 运行器如何接入

每种类型都通过五种接入方式之一接收数据。填充槽位时，在产品旁注明接入方式。

- **运行环境 OTel**：代理运行环境自己导出 OpenTelemetry。Claude Code 和 Claude Agent SDK 接收 `CLAUDE_CODE_ENABLE_TELEMETRY=1` 加上 `OTEL_*` 变量，提示词和工具输出需要显式启用；Codex CLI 接收 `config.toml` 中的 `[otel]` 块。（[Claude Agent SDK](https://code.claude.com/docs/en/agent-sdk/observability)、[Claude Code](https://code.claude.com/docs/en/monitoring-usage)、[Codex 配置](https://developers.openai.com/codex/config-advanced)）
- **平台推送**：模型平台代你发送追踪，例如 Claude Managed Agents 会发送到在 Claude Console 中设置的 OTLP 目的地。（[Claude 文档](https://platform.claude.com/docs/en/manage-claude/opentelemetry/api)）
- **SDK 包装器**：在运行器代码中进行一次调用，例如 LangSmith 的 `configure_claude_agent_sdk()`。
- **Hook 插件**：Claude Code hook 在每次 Stop 时读取会话记录并发送，例如 Langfuse 的 Claude Code 插件。
- **网关**：运行器的模型 base URL 指向日志代理。运行器零代码，但它只能看到模型调用，运行环境内部的工具调用仍不可见。

OpenTelemetry 是通用传输方式：运行环境 OTel 和平台推送可以接入任何 OTLP 后端。GenAI 语义约定（`invoke_agent`、`chat`、`execute_tool` span）仍在形成中，因此应预期 span 名称会变动。（[OTel GenAI agent spans](https://opentelemetry.io/docs/specs/semconv/gen-ai/gen-ai-agent-spans)）

## 类型 1：无（运行器或编排器产品已展示足够信息）

**是什么**：人类在运行器或编排器已经展示每次运行的地方阅读它：CI 运行页面、沙箱仪表盘、作为运行产物保存的代理会话记录。无需构建接入方式，自托管程度与运行器一致，成本也包含在其中。

**工厂何时选择它**：每天运行次数少，只有一个人查看，关注的是“失败了吗，打印了什么？”大多数工厂从这里开始；当需要跨运行搜索、每次运行的 token 或成本汇总，或比运行器更长的保留时间时，才超出它的能力。

**起点**：[GitHub Actions 运行日志](https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization)、[E2B 沙箱日志和指标](https://e2b.dev/docs)、[Daytona 沙箱遥测](https://www.daytona.io/docs/en/observability/otel-collection/)、[OpenAI Agents SDK 追踪](https://openai.github.io/openai-agents-python/tracing/)。沙箱产品常通过 OTLP 转发相同数据，这也是通向类型 2 的路径。

**需要核实**：每个运行器产品保留多少天；有些沙箱保留很短（截至 2026-10，Daytona 为 3 天）。

## 类型 2：LLM 与代理追踪平台

**是什么**：围绕代理追踪构建的后端：每次运行是一棵由模型调用和工具调用组成的树，包含 token 成本、提示词和会话，通常还提供评估和数据集。

**工厂何时选择它**：人类需要跨多次运行问“代理为什么那样做？”；复盘运行或人类要比较运行；需要按运行汇总 token 开销。自托管开源产品能让会话记录留在内部。

**类型特征**：接受运行环境 OTel、SDK 包装器或 hook 插件，通常也接受平台推送。按数据量计费，而代理运行包含大量 span（每次工具调用一个），因此按运行而不是按请求做预算。

**起点**：[Langfuse](https://langfuse.com/pricing) 和 [Arize Phoenix](https://phoenix.arize.com)（开源，可自托管）、[LangSmith](https://www.langchain.com/pricing-langsmith)、[Braintrust](https://www.braintrust.dev/pricing)。

**需要核实**：免费层限制、计费单位（trace、span、unit 或 GB；Braintrust 于 2026-03 改为 GB）、哪个套餐开放自托管，以及当前归属。

## 类型 3：通用 APM 与日志后端

**是什么**：用户现有的可观测性技术栈（所有服务的日志、指标、分布式追踪），再加上代理或 LLM 视图。

**工厂何时选择它**：团队已经为其中一个付费；运行需要与应用自身追踪关联（Agent SDK 传播 `TRACEPARENT`，因此运行嵌套在调用方的追踪内）；或已有监控类票据来源从中读取数据。

**类型特征**：运行环境 OTel 直接发送到厂商的 OTLP 端点。按 GB、事件或主机计费，因此工厂的数据量对现有账单可能微不足道，对新账单则可能令人意外。

**起点**：[Datadog Agent Observability](https://www.datadoghq.com/product/llm-observability/)、[Grafana Cloud](https://grafana.com/pricing/)、[Honeycomb](https://www.honeycomb.io/pricing)、[SigNoz](https://signoz.io/pricing/)（开源）。

**需要核实**：代理视图是正式发布还是预览版，哪些运行环境有设置指南，以及免费层的数据量。

## 类型 4：带请求日志的 LLM 网关

**是什么**：运行器与模型提供商之间的代理，记录每个请求和响应，同时提供路由、密钥、预算和缓存。

**工厂何时选择它**：用户想要每次运行的开销上限，或让多个运行器共用一个密钥库，而日志随之附带；或运行环境没有自己的导出能力。它只能看到模型调用，因此要配合类型 2 或 3 来获取工具调用。

**起点**：[LiteLLM Proxy](https://docs.litellm.ai/docs/proxy/logging)（开源，可转发日志到 Langfuse 或 OTel）、[Portkey](https://portkey.ai/pricing)。

**需要核实**：SaaS 的单次请求价格，以及产品是否仍在积极开发（截至 2026-10，Helicone 被收购后进入维护模式）。

## 进一步研究

对照决定这个槽位的问题检查每个候选产品：

1. **运行器或编排器是否已经展示足够信息？** 将人类的需求（跨运行搜索、每次运行的成本、保留时间）与运行页面或沙箱仪表盘提供的内容比较。如果答案是“是”，就明确决定不使用。
2. **代理运行环境如何导出追踪？** 查明运行环境支持五种接入方式中的哪些，产品又接受哪些。确认工具调用以 span 形式到达，以及提示词和工具输出是否需要显式启用。
3. **能否自托管？** 许可证、哪个套餐允许、运行在什么之上。当会话记录必须留在内部时，这点具有决定性。
4. **成本如何构成？** 计费单位、免费层，以及按每次工具调用一个 span 估算的单次运行成本，再乘以每日运行次数。
5. **保留多久？** 各套餐保留的天数，与运行出问题时人类需要回溯多久进行比较。

**到哪里找答案**：厂商定价页面（单位、套餐、保留时间）；厂商针对特定运行环境的集成文档；运行环境自身的监控文档（导出什么、哪些标志仍为测试版）；OpenTelemetry GenAI 语义约定；产品仓库中的许可证和发布活动；厂商 changelog 或博客中的归属变化。

**最容易过时的内容**：免费层限制与价格；测试版和预览版标志（Claude Code 追踪导出、Console 平台推送、厂商代理视图）；归属与维护状态；计费单位；保留天数；GenAI span 名称。
