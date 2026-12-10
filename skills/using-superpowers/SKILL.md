---
name: using-superpowers
description: 在开始任何会话时使用 - 建立如何查找和使用技能，要求在生成任何响应（包括澄清问题）之前调用 Skill 工具
---

> **Lite 版本：`7.0.2-l4`**（基于上游 superpowers v7.0.2 · 完整裁决台账见仓库 `UPSTREAM.md`）

<SUBAGENT-STOP>
如果你是作为子代理被派发来执行特定任务，请跳过本技能。
</SUBAGENT-STOP>

<EXTREMELY-IMPORTANT>
任务命中某技能的触发条件，就调用它——先调用，再决定用不用。

判断不了是否命中时，默认调用：读一遍的成本远低于走错流程返工。
</EXTREMELY-IMPORTANT>

## 规则

**在任何响应或操作之前，调用相关或被请求的技能**——包括澄清问题、探索代码库、查看文件之前。调用后发现不适合当前情况，可以不用。

**动手前先分类**——分类所需信息就在下面三行，不必为此加载 brainstorming 正文：

- **Spike** —— 可行性问题、产出是答案 → 汇报结论（不写文档、不留要保留的代码）
- **Bounded** —— 本仓库已有流程的小改动 → 聊天内短设计 → TDD 直接实现 + requesting-code-review
- **Architectural** —— 新子系统、改动他人依赖的接口 → **加载 `superpowers:brainstorming`** 走完整流程 → writing-plans，再在执行交接时二选一：**subagent-driven-development**（每任务派子代理）或 **executing-plans**（内联，最省）

**分类说出口**；三条路径都要**先呈现、停下等用户批准再动手**——呈现设计与随即开工是同一个动作，等于跳过门控。怀疑时走重的那条；中途发现复杂度只升不降。

然后宣告「使用 [技能] 来完成 [目的]」，严格遵循它。技能带检查清单 → **逐项核对**；只为需要独立执行的工作建任务，不为每个 checkbox 建一个。

## 技能优先级

多个技能都适用时，**流程类技能优先**——它们决定怎么做：

1. **流程类**（brainstorming、writing-plans、systematic-debugging）
2. **实现类**（subagent-driven-development、executing-plans、test-driven-development、dispatching-parallel-agents）

「让我们构建 X」→ 先按上面三行分类；Architectural 加载 brainstorming → writing-plans → 执行交接二选一。
「修复这个 bug」→ 先 systematic-debugging，再按需其他。

## 危险信号

这些想法意味着停下来——你正在为自己找借口：

| 想法 | 现实 |
|---------|---------|
| "这太简单了 / 这不算一个任务" | 问题就是任务。命中触发条件就调用。 |
| "我先看看代码 / 先收集点信息 / 先问清楚" | 技能检查在这些动作之前——技能会告诉你怎么探索、怎么问。 |
| "我记得这个技能" | 技能会不断演进。读当前版本，别凭记忆。 |
| "这技能大材小用 / 不需要正式技能" | 简单的事情会变复杂；存在相关技能就用它。 |
| "我先做完这一件事，感觉挺有成效" | 无纪律的行动浪费时间。动手前先检查。 |

## 平台适配

技能正文使用 Claude Code 的工具名。非 CC 平台读对应 reference，含该平台的技能调用方式与工具映射：

- Codex：`references/codex-tools.md`
- Gemini CLI：`references/gemini-tools.md`
- Copilot CLI：核心映射内联于此——`Read/Write/Edit/Bash/Grep/Glob → view/create/edit/bash/grep/glob`，`Skill → skill`，`Task → task`（`read_agent` / `list_agents` 查状态）；其余工具面见 Copilot CLI 文档

## 用户指令

**用户指令始终优先**（CLAUDE.md、AGENTS.md、GEMINI.md、直接请求）> Superpowers 技能 > 默认系统提示。

指令说明的是"做什么"，不是"怎么做"。"添加 X"或"修复 Y"不意味着可以跳过工作流。除非用户明确说了跳，否则不跳。
