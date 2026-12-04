# 为避开运行环境内置命令而重命名技能

不会因为某个运行环境提供了同名内置命令或技能（`/prototype`、`/research`、`/code-review` 等）就修改技能名。为避免冲突而请求重命名技能或添加别名，不在范围内。

## 为什么不在范围内

运行环境不断添加内置功能，各自又有自己的命名。每当 Claude Code、Copilot、Devin 等某个环境采用了我们已经使用的名字就去重命名，意味着不断追逐变化的目标，每次还要打破所有用户的肌肉记忆和技能间的所有交叉引用。

运行环境如何解析同名的两个东西，是运行环境的行为，而非技能的行为。无论哪种情况，技能文本都是正确的。

解决办法是带命名空间调用。Claude Code 插件会把每个技能暴露在插件名下，因此你始终可以明确调用我们的技能：

```
/mattpocock-skills:research
/mattpocock-skills:code-review
```

如果通过 skills.sh 安装，文件属于你：可以在自己的副本中重命名文件夹和 `name:` 字段。

如果运行环境完全不允许你调用带命名空间或已重命名的技能，请向该运行环境报告。

## 以往请求

- #423: "/code-review shadows Claude Code own review skill"
- #483: "/code-review name clash with Claude Code built-in"
- #857: "Rename the research skill to avoid conflict with Copilot's built-in /research command"
- #1019: "Shorthand `/prototype` conflicts with hidden new Claude Code built-in skill `/prototype`"
- #1037: "Skill name overlap with devin cli inbuilt commands"
