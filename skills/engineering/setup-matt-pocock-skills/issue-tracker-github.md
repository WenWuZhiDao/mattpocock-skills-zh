# 工单跟踪器：GitHub

本仓库的工单和规格以 GitHub issue 的形式存在。所有操作都使用 `gh` CLI。

## 约定

- **创建一个 issue**：`gh issue create --title "..." --body "..."`。多行正文用 heredoc。
- **读一个 issue**：`gh issue view <number> --json number,title,body,labels,comments`。
- **列出 issue**：`gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`，配合适当的 `--label` 和 `--state` 过滤器。
- **把 issue 设为某个父 issue 的子 issue**：`gh issue create --parent <parent> ...`，或事后执行 `gh issue edit <parent> --add-sub-issue <child>`（`gh` 2.94+）。旧版 `gh`：`gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`（数据库 id，同下方的**阻塞**）。没有子 issue 功能时，在子 issue 正文顶部写上 `Part of #<parent>`。
- **阻塞**：使用 GitHub 的**原生 issue 依赖关系**，这是规范的、在 UI 中可见的表示。用 `gh issue create --blocked-by <n>,<n> ...` 或 `gh issue edit <child> --add-blocked-by <blocker>` 添加一条边（`gh` 2.94+）。旧版 `gh`：`gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`，其中 `<blocker-db-id>` 是阻塞项的数字**数据库 id**（`gh api repos/<owner>/<repo>/issues/<n> --jq .id`，_不是_ `#number` 或 `node_id`）。依赖关系不可用时，退回在子 issue 正文顶部写一行 `Blocked by: #<n>, #<n>`。当所有阻塞项都关闭时，工单即解除阻塞。
- **统计未关闭的阻塞项**：`gh api repos/<owner>/<repo>/issues/<n> --jq .issue_dependencies_summary.blocked_by`（只计未关闭阻塞项；0 表示可以开始）。`gh issue view <n> --json blockedBy` 也会列出已关闭阻塞项，因此要过滤：`--jq '[.blockedBy.nodes[] | select(.state == "OPEN")] | length'`。
- **对一个 issue 评论**：`gh issue comment <number> --body "..."`
- **应用 / 移除标签**：`gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **关闭**：先用 `gh issue comment <number> --body "..."` 发布说明，再执行 `gh issue close <number>`。对于已经关闭的 issue，`gh issue close --comment` 会丢掉评论，却仍以 0 退出。

从 `git remote -v` 推断仓库，在一个克隆里运行时 `gh` 会自动这么做。

只往用户自己的仓库创建 issue。绝不要往 `mattpocock/skills`（这些技能的来源仓库）创建，除非用户拥有它。在 fork 中，`gh` 可能默认指向上游父仓库，因此在一个会话第一次执行 `gh issue create` 之前，用 `gh repo view --json nameWithOwner` 检查目标；如果不是用户的仓库，就向用户确认。

## Pull request 作为分诊入口

**PR 作为请求入口：否。** _（如果这个仓库把外部 PR 当作功能请求，就设为 `yes`；`/triage` 读取这个标志。）_

当设为 `yes` 时，PR 走和 issue 一样的标签和状态，使用 `gh pr` 的对应命令：

- **读一个 PR**：先执行 `gh pr view <number>`，再执行 `gh pr view <number> --comments`（不在 TTY 中时，`--comments` 只打印评论，不打印正文），diff 用 `gh pr diff <number>`。
- **列出待分诊的外部 PR**：`gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`。
- **评论 / 打标签 / 关闭**：`gh pr comment`、`gh pr edit --add-label`/`--remove-label`、`gh pr close`。

GitHub 在 issue 和 PR 之间共享一个编号空间，所以一个裸的 `#42` 可能是其中任一个，用 `gh pr view 42` 解析，回退到 `gh issue view 42`。

## 当技能说「发布到工单跟踪器」时

创建一个 GitHub issue。

## 当技能说「获取相关工单」时

按上方**读一个 issue**中的方法读取。

## 寻路操作

由 `/wayfinder` 使用。**地图**是一个单一 issue，以**子** issue 作为工单。

- **地图**：一个打了 `wayfinder:map` 标签的单一 issue，持有 Notes / Decisions-so-far / Fog 正文。`gh issue create --label wayfinder:map`。
- **子工单**：一个作为 GitHub sub-issue 链接到地图的 issue（见**把 issue 设为某个父 issue 的子 issue**）。在 sub-issues 未启用的地方，把子工单加进地图正文里的一个任务列表，并在子工单正文顶部放 `Part of #<map>`。标签：`wayfinder:<type>`（`research`/`prototype`/`grilling`/`task`）。一旦被领取，工单就分配给推进的开发者。
- **阻塞**：见「约定」下的**阻塞**。
- **前沿查询**：按地图顺序，列出地图中未关闭、没有 assignee、也没有未关闭阻塞项的子 issue；取第一个。`gh api --paginate repos/{owner}/{repo}/issues/<map>/sub_issues --jq '.[] | select(.state == "open" and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0) | "#\(.number) \(.title)"'`。没有 sub-issues 时，改为从地图的任务列表读取子工单，丢掉任何有 assignee 或 `Blocked by` 行里有未关闭 issue 的工单。
- **领取**：`gh issue edit <n> --add-assignee @me`：会话的第一次写入。
- **解决**：`gh issue comment <n> --body "<answer>"`，然后 `gh issue close <n>`，然后向地图的 Decisions-so-far 追加一个上下文指针（gist + 链接）。
