## 它做什么

`retro` 回顾一次编码[会话（session）](https://www.aihero.dev/ai-coding-dictionary/session)，提出改进智能体**[环境（environment）](https://www.aihero.dev/ai-coding-dictionary/environment)**的建议，使下一次运行更顺利。它读取会话本身的记录，默认是当前会话，也可以是你在会话日志中指向的某一次。它找出智能体遇到困难的时刻，列出候选修复方案，最严重的排在前面。

它改变的是环境，而非代码。无论是智能体交付的 bug、花了二十次[工具调用](https://www.aihero.dev/ai-coding-dictionary/tool-call)才找到的文件，还是评审者漏掉的规则，`retro` 都不直接修复。它问的是仓库里的什么让这些问题得以发生，再提出能在下次防住它们的检查、指针或标准。而且它只提案。在你选中候选方案之前，什么都不会改变。

## 何时使用它

你通过输入 `/retro` 来调用它，智能体不会自行使用它。

当一次会话比应有的更费劲时，在结尾使用它。例如，智能体寻找某个东西花了太久，犯了工具本可发现的错误，或需要却拿不到某些信息。顺利的会话可教的东西很少，发现来自困难的会话。如果你想评判会话产出的代码，请改用 [code-review](https://aihero.dev/skills-code-review)。

## 发现落在哪里

每个候选方案属于一个类别，类别决定修复去哪里：

| 会话中出了什么问题 | 用什么修复 |
| --- | --- |
| 智能体花了很久寻找文件或事实 | 从它已经会读取的文件出发，增加一个**导航指针** |
| 它犯了工具本可发现的错误 | 一项**[自动检查](https://www.aihero.dev/ai-coding-dictionary/automated-check)**：lint 规则、类型、测试、pre-commit hook、CI 任务 |
| 评审者漏掉了需要判断的错误 | 在 `CODING_STANDARDS.md` 中为评审智能体写一条规则 |
| `AGENTS.md` 或 `CLAUDE.md` 很大 | 把行为引导移出去，放进标准或检查 |
| 某次工具调用相对返回结果而言代价太大 | 精简或替换工具 |
| 行为引导文件里满是没有效果的句子 | 删除**空操作（no-ops）** |
| 智能体需要的信息无法访问 | 扩大其访问能力：把开发服务器日志同步写进文件，给予某个服务的只读访问权限 |

核心思想是标准属于**评审者**，而非实现者。实现智能体承受的上下文压力最大，因为它要探索、写代码、调试失败。评审智能体只收到 diff。因此，新规则应放在有空间应用它的地方，也就是评审环节。它绝不放进 [AGENTS.md](https://www.aihero.dev/ai-coding-dictionary/agents-md)，因为该文件无论相关与否，都会加载进每个会话的[上下文窗口](https://www.aihero.dev/ai-coding-dictionary/context-window)。

在 `retro` 写下任何规则前，它会先给违规行为分类。**机械性**违规（禁用 API、导入形式、文件位置规则）会得到确定性检查，因为检查可以失败，标准文件中的一句话却不会。只有 linter 无法约束、真正需要判断的事，才写成散文。如果仓库完全没有护栏，既没有 pre-commit hook，也没有运行 lint、类型检查和测试的 CI 任务，`retro` 会把这一点单列为一个发现。

## 常见问题

**它会自己写 lint 规则，还是等我同意？能接成每次会话后运行吗？**

它会等待。`retro` 只提案。你选中候选方案前，什么都不会改变，因此它不会自行编辑，也不会自动安装 hook。这是有意的。一位用户恰恰是在「被阻拦正常改动的自动 hook 坑过」之后提出了这个要求。决定什么值得成为永久检查需要判断，因此这个技能保持[人类在环](https://www.aihero.dev/ai-coding-dictionary/human-in-the-loop)，并由用户调用。有些用户确实在每次实现运行后使用它。但顺利的会话可教的东西很少，所以每次都运行，主要只会产出无人需要的规则。没有 dry-run 模式。提议的检查和其他代码一样，应先拿仓库试过，再让它阻拦合并。

**这不会让 lint 规则永远堆积下去吗？它会建议删掉某条吗？**

部分会，这也是它最弱的地方。它能删除散文：行为引导文件中的空操作，以及 `AGENTS.md` 或 `CLAUDE.md` 中本应属于标准或检查的行为引导。文件很大时，它会标记这些内容供删除。它依据自己读取的那一次会话来判断，因此每一项都应视为有待通过删除检验的候选，而非定论。它不会审计上个月提议的 lint 规则、hook 或 CI 任务。它只看一个会话，因此无法告诉你某条规则现在是否触发过频，或背后的 bug 是否已经消失。你仍须自己修剪检查。一条不断对正常代码触发的规则，就是应当移除的信号。

**它不会为了填满分类而编造泛泛建议吗？**

这是对它最有力的批评。一位用户发现，「工作一结束，AI 往往就忘了会话中途的挣扎，并编造通用建议来满足复盘分类。」每个候选方案都必须来自会话本身的记录，所以建议是针对那次会话的。这既有好处，也有代价。它很少编出不相关的东西，但可能给这一次会话涉及的事情过高权重。凡无法追溯到某个具体时刻的候选方案，都应丢弃。严重程度排序也应视为草稿，因为安静却昂贵的错误，可能排在吵闹却便宜的错误之后。

**会话很长，现在运行还是重新开始？**

默认情况下，它评审当前会话。这是最佳情形，因为困难还留在上下文窗口里。如果会话已经离开[智能区间](https://www.aihero.dev/ai-coding-dictionary/smart-zone)，先[清空上下文](https://www.aihero.dev/ai-coding-dictionary/clearing)，再让一个全新的 `/retro` 指向会话日志中的上一次会话。

**智能体一直犯同一个错误，我该往 `CLAUDE.md` 加一行吗？**

通常不该，而这也是 `retro` 最常反对的事。`CLAUDE.md` 中的一行会加载进每个会话，削弱文件中其他一切的权重，还会随代码变化而过时。如果错误是机械性的，就用会失败的检查修复。如果需要判断，就放进评审者读取的编码标准。`AGENTS.md` 和 `CLAUDE.md` 应主要放导航指针。出于同样原因，`retro` 不是一个[记忆系统](https://www.aihero.dev/ai-coding-dictionary/memory-system)。它不存储发生了什么，而是改变环境，让错误无法再次发生。

**设置里提到了 `CODING_STANDARDS.md`，但我没有。它从哪来？**

没有哪个技能自带这份文件。某次会话首次发现供评审者使用、需要判断的规则时，`retro` 会提议创建它。你接受后，[code-review](https://aihero.dev/skills-code-review) 就会读取它。你已有的其他标准文档，例如 `CONTRIBUTING.md`，也起同样作用。

**它与 `improve-codebase-architecture` 有什么不同？**

输入不同。[improve-codebase-architecture](https://aihero.dev/skills-improve-codebase-architecture) 只需要代码，寻找对代码的结构性改进。`retro` 需要会话历史，改进智能体工作的环境，而非代码。两者都用，谁也不替代谁。

## 它生效的标志

- 每个候选方案都能回指会话中的具体时刻，而非通用最佳实践。
- 重复错误变成会失败的检查，而 `AGENTS.md` 随时间变短，不是变长。
- 如果检查已经存在但没有接入，发现会要求把它接上，而非提议重建一个。
- 下一次处理同类任务的会话，能更快找到所需的东西。

## 它的位置

`retro` 是主链的最后一步，用来回顾这条链跑得如何：

```txt
grill-with-docs → to-spec → to-tickets → implement → code-review → retro
```

在值得从中学习的一次构建之后运行它，可以留在同一会话，也可以指向那次会话的日志。顺利的构建之后可以跳过。

- [code-review](https://aihero.dev/skills-code-review) 是 `retro` 最常调校的评审智能体。新编码标准放在它的 Standards 轴会读取的地方。
- [writing-for-agents](https://aihero.dev/skills-writing-for-agents) 规定 `retro` 提议的每份行为引导文件和技能的写作风格，`retro` 会在开始前加载它。

不确定当前情境需要哪个技能时，[ask-matt](https://aihero.dev/skills-ask-matt) 会在整套技能间为你导航。
