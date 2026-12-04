# 标准安装文案块

只有一套安装说法，一种措辞。`README.md`、`.changeset/*`，以及 `docs/` 下的每个页面都必须说**这一套**，别无其他。要改就先在这里改，然后再传播出去。

## 优先使用受管理的安装方式

首先介绍能够自行更新的安装方式。只有在智能体没有这类安装方式时，才退回到 skills.sh，并标注为「手动更新」。只有无需用户运行命令就能更新的途径，才称为受管理的安装。若需要一次性开启某项设置，就把说明放在安装命令旁边。不要承诺「即时」更新。

Claude Code 从其官方市场 `claude-plugins-official` 安装。其他所有受管理的途径都从本仓库自己的市场安装，即 `.claude-plugin/marketplace.json` 和 `plugin.json`。这些途径只有在 `plugin.json` 的 `version` 变化时才会重新安装。Release 工作流运行 `npm run version`，将 `package.json` 中的版本复制到该字段，因此用户会在「chore: version skills」PR 合并时收到一个发布版本。

| 智能体 | 安装途径 | 会自行更新吗？ |
| --- | --- | --- |
| Claude Code | `@claude-plugins-official` | 会，默认开启 |
| Codex | `@mattpocock` 市场 | 会，默认在启动时更新 |
| Copilot CLI | `@mattpocock` 市场 | 会，需先一次性设置 `autoUpdate: true` |
| VS Code | Chat: Install Plugin From Source | 会，默认每天更新 |
| Gemini CLI | `gemini skills install`（复制文件） | 不会。Gemini 扩展需要扁平的 `skills/<name>/` 布局 |
| 其他所有智能体 | skills.sh | 不会。运行 `npx skills update`，并重新运行 `add` 获取新增技能 |

来源（2026-10-08）：Codex `core-plugins/src/manager.rs`；Copilot [cli-config-dir-reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference)；VS Code `pluginAutoUpdate.ts`；Gemini `skillLoader.ts`。

还没有人用 Auggie、Droid、Qwen 或 Goose 验证过本仓库，因此在有人验证之前，它们仍使用 skills.sh。

## Claude Code

<canonical-block name="claude-code">

```bash
claude plugin install mattpocock-skills@claude-plugins-official
```

默认自动更新。

</canonical-block>

## Codex

<canonical-block name="codex">

```bash
codex plugin marketplace add mattpocock/skills
codex plugin add mattpocock-skills@mattpocock
```

在启动时自动更新。

</canonical-block>

## GitHub Copilot（CLI 和 VS Code）

使用市场，而不是 `copilot plugin install mattpocock/skills`。Copilot 已弃用直接从仓库安装的方式，且这种方式无法自动更新。`extraKnownMarketplaces` 条目遵循文档中的结构，但还没有人实际运行验证过。

<canonical-block name="copilot">

```bash
copilot plugin marketplace add mattpocock/skills
copilot plugin install mattpocock-skills@mattpocock
```

然后，一次性向 `~/.copilot/settings.json` 加入：

```json
{
  "extraKnownMarketplaces": {
    "mattpocock": { "source": { "source": "github", "repo": "mattpocock/skills" }, "autoUpdate": true }
  }
}
```

在 VS Code 中，运行 **Chat: Install Plugin From Source**，并输入 `https://github.com/mattpocock/skills`。它会每天更新。

</canonical-block>

## Gemini CLI

Gemini 不读取 `.claude-plugin`，且 `--path` 只接受一个分桶。分别安装两个推广桶，恰好就能获得全部推广技能（27 个技能，已于 2026-10-07 验证）。

<canonical-block name="gemini">

```bash
gemini skills install https://github.com/mattpocock/skills.git --path skills/engineering
gemini skills install https://github.com/mattpocock/skills.git --path skills/productivity
```

重新运行这两条命令来更新。

</canonical-block>

## 其他所有智能体，或可编辑文件（skills.sh）

`-a` 用于预选智能体。注释中的每个智能体都在 2026-10-07 运行验证过。优先使用 skills.sh，而非智能体自己的仓库安装器，例如 `amp skill add` 或 `pi install git:…`，因为后两者还会安装 `misc/` 和 `in-progress/`。`npx skills update` 会跳过上次运行 `add` 后上游新增的技能，因此安装文案要求用户重新运行 `add`。

<canonical-block name="other-agents">

```bash
npx skills@latest add mattpocock/skills -a <agent>  # cursor, opencode, devin, windsurf, amp, pi; omit -a to choose
```

安装器询问要获取哪些技能时，请包含 `setup-matt-pocock-skills`。要更新，运行 `npx skills@latest update`；要获取新增技能，则重新运行 `add`。

</canonical-block>

在单独提及某个技能的地方使用单技能形式。`docs/` 页面不使用这个文案块，因为 ai-hero 会在正文上方渲染安装小组件。见 [writing-docs.md](./writing-docs.md)。

<canonical-block name="skills-sh-one-skill">

```bash
npx skills@latest add mattpocock/skills --skill=<name>
```

```bash
npx skills@latest update <name>
```

</canonical-block>

所有地方统一固定写作 `skills@latest`。

## 两条途径互斥

插件是一个受管理、只读、供你订阅的捆绑包。skills.sh 写入的是你拥有并编辑的文件。两者都安装会让用户的每个技能都有两份：务必说明「二选一」。
