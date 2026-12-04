# 通过运行环境的原生提问工具进行拷问

拷问式会话（`/grilling`、`/grill-me`、`/grill-with-docs`，以及其他技能内部的拷问）以普通聊天文字提问。要求将它们转到运行环境的内置提问 UI（Claude Code 的 `AskUserQuestion`、宿主「提问工具」、结构化或批量问卷模式），不在范围内。

## 为什么不在范围内

这些技能是中立于运行环境的文本。它们运行于 Claude Code、Codex、Copilot、Cursor，以及 skills.sh 能安装到的其他环境；每个环境的提问工具各不相同，甚至没有。技能中点名某个环境的工具，就意味着要么在每个拷问技能中加入针对特定环境的分支，要么让技能只在一个地方正常工作。

提问 UI 也会改变拷问本身。结构化选择器会推动模型生成预设答案的多选题，这与拷问的目的相反：用自己的话回答开放问题，一次处理决策树的一个分支。我尝试过 `AskUserQuestion` UI，不希望这些技能采用它。

如果你更喜欢运行环境的提问工具，请在自己的 `CLAUDE.md` / `AGENTS.md` 中说明（「拷问时通过 AskUserQuestion 提问」）。这是一条针对个人偏好的一行指令，共享技能无需知道它。

## 以往请求

- #19: "grill-me: not always using the question tool"
- #643: "Proposal: Use AskQuestion for structured input during grilling sessions"
- #840: "Use host's question tool for grilling sessions"
- #1107: "Grilling doesn't use Agent's native QA tool OOTB"
- #1152: "Proposal: experimental HTML questionnaire mode for batch grilling"
