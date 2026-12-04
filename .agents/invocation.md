# 模型调用型与用户调用型

本仓库中的每个 `SKILL.md` 都是一个技能。区分它们的唯一维度是**调用方式**，即谁能触达它：

- **用户调用型**：**只能由人输入其名称**来触达。在 frontmatter 中设置 `disable-model-invocation: true`（Claude Code），并在 `agents/openai.yaml` 中设置 `policy.allow_implicit_invocation: false`（Codex）。`description` 是**面向人的**：一句由浏览斜杠命令的人阅读的摘要。去掉触发词列表（「当用户说……时使用」）。
- **模型调用型**：可由**模型或用户**触达。这是默认方式：省略 `disable-model-invocation`，并在 `agents/openai.yaml` 中省略 `policy` 块。`description` 是**面向模型的**，保留丰富的触发短语（「当用户想要……、提到……、请求……时使用」），以便触发自动调用。判断一个技能是否应保持模型调用型的检验标准是：_模型能否自主地、有用地使用它？_（复用是抽取一个技能的理由，而不是这个检验标准。）

每个运行环境各自以自己的方式把用户调用型技能排除在模型可触达范围之外，因此除了人以外没有任何东西能触发它，其他技能也不能。用户调用型技能可以调用模型调用型技能，但永远无法触达另一个用户调用型技能。

每个技能还在其 `SKILL.md` 旁边携带一个 `agents/openai.yaml`。它保存 Codex 的 UI 元数据：用于技能选择器的 `interface.display_name` 和 `interface.short_description`，以及对用户调用型技能而言，与 `disable-model-invocation` 配对的 `policy.allow_implicit_invocation: false`。要保持两者同步：一个技能要么在两个运行环境中都是用户调用型，要么都不是。

分桶的 `README.md` 和顶层 `README.md` 把条目分组为**用户调用型**和**模型调用型**。

## 它们之间的依赖

依赖通过明确要求**调用 Skill 工具**并传入技能名来表达（`Call the Skill tool with "grilling"`），而不是深层的 `../other-skill/FILE.md` 交叉引用，也不是留下一个裸的 `/skill` 式提及让模型自行理解。点名工具才会促使它真正触发：大多数运行环境把技能调用作为模型可调用的工具暴露出来，明确写出来比在散文中放一个 `/name` 并期待它被读成命令更可靠。去掉开头的 `/` 也使它更中立于运行环境：单独的技能名不预设任何运行环境的触发语法。共享参考文档存放在拥有它们的技能内部；其他技能通过调用 Skill 工具并传入该技能来触达材料，而不是跨文件夹链接。

这条约定针对的是**实际执行的**指令，即技能自身的步骤要求智能体立刻运行另一个技能。只是向人列出技能供其选择的路由文字（`ask-matt`、分桶 `README.md`）并未调用任何东西，因此保留 `/skill` 式名称作为普通标签。

Skill 工具每次调用只接受一个技能。某一步需要两个技能，就调用两次，而不是一次传两个名字：要明确写出（`Call the Skill tool twice, for "grilling" and "domain-modeling"`），不要写成「传入 X 和 Y 调用它」，后者容易被读成一次调用同时传入两者。

整套约定仅在所指技能是**模型调用型**时成立。用户调用型技能绝不可能通过这种方式触达：根据上述不变量，其他技能都无法调用它，点名给 Skill 工具也不例外。当某一步的前提是用户调用型技能（例如 `setup-matt-pocock-skills`）时，将其表述为要求人类执行的指令：「告诉用户运行 `/setup-matt-pocock-skills`」，绝不要写成 Skill 工具调用。

## 被动与主动的领域工作

仅仅为了词汇而_阅读_ `GLOSSARY.md`，只是一行散文指针，而不是 `domain-modeling` 技能。只有主动的构建与磨砺纪律（质疑术语、边界情形场景、撰写 ADR、就地更新 `GLOSSARY.md`）才是 `domain-modeling`。
