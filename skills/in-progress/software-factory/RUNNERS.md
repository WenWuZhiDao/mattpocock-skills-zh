# 运行器

> 调研于 2026-10，不保证仍为最新。用它了解大致方向，然后自行研究当前选项：产品、价格、限制和测试版变化很快。

运行器是**一次性的**：每次运行都从全新的机器开始，不留下任何东西。有五种类型可填充这个槽位。它们主要区别在于谁拥有代理循环，以及谁拥有机器：

| 类型 | 代理循环 | 机器 | 还填充哪些槽位 |
| --- | --- | --- | --- |
| CI 运行器 | 你的，位于 CI job 内 | CI 厂商的，或你的 | 编排器、可观测性平台 |
| MicroVM API | 你的，位于编排器或运行器上 | 提供商的 | 无 |
| 捆绑代理平台 | 厂商的 | 厂商的 | 部分编排器、可观测性平台 |
| 自带 worker | 厂商的 | 你的 | 部分编排器、可观测性平台 |
| 自有 VPS 或容器 | 你的 | 你的 | 无 |

运行器按每次运行选择：审查运行使用便宜的 CI 运行器，实现运行使用 microVM，是一种常见设计。

## CI 运行器

每个 CI job 使用全新的 VM 或 pod，由 Git 托管平台自身的工作流引擎启动；代理 CLI 是 job 中的一个步骤。编排器通过工作流触发器（issue、PR、定时计划、手动派发）启动运行，并发组防止两次运行同时处理同一票据。托管运行器天然是一次性的；自托管运行器通过临时模式实现，每个 job 一个 pod，完成后删除。按分钟计费。

**何时选择**：Git 托管平台是 GitHub 或 GitLab，且每个触发器都是 Git 托管平台事件或定时器：工作流文件就是编排器，运行页面就是可观测性平台，因此一个产品填充三个槽位。

