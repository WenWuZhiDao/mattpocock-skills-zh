# 防止子智能体递归调用技能的护栏

技能不会加入防止子智能体递归调用技能或派生嵌套智能体的护栏（例如 `/code-review` 的子智能体重新调用 `/code-review`，或 `/research` 智能体派生另一个智能体）。要求加入叶子智能体指令、深度限制或「不要调用此技能」之类的语句，不在范围内。

## 为什么不在范围内

阻止子智能体无限循环应该是运行环境的责任，而非技能的责任。运行环境决定子智能体能触达哪些工具和技能，以及能嵌套多深，因此在环境中设置的限制能一次约束所有技能。写进某个技能散文中的护栏只能覆盖该技能，每次运行都消耗词元，而且仍依赖模型选择服从。

如果子智能体无界递归或扩散，请向运行环境报告。

## 以往请求

- #530: "research skill: spawned background agent can recursively re-spawn another agent (uncontrolled nesting)"
- #573: "code-review sub-agents recursively invoke /code-review and fan out"（PR #1186，"code-review: make the Standards and Spec sub-agents leaf reviewers"，已关闭）
