---
"mattpocock-skills": patch
---

`domain-modeling` 现在说明代码继续演进后如何处理 ADR：代码始终是应用实际行为的事实来源；推翻决策时，新建一份 ADR 并点明被放弃的方案，然后删除旧 ADR。移除可选的 Status 字段，因为它会过时（[#822](https://github.com/mattpocock/skills/issues/822)）。感谢 @iKon85。
