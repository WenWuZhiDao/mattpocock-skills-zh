# 贡献指南

每个 issue 都按 [`SCOPE.md`](./SCOPE.md) 中的标准评判。请先阅读它。

## 各类请求应去哪里

| 你的情况 | 去哪里 |
| --- | --- |
| 技能中的 bug | [Bug issue](https://github.com/mattpocock/skills/issues/new?template=bug.yml) |
| 对现有技能的修改 | [想法或反馈 issue](https://github.com/mattpocock/skills/issues/new?template=idea.yml) |
| 一个问题，或「如何……？」 | [Discussions：Q&A](https://github.com/mattpocock/skills/discussions/categories/q-a) |
| 新技能的想法，或想贡献一个技能 | [Discussions：Ideas](https://github.com/mattpocock/skills/discussions/categories/ideas) |
| 支持另一种运行环境或问题追踪器 | 先阅读 [`.out-of-scope/`](./.out-of-scope)，再前往 [Discussions：Ideas](https://github.com/mattpocock/skills/discussions/categories/ideas) |

只有协作者可以提交 pull request，因此请在 issue 中描述修复方案。

## 用 AI 撰写的 issue

欢迎智能体协助，但 issue 是你发布的，因此你要为它负责：

- **一个 issue 只处理一个问题。** 一次会话中的多个发现应拆成多个 issue，或不提交。
- **简短。** 如果一屏放不下，就删减。
- **复现优先。** 先写展示问题的步骤，再写分析。
- **不要粘贴规格。** 不要附上完整的提案、计划或重写的 `SKILL.md`。描述问题即可，修复方案由我们设计。
- **这里不接收你自己项目的 issue。** 如果智能体把你项目的规格或票据提交到这里，它找错仓库了。请在你的项目中运行 `/setup-matt-pocock-skills`。
