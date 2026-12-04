# 对 `misc/` 技能的修改

`skills/misc/` 下的技能（`git-guardrails-claude-code`、`migrate-to-shoehorn`、`scaffold-exercises`、`setup-pre-commit`，以及之后放进这里的任何技能）均已冻结。针对它们的 bug 报告、功能请求和 PR 都会关闭。

## 为什么不在范围内

`misc/` 存放的是我保留着但很少使用的技能。它们不是推广技能：不随 Claude Code 插件发布，没有文档页，我也不会每天使用，所以无法判断一个修复是否正确，也无法察觉它是否破坏了其他东西。按推广技能的同等标准维护它们，成本相同，使用量却只有一小部分。

它们以不再维护的状态保留在仓库里，因为一些人仍然能直接使用。如果某个技能对你不适用，请通过 skills.sh 安装并修复你自己的副本：这些文件归你所有，可以编辑。

如果某个 `misc/` 技能以后重新提升到 `engineering/` 或 `productivity/`，从那时起它就重新属于维护范围。

## 以往请求

- #14: "Potential typo in setup-pre-commit/SKILL.md"
- #301: "`block-dangerous-git.sh` is bypassed by any git global option (e.g. `git -C <dir> push`)"
- #465: "git-guardrails-claude-code documentation is missing benefits over built in Claude code deny rules"
- #898: "git-guardrails-claude-code: hook fails open without jq and misses common git spellings"
