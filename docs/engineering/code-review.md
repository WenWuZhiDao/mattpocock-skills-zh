## 它做什么

`code-review` 从两个轴审查你的工作树与指定固定点（一个提交、分支、标签、`main`、`HEAD~5`）之间的 diff。**标准（Standards）**问的是代码是否遵循本仓库写代码的方式。**规格（Spec）**问的是代码是否实现了原始 issue 或[规格（spec）](https://www.aihero.dev/ai-coding-dictionary/spec)要求的内容。每个轴在各自独立的[子代理（sub-agent）](https://www.aihero.dev/ai-coding-dictionary/subagent)中运行，互不接触对方的推理。

这两个维度从不合并，也从不重新排名。报告在结尾给出*每个维度各自*的最严重问题，并拒绝在二者之间指定一个总冠军，因为一处改动可能通过一个维度而未过另一个：遵循了每一条约定却实现了错误的东西，就通过标准而未过规格；恰好做到了[工单](https://www.aihero.dev/ai-coding-dictionary/ticket)所要求的却破坏了仓库约定，则反之。一个混合的裁决会让通过的维度替未过的那个维度打掩护。

## 何时使用它

输入 `/code-review`，或者当你要求评审某个分支、某个 PR、进行中的工作，或任何「自 X 以来」的内容时，代理会自动使用它。

| 你的情境 | 使用 |
| --- | --- |
| 差异已存在，你想知道它是否构建得当*并且*是不是要做的对的东西 | `code-review` |
| 你想在差异里搜捕 bug：空指针路径、竞态、差一错误 | Claude Code 自带的评审，而非这一个（见下文的名称冲突） |
| 什么都还没写，而你想以测试先行的方式来写 | [tdd](https://aihero.dev/skills-tdd) |
| 需要构建一整份规格，包含评审 | [implement](https://aihero.dev/skills-implement)，它自己会调用本技能 |
| 是整个代码库都漂移了，而非单个差异 | [improve-codebase-architecture](https://aihero.dev/skills-improve-codebase-architecture) |
| 有东西坏了，而你不知道原因 | [diagnosing-bugs](https://aihero.dev/skills-diagnosing-bugs) |

你必须提供那个固定点。如果你不提供，技能会向你索要而非猜测；随后它会检查该 ref 能否解析、差异是否非空，然后才派生任何东西，这样一个打错的分支名会在你眼前失败，而不是在两个子代理内部失败。

## 前置条件

标准维度什么都不需要。它读取仓库所记录的一切（`CODING_STANDARDS.md`、`CONTRIBUTING.md` 之类），当仓库什么都没记录时则退回到一个内置基线。

规格维度需要存在一份规格且可被找到。它按此顺序查找：

1. 提交消息中的 issue 引用（`#123`、`Closes #45`、GitLab 的 `!67`），通过追踪器文档获取。
2. 你作为参数传入的路径。
3. `docs/`、`specs/` 或 `.scratch/` 下与分支名或功能名匹配的规格文件。
4. 询问你。

第 1 步依赖 [setup-matt-pocock-skills](https://aihero.dev/skills-setup-matt-pocock-skills) 写出的追踪器文档。没有它，只要你直接给出路径，这个轴仍可工作。如果完全没有规格，就跳过 Spec 子代理，报告「no spec available」，而非编造需求。

## 两个维度

| | 标准 | 规格 |
| --- | --- | --- |
| 问题 | 是否构建得当？ | 是不是要做的对的东西？ |
| 读取 | 仓库所记录的标准，外加坏味道基线 | 发起它的 issue 或规格 |
| 报告 | 有据可查的违规（可为硬性），以及坏味道（永远是判断题） | 缺失或部分实现的需求、范围蔓延、实现错误的需求 |
| 每条发现都引用 | 标准文件及其规则，或指名的坏味道加上代码块 | 规格中的那一行 |

一个不了解你标准的通用评审技能，正是这套设计力图避免的东西，它会标出你代码库中刻意为之的部分，又漏掉你代码库实际依赖的不变量。所以仓库自身的文档是标准维度上的[一手来源](https://www.aihero.dev/ai-coding-dictionary/primary-source)，且**仓库始终优先**。

**坏味道基线**是其下的底线：出自《重构》第 3 章的十二种 Fowler 代码坏味道：神秘命名、重复代码、依恋情结、数据泥团、基本类型偏执、重复的 switch、霰弹式修改、发散式变化、夸夸其谈通用性、过长的消息链、中间人、被拒绝的遗赠。每一种都是带标签的启发式（「可能的依恋情结」），从不是硬性违规，且每一种都表述为*它是什么*→*如何修复*，因此一条发现附带一个动作而非一句抱怨。凡是你的 linter 已经强制执行的，两个维度都会跳过。

## 常见问题

**它和 Claude Code 自带的 `/code-review` 冲突了。我该怎么办？**

这是这个技能最常被报告的问题，尚未修复。Claude Code 自带的 `/code-review` 做的是另一件事：它在 diff 里找 bug，而这里检查规格符合性和仓库标准。安装这套技能后，两者必有一个胜出，取决于安装方式：

- **插件市场。** 每个技能都带 `mattpocock-skills:` 前缀，内置技能则很难通过不带前缀的名称触达。
- **普通技能安装。** 本地文件优先，这个技能遮蔽内置技能。

一种办法是彻底移除 Claude Code 的内置技能。这能节省大量[上下文](https://www.aihero.dev/ai-coding-dictionary/context)，冲突也不再重要。遮蔽本身也可视为 Claude Code 的[载体](https://www.aihero.dev/ai-coding-dictionary/harness) bug（技能作者应当能自由命名），因此另一种办法是重命名本地副本。`npx skills update` 会撤销 frontmatter 编辑或目录重命名。用户报告的持久变通方案是把技能 fork 成新名字，并从受管集合中去掉 `code-review`。记下 fork 所基于的提交，之后手工重新同步。

**它的子代理不断重新调用 `/code-review` 并派生出更多代理。**

已知的开放 bug，被数人在不止一个载体中复现。标准与规格提示词并未禁止委派，所以一个子代理可以重新发现该技能并再度扇出。一份报告达到了 50 多个代理。人们在 fork 上采用的修复是往两份子代理简报末尾各追加一行：「不要调用 `/code-review` 或派生额外代理；直接执行本次评审。」有些人更愿意在载体层面处理，好让每个技能都继承这道防护。二者都还未进入已发布的技能。如果你无人值守地运行它，请盯着代理数量。

**我应该在编写这段代码的同一次[会话](https://www.aihero.dev/ai-coding-dictionary/session)里运行它吗？**

倾向于开一个新的。正如一位读者所说：「同一份上下文评审自身不是评审，而是带斜杠命令的确认偏误。」编写会话里做评审的代理持有塑造了代码的每一个假设，而那恰恰是独立评审者不会拥有的上下文。这也是为什么人们要求一个不带内置评审步骤的 [implement](https://aihero.dev/skills-implement)，它把评审跑在刚写完那份差异的同一次会话里。从一个干净的会话中亲自调用 `/code-review` 才是诚实的版本。

**每个工单之后，还是在最后一次性做？**

两者都行，技能不替你决定。逐工单能让每份差异小到足以让规格维度有一份清晰的规格可对照，这正是 `implement` 采用的模式。批到分支末尾则能抓住逐工单各次评审都漏掉的工单之间的交互。如果拿不准，就逐工单评审，并在最后针对分支起点跑一遍收尾。

**我能信任这些发现吗？**

不核实就不能。子代理的输出是假设而非证据。某个团队报告了十几处破坏性改动，而基于散文的评审都放行了。技能是把两份报告逐字或稍加清理地汇总，而非逐条对照文件重新核实，所以一条发现可能引用错误的位置或夸大某个影响。行动之前，先读每条发现上的引用。每条发现都被要求携带一个引用（一条标准规则、一种坏味道加上其代码块，或一行规格），正是这一点让此事根本可核。

**为什么我每次运行它都会发现新问题？**

因为修复会创造新的暴露面，也因为标准维度中判断题的那一半在多次运行之间并非确定性的。一位读者把这个循环讲得很直白：「/code-review 和 /improve-code-architecture 每次都能找出新东西。我实现修复、重跑这些技能，一次又一次。」不存在收敛保证。把一次评审当作一份线索清单，处理那些背后有引用规则的，然后停手。不要循环运行直到它干净地返回，因为它不会。

**它评审我未提交的工作吗？**

会。它会评审从指定固定点的 merge-base 起的一切：提交、已暂存和未暂存的改动，以及 git 未忽略的新文件。工作树中无关的编辑也会被评审，因此请先把它们 stash。

## 它生效的标志

- 遇到坏的 ref 或空差异时，它会在派生任何子代理之前就拒绝开始。
- 报告以 `## Standards` 与 `## Spec` 下的两个独立区块到达，而非一份合并的清单。
- 每条标准发现都指名你仓库某个文件里的一条规则或十二种坏味道之一，并引用代码块；每条规格发现都引用规格中的一行。
- 收尾摘要给出每个维度各自的最严重问题，并拒绝挑选一个总冠军。
- 在无可用规格时，规格区块如实说明，而非罗列它从代码推断出的需求。

## 它的位置

`code-review` 是构建链靠近末尾的评审步骤：`grill-with-docs → to-spec → to-tickets → implement → code-review → retro`。它也可独立用于你指向的任何分支或 PR。

- [implement](https://aihero.dev/skills-implement) 是最近的邻居。它驱动构建，并在提交前调用本技能作收尾评审。[implement-spec](https://aihero.dev/skills-implement-spec) 则对整个集成分支做一次同样的评审。
- [retro](https://aihero.dev/skills-retro) 在它之后运行，并调校它。当会话显示评审漏掉某类错误时，`retro` 会提议增加检查，或增加 Standards 轴随后会读取的 `CODING_STANDARDS.md` 规则。
- [pr](https://aihero.dev/skills-pr) 在已评审的工作提交 PR 时撰写正文。
- [to-spec](https://aihero.dev/skills-to-spec) 和 [to-tickets](https://aihero.dev/skills-to-tickets) 产出 Spec 轴据以检查的文档，因此模糊的规格会使这个轴也模糊。
- [improve-codebase-architecture](https://aihero.dev/skills-improve-codebase-architecture) 是面向整个代码库的对应技能，因为本技能只看一个 diff。

当你不确定情境需要哪个技能时，[ask-matt](https://aihero.dev/skills-ask-matt) 会在整套技能之间为你路由。
