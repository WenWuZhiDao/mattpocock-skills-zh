# Git 托管平台

> 调研于 2026-10，不保证仍为最新。用它了解大致方向，然后自行研究当前选项：产品、价格、限制和测试版变化很快。

## 类型

### 一体化平台

Git 托管平台与票据追踪器、充当编排器的 CI 系统、托管运行器打包在一起，共用一条事件流和一套权限模型。一个产品填充 Git 托管平台、票据追踪器、编排器和运行器四个槽位，它的 CI 运行页面通常也覆盖可观测性平台。每个 PR、审查、标签和检查事件既是 webhook，也是原生触发器，因此这类平台的触发器种类最丰富。

**何时选择**：工厂从小规模开始，代码已经存放在那里，或用户想要一张账单和一次登录。这就是 [SKILL.md](SKILL.md) 中“全部使用 GitHub”的设计。厂商也提供自己的代理，它们可能与用户的运行竞争，也可能成为其中的一员。

- [GitHub](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)：默认选项；拥有 Issues、Actions、Apps 和最大的集成生态。
- [GitLab](https://about.gitlab.com/pricing/)：在一个产品中提供 issue、合并请求、CI/CD 和运行器，可选 SaaS 或自管理。

### 套件中的 Git 托管平台

作为更大套件中的一个模块销售的 Git 托管平台，票据追踪器是通过链接和 webhook 连接的兄弟产品（Jira、Azure Boards）。追踪器事件通过第二条流到达，因此编排器需要汇合两个事件来源。

**何时选择**：组织已经在使用这套产品，人类在 Jira 或 Azure Boards 中工作。工厂沿用该追踪器作为人机界面。

- [Bitbucket Cloud](https://support.atlassian.com/bitbucket-cloud/docs/api-request-limits/)：Atlassian 的 Git 托管平台，与 Jira 和 Bitbucket Pipelines 配合。
- [Azure DevOps（Azure Repos）](https://learn.microsoft.com/en-us/azure/devops/integrate/concepts/rate-limits)：在一个组织中提供 Repos、Boards、Pipelines 和 Entra 身份，因此填充全部四个槽位。
- [AWS CodeCommit](https://aws.amazon.com/blogs/devops/aws-codecommit-returns-to-general-availability/)：使用 IAM 身份的纯 Git 托管平台；需配合外部追踪器和 CI。

### 自托管 Git 平台

由用户在自身基础设施上运行的 Git 托管平台，通常与编排器和运行器位于同一网络。运营者设定速率限制，因此上限取决于硬件。它填充的每个槽位，其升级、备份和可用性都由用户负责。

**何时选择**：代码必须留在本地或隔离网络中，用户希望没有按席位费用，或 SaaS API 配额限制了繁忙的工厂。Forgejo 和 Gitea 适合小团队，捆绑 issue 和兼容 GitHub Actions 的 CI；GitLab 自管理版和 GitHub Enterprise Server 适合组织，并保留其 Apps 和服务账号。

- [Forgejo](https://forgejo.org/2026-10-release-v17-0/)：社区治理，轻量，提供 Forgejo Actions。
- [Gitea](https://about.gitea.com/)：轻量，提供 Gitea Actions；也出售托管服务。
- [GitLab 自管理版](https://about.gitlab.com/install/)和 [GitHub Enterprise Server](https://docs.github.com/en/enterprise-server@latest)：在用户自身基础设施上运行完整平台。

### 审查优先与去中心化 Git 托管平台

审查模型偏离分支与 PR 形式的 Git 托管平台：按 commit 组织 patchset 并以标签投票，或在用户运营的节点之间联合仓库。大多数工厂工具假定使用 PR，因此要准备构建更多衔接代码。在 Gerrit 中，自动化检查运行通过机器人账号投 `Verified` 票，人类投 `Code-Review` 票。

**何时选择**：用户团队已经用这种方式审查，或比起生态更看重联合式协作。

- [Gerrit](https://www.gerritcodereview.com/)：以标签投票的 patchset 审查；Android 和 Chromium 的模式。
- [Tangled](https://blog.tangled.org/ci/)：基于 AT Protocol 的 Git 托管，提供堆叠 PR 和自己的 CI 运行器。

### 代理原生 Git 托管平台

以代理为主要作者构建的新型 Git 托管平台：高 commit 吞吐量、以服务端读取代替克隆、按代理归属操作。截至 2026-10，整个类型都处于早期，因此关卡和速率限制可能尚未公布：询问厂商。

**何时选择**：工厂针对一个大仓库并发执行大量运行，克隆时间或 API 限制成为主要瓶颈。在单个仓库的镜像上试用，并保留 GitHub 作为后备。

- [Cursor Origin](https://cursor.com/origin)：出自 Graphite 团队，提供 GitHub 同步，以及带签名的 PR、审查和推送 webhook。
- [GitLab next-gen SCM](https://about.gitlab.com/blog/gitlab-next-gen-scm/)：重建的 GitLab 后端，提供无需克隆的代理 API。

### 供运行使用的 Git 存储

无界面、API 优先的 Git 仓库，可成千上万地创建：有分支、commit 和 diff，没有 PR、审查或关卡。它们填充这个槽位的一半，每次运行为每个仓库签发短期 token。

**何时选择**：运行需要廉价、逐次分配的临时仓库或 fork（每个票据一个 fork、代理的工作状态），而 PR 仍提交到上述类型中的完整 Git 托管平台。

- [Cloudflare Artifacts](https://www.cloudflare.com/product/artifacts/)：Workers 上兼容 Git 的存储；为每项任务 fork 一个基线。
- [Pierre code.storage](https://code.storage/docs)：可贴牌使用的 Git API，提供短期分支。

## 进一步研究

对照以下问题检查每个候选产品：

1. **触发器**：哪些事件（PR 创建、推送、审查提交、添加标签、检查完成）以 webhook 到达编排器？投递是否带签名？
2. **身份**：运行能否以专用机器人或应用身份行动？这让运行可归属，允许自动审查运行批准由另一身份创建的 PR，也决定运行自身的推送是否会触发下一次运行。
3. **关卡**：在用户的套餐和仓库可见性下，是否支持必需检查、必需批准和分支保护？机器人能否列入绕过名单？
4. **速率限制**：所有运行器上的每次运行共享什么 API 配额，以什么为单位（安装、token、用户、工作区），如何扩展？
5. **填充的槽位**：同一产品覆盖了票据追踪器、编排器、运行器和可观测性平台中的哪些？

从一手来源寻找答案：REST API 与 webhook 参考、速率限制页面、定价与套餐对比页面、访问 token 或应用文档，以及 changelog 或发布说明。

最容易过时的内容：测试版和预览版状态（整个代理原生和 Git 存储类型）、速率限制数字、哪个套餐开放关卡，以及收购、关闭和重新开放后的可用性。例如，截至 2026-10，AWS CodeCommit 已重新向新客户开放，而 Bitbucket Data Center 仅以与 Cloud 捆绑的混合许可证销售。

## 持久的陷阱

在设计依赖它们之前，核实每条是否仍然成立。

- **GitHub 的 `GITHUB_TOKEN` 会终止链路。** 内置 Actions token 引发的事件不会启动新工作流运行（`workflow_dispatch` 和 `repository_dispatch` 除外），因此用它推送的运行会悄无声息地阻止下一次运行。从第一天起就给运行配置 GitHub App 身份。
- **关卡通常需要付费套餐。** 截至 2026-10，GitHub 私有仓库中的 ruleset 需要 Pro、Team 或 Enterprise，GitLab 批准规则需要 Premium，Bitbucket 强制合并检查需要 Premium。
- **速率限制按身份计算，机器人类型会改变限制。** 截至 2026-10，GitHub App 安装每小时获得 5,000 次请求，而 `GITHUB_TOKEN` 为 1,000 次；Bitbucket 用户 token 保持基础速率，访问 token 则可以扩展；Azure DevOps 依据访问级别提高机器人的配额。
- **套件追踪器意味着两条事件流。** 编排器自行汇合 Git 托管平台和票据追踪器事件。