起点：
- [GitHub Actions](https://docs.github.com/en/actions/reference/limits)：全部使用 GitHub 的工厂的默认选项；[定价](https://docs.github.com/en/billing/reference/actions-runner-pricing)。
- [Claude Code GitHub Action](https://code.claude.com/docs/en/github-actions)：作为工作流步骤运行 Claude Code。
- [GitLab 托管运行器](https://docs.gitlab.com/ci/runners/hosted_runners/linux/)：每个 job 一个临时 VM。
- [Actions Runner Controller](https://docs.github.com/en/actions/concepts/runners/actions-runner-controller)：自托管，在用户的 Kubernetes 上为每个 job 创建一个临时 pod。

## MicroVM API

一次 SDK 调用约一秒就能创建隔离的 microVM（厂商称为“沙箱”）；编排器向其中执行命令，或在其中启动代理 CLI。按 vCPU 和 RAM 的使用秒数计费。编排器每次运行创建一个，结束时销毁，并设置超时作为兜底。提供商也出售持久化能力（暂停/恢复、快照、磁盘）；工厂将其用作缓存，运行之间的记忆则保存在票据追踪器、Git 托管平台和编排器中。

**何时选择**：工厂有自己的编排器（服务器、队列），想执行大量短期并行运行，又不想管理机器。比较最长运行时长、并发上限，以及等待模型的时间是否计费：截至 2026-10，Vercel 仅对活跃 CPU 计费，因此等待模型的时间在那里几乎免费。

起点：[E2B](https://e2b.dev/pricing)、[Daytona](https://www.daytona.io/pricing)、[Modal Sandboxes](https://modal.com/docs/guide/sandboxes)、[Vercel Sandbox](https://vercel.com/docs/vercel-sandbox/pricing)。

## 捆绑代理平台

包含运行器的托管编码代理：厂商为每次运行提供全新的 VM 或容器，在其中运行自己的代理循环，并推送分支或 PR。只有分支被保留。运行可以由 Git 托管平台或票据追踪器中的 @ 提及或分配、聊天消息、定时计划或 HTTP 调用启动，因此平台承担了编排器的大部分职责；会话记录视图承担可观测性平台的职责。成本包含在席位或订阅中，或按运行计费。

**何时选择**：用户希望活动部件最少，并且满意该厂商的代理。确认其触发器覆盖用户的票据追踪器。

起点：
- [Claude Code cloud](https://code.claude.com/docs/en/claude-code-on-the-web)，配合[定时任务](https://code.claude.com/docs/en/routines)，支持 cron、API 和 GitHub 事件触发器。
- [Claude Managed Agents](https://platform.claude.com/docs/en/managed-agents/overview)：API 优先；针对某个环境创建运行，并流式传输事件。
- [Codex cloud](https://developers.openai.com/codex/cloud)：每个任务一个容器。
- [Copilot coding agent](https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-coding-agent)：把 issue 分配给 Copilot；其运行器是 GitHub Actions 运行器。

## 自带 worker

捆绑平台保留其代理循环和运行队列，但工具调用在用户托管的 worker 上执行。worker 向厂商发起出站轮询，领取一次运行，执行后退出，与自托管 CI 运行器的形式相同。一次性由用户负责：在 Kubernetes 或 microVM API 下运行 worker，让每次运行获得全新的磁盘。成本是厂商席位或用量费用，加上用户机器的费用。

**何时选择**：用户想要捆绑代理，但运行必须访问私有网络、将数据留在用户机器上，或使用定制硬件。

起点：[Claude Code 自托管环境](https://code.claude.com/docs/en/self-hosted-environments)、[Cursor 自托管池](https://cursor.com/docs/cloud-agent/self-hosted-pool)、[基于 ARC 的 Copilot coding agent](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/coding-agent/customize-the-agent-environment)。

## 自有 VPS 或容器

用户租用或运营的机器，每次运行使用全新的容器（或机器）：机器可能存活数月，容器只存活一次运行。最长运行时长取决于编排器设置的截止时间。一次性通过 `docker run --rm`、带有 `ttlSecondsAfterFinished: 0` 的 Kubernetes Job，或结束时销毁机器来实现；每个缓存都位于下次运行视为可选的路径中。按月固定费用，或按运行秒数计费。

**何时选择**：运行时间长、负载稳定或繁重，每小时成本最关键，或已经有服务器托管编排器。

起点：[Fly Machines](https://docs.fly.io/machines/overview)（[定价](https://docs.fly.io/about/pricing)）、[Hetzner Cloud](https://www.hetzner.com/cloud/) 加 Docker、[Kubernetes Jobs](https://kubernetes.io/docs/concepts/workloads/controllers/job/)。

## 进一步研究

### 决定槽位选择的问题

结合工厂的运行，对照以下问题检查每个候选产品：

1. **编排器如何启动一次运行？** 工作流触发器、SDK 调用、@ 提及、HTTP 调用，或供 worker 领取的厂商队列。它是否适合设计中已经指定的编排器？
2. **最长运行时长和并发上限是什么？** 找出每个套餐的默认超时、上限，以及达到上限时会发生什么。对照设计中最长的运行和最繁忙的突发负载。
3. **成本如何构成？** 按分钟、vCPU 和 RAM 秒数、仅活跃 CPU、每次运行、每席位，还是固定月费？等待模型时是否计费？模型 token 包含在价格中还是额外收费？
4. **如何实现一次性？** 默认全新、临时模式标志，还是编排器自行清理？有哪些持久化功能，设计能否只将它们用作缓存？
5. **运行能访问什么？** 私有网络访问、出站防火墙或允许名单、机密如何到达运行器，以及其他谁能读取它们。
6. **它还填充哪些槽位？** 将它读取的触发器算入编排器覆盖范围，将其运行页面或会话记录算入可观测性平台覆盖范围。

### 到哪里找答案

- 优先看厂商的**限制或配额页面**和**定价页面**，而非产品落地页。
- 创建调用的 **SDK 或 API 参考**：超时、生命周期和网络参数。
- 关于防火墙、允许名单和机密处理的**安全或网络文档**。
- 关于测试版、预览版、正式发布状态，以及套餐限制（Team、Enterprise）的 **changelog 或发布说明**。
- 对 CI 运行器，查看 Git 托管平台的**计费文档**。

### 最容易过时的内容

- **价格和免费额度。** 截至 2026-10，GitHub 曾宣布对自托管运行器按分钟收费，随后又推迟。
- **测试版、预览版和抢先体验状态**，以及哪些套餐开放某项功能。截至 2026-10，Claude Managed Agents 和 Claude Code 自托管环境都处于测试版。
- 各套餐的**默认超时和最长运行时长**。
- 捆绑平台的**触发器集成**：哪些票据追踪器和聊天工具可以启动运行。
- **启动时间**，这是厂商的说法；如果它重要，就实际测量。

上述类型特征（谁拥有循环、谁拥有机器、填充哪些槽位）变化缓慢；比起这里的任何数字，更应信任它们。
