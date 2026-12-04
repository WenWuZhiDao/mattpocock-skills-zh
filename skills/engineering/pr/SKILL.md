---
name: pr
description: "撰写 PR 正文时使用。"
metadata:
  credits:
    skill: show-me
    author: Dex Horthy
    organisation: Humanlayer
    url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

使用以下模板撰写 PR 正文：

```markdown
## Summary

<diagram, diff-sketch, or tree>

## Evidence

- **Before:** <screenshot/output/failing test run>
  **After:** <screenshot/output/passing test run>

## Merge Danger

**Door:** <one-way or two-way>

<optional: description>

**Blast Radius:** <one-word description>

<optional: potential ramifications of merge>
```

## 各节

跳过所有开场白，保持文字简短。使用 `GLOSSARY.md` 中用户的领域语言。

### Summary（摘要）

选择能把关键点说清的最小视图。

- 用伪代码展示逻辑或算法：

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- 用调用树展示运行时控制流：

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- 用组件树展示 UI 结构，包括重要的状态和模块边界：

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- 用一棵浅层文件树展示文件职责或大范围重构：

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

- 用 Mermaid 展示组件交互、控制流或数据流：

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

- 当重点在于什么发生了变化、而周围结构已经存在时，使用 `diff`。让 diff 的形状贴合主题。

对于组件变化：

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

对于文件布局变化：

```diff
 src/
 ├── commands/
+│   └── show-me.ts       # expands the slash command
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

对于调用树或调用栈变化：

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

对于状态或控制流变化：

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- 当大部分内容都是新的、删去上下文会隐藏归属或顺序，或者用户需要一份可复制的目标结构时，展示整个代码块：

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

#### 指南

将每个可视图放在它所支撑的短文旁边。只保留回答用户当前问题，或解决当前讨论点的选项所需的调用、文件、props、状态和边界。

可以只用其中一种，也可以用几种，但通常不会全部用到。自行判断，不要让用户应接不暇。

### Evidence（证据）

提供改动有效的具体证据。展示改动前后。

当环境支持截图且改动是视觉上的，截图是 S 级证据。

基于执行的证据是 A 级，例如测试结果、控制台输出。用伪代码展示那个先失败、后通过的具体测试。

### Merge Danger（合并风险）

描述它是单向门还是双向门。双向门可以走回来，单向门不行。回滚成本低的 PR 风险较低。涉及破坏性操作或难以逆转的决策的改动属于单向门。

影响范围是这个 PR 引入的改动可能造成的影响或波及范围。考虑所有可能，例如布局偏移、破坏使用方、移动端响应式问题等。
