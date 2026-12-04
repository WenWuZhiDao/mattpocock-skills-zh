## 它做什么

`implement-spec` 接过一份[规格（spec）](https://www.aihero.dev/ai-coding-dictionary/spec)及其[工单（tickets）](https://www.aihero.dev/ai-coding-dictionary/ticket)，在一次运行中完成整项工作。负责编排的[智能体（agent）](https://www.aihero.dev/ai-coding-dictionary/agent)把每张工单交给一个在独立 git worktree 中工作的实现[子代理（subagent）](https://www.aihero.dev/ai-coding-dictionary/subagent)，把每个完成的分支合并到同一条**集成分支**上，对结果运行 [code-review](https://aihero.dev/skills-code-review)，并解决工单。

它把工单视为**任务图**，而非列表。阻塞边决定哪些工作可以开始，因此任何时刻都有一个**前沿（frontier）**，包含所有阻塞项都已合入的工单，而前沿上的每张工单会同时运行。这正是它与逐张处理工单的区别。节奏由图的形状决定，而非追踪器上的工单顺序。

## 何时使用它

你通过输入 `/implement-spec` 来调用它，智能体不会自行使用它。

| 你的情境 | 该用什么 |
| --- | --- |
| 一份已拆成工单、带阻塞边的规格，想在一次运行中完成 | `/implement-spec` |
| 在自己的[上下文窗口](https://www.aihero.dev/ai-coding-dictionary/context-window)中逐张处理工单，工单之间[清空上下文](https://www.aihero.dev/ai-coding-dictionary/clearing) | [implement](https://aihero.dev/skills-implement) |
| 一份尚未拆成工单的规格 | 先用 [to-tickets](https://aihero.dev/skills-to-tickets) |
| 一小块工作，没有实际的任务图 | 直接用 [implement](https://aihero.dev/skills-implement) |

## 前置条件

- **问题追踪器。** 技能从 [setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills) 配置的追踪器读取工单，并在那里解决工单。尚未配置时，它会停下，让你先运行设置技能，而非自行猜测。
- **带阻塞边的工单**，如 [to-tickets](https://aihero.dev/skills-to-tickets) 所写的那样。没有边，任务图就是平的，所有工单都会同时开始。
- **能在后台运行子代理，并为每个子代理提供 git worktree 的[运行框架（harness）](https://www.aihero.dev/ai-coding-dictionary/harness)。** 这个技能的意义在于同时运行工单，因此在逐个运行子代理的框架上，它只会成为一个更慢的 `implement`。

## 集成分支

所有工作都合入同一条分支。每个实现者都会：

1. 开始前确认自己的 worktree 基于集成分支，
2. 使用 [tdd](https://aihero.dev/skills-tdd) 构建自己的工单，一次一个切片，按红、绿循环推进，
3. 报告完成前，把集成分支的最新提交合并进自己的分支，使最终合入成为快进合并。

是否创建 pull request，由追踪器决定。如果追踪器通过 PR 关闭工作，或你要求一个 PR，技能会在第一次合并后创建草稿 PR。收尾时，它把代码评审报告作为评论发布到 PR，并将其标记为可评审。否则，运行停在集成分支上，每张工单都按追踪器的关闭方式得到解决，因此配合本地 Markdown 追踪器也能完全离线工作。

实现者通过[上下文指针](https://www.aihero.dev/ai-coding-dictionary/context-pointer)（规格、工单、共享探索笔记、先前提交）与编排者沟通，而非粘贴摘要。这样每个子代理的提示词都很小，编排者的窗口也能留出空间容纳任务图。

## 常见问题

**这和我自己对每张工单运行 `/implement` 有什么不同？**

这个技能正是为回答这个问题而存在的。发布前，人们不断构建自己的版本。一位用户描述了需求：他们希望「让子代理实现工单」，而不是「一份规格可能有五张以上工单，却必须逐个创建新会话，让它们一张张实现」。使用 `implement` 时，你是派发者：每张工单一个[会话（session）](https://www.aihero.dev/ai-coding-dictionary/session)，中间清空上下文，并自行跟踪哪些工单已解除阻塞。`implement-spec` 把这项工作交给一个编排会话。代价是你不再逐张阅读工单刚完成的工作，而是在最后评审集成分支。开始前，清空上下文，输入 `/implement-spec`，并附上指向规格的指针（问题编号或文件路径）。小改动若没有实际的任务图，就跳过它，直接用 `implement`。

**它需要 GitHub 吗？我希望它停在分支上。**

现在不需要了。一位喜欢测试版的用户恰好提出过这个问题：「它最后会创建 PR，这需要 GitHub 这样的在线仓库。我希望它能离线做同样的工作，并停在合并了所有工作的分支上。」现在运行会结束于集成分支。只有配置的追踪器通过 PR 关闭工作，或你明确要求时，才会创建 PR。因此，使用本地 Markdown 追踪器时，运行结束后每张工单都已解决，所有工作都合并在分支上。

**它的评审与修复循环跑了几小时，或一直在「修复」尚未实现的工单。**

两者都源于 `code-review` 被放在技能规定的唯一时点之外运行。它按整份规格检查代码，因此只有每张工单都已合入后才有意义。如果中途运行，每张尚未实现的工单都会被视为失败。智能体于是实现那张工单，又触发一轮评审。收尾时，技能运行一次 `code-review`，把所有发现交给同一个修复子代理，但还没有说明修复后何时停止。一位用户报告，一个五张工单的功能「评审与修复循环大约花了四小时」。如果看到第二轮全面评审开始，让它只针对已修复的发现运行定向检查，然后停下。第一次评审发现真实问题是正常的。运行产出的是由评审补完的草稿，不能直接独立交付。

**它像 implement 那样驱动 tdd 吗？**

现在会，最初不会。测试版用户注意到「实现子代理不会继承 /tdd 指令」，因此一从单张工单扩展到整份规格，红、绿循环就停了。现在每个实现者都用 `tdd` 构建自己的工单。它仍没有 `implement` 会话中那样与你交互确认接缝的步骤，因此如果想把接缝定下来，就在规格或工单中写明。

**两个并行实现者撞上了同一个文件，或给同一个东西起了不同的名字。**

Worktree 不会消除冲突，只会把它推迟到合并时。根据工单文字写出的阻塞边，只是在猜每张工单会改哪些文件；处于「代码库不同部分」的两张工单，仍可能共用消息目录、配置注册表或某个类型。每个实现者只能看到自己的工单与共享笔记，看不到对方正在做的工作，因此一位用户的网页端与移动端工单把同一个字符串分别加成了 `blockedSince` 和 `blockedOn`。当前沿上的两张工单会改同一个共享文件时，要么在两者之间添加阻塞边，使其顺序执行，要么在探索笔记中确定每张工单要添加的确切名称。

**阻塞工单始终不启动，即使它的阻塞项已经合并。**

这是 GitHub 上的已知问题。追踪器中的 blocked-by 计数只有在阻塞项*关闭*后才会下降，而工单通常到 PR 合并时才关闭，也就是整次运行结束时。追踪器是初始任务图的正确来源，但在运行中会过时。让编排者自行跟踪哪些工单已合并到集成分支，并据此计算前沿。

**它能替代 Sandcastle 或 AFK 脚本吗？**

不能。人们会这么问，是因为这些技能现在也涉及实现：「Sandcastle 还有用吗？你的技能现在似乎也能处理实现了。」`implement-spec` 让一个智能体在单个框架会话中负责编排，无需基础设施，并允许你观察和引导。对于真正[离开键盘（AFK）](https://www.aihero.dev/ai-coding-dictionary/afk)的工作，确定性循环（[Sandcastle](https://github.com/mattpocock/sandcastle)、shell 脚本、CI 任务）更快、更便宜、更可靠，因为编排决策无需智能体参与。

**工单的关键测试在 worktree 中被跳过，却报告全绿。**

Worktree 只包含 git 跟踪的内容。读取被 git 忽略的测试夹具、本地数据库或凭据的测试，可能在那里悄悄跳过。如果工单的验证依赖未跟踪的材料，让编排者改在主检出目录中运行。

## 它生效的标志

- 只要任务图允许，就有多个实现者同时运行，而非一个接一个。
- 工单在最后一个阻塞项合入集成分支后立即开始，而非等整次运行结束。
- 每张工单的执行轨迹都显示 `tdd` 正在运行，代码出现前先有失败测试。
- 合入集成分支的是快进合并，而非冲突解决。
- 运行结束于同一条分支，每张工单都已解决，只有追踪器需要时才有 PR。

## 它的位置

`implement-spec` 是主链中的构建步骤，作为对每张工单分别运行 [implement](https://aihero.dev/skills-implement) 的并行替代：

```txt
grill-with-docs → to-spec → to-tickets → implement-spec → retro
```

它的邻居是 [to-tickets](https://aihero.dev/skills-to-tickets)，后者声明了它作为任务图读取的阻塞边；以及 [code-review](https://aihero.dev/skills-code-review)，它会在收尾前对集成分支运行这项评审。不确定自己位于哪条流程时，[ask-matt](https://aihero.dev/skills-ask-matt) 是整套技能的路由器。
