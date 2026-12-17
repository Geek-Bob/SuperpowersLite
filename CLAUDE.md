# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目定位

Superpowers Lite 是官方 [Superpowers](https://github.com/obra/superpowers) 的轻量化深度定制版。

**Fork 点：** v5.1.0（2026-04-30）· **当前上游：** v7.0.2（2026-11-03）· **Lite 版本：** `7.0.2-l9` · 裁决台账见 [`UPSTREAM.md`](UPSTREAM.md)

**核心差异：** 计划不再包含实现代码，只包含验收契约。实现者自行 TDD，不走抄代码捷径。**持续跟踪官方上游**——只做优化与简化，每项采纳/拒绝都记入 `UPSTREAM.md`，便于下次增量合并。

**这是技能仓库，不是代码仓库。** 核心产出是 `skills/` 下的 13 个技能（Markdown），无构建、无运行时代码，也不设自动化测试（`npm test` / `cargo test` / `pytest` 在本仓库都不存在）。工作流规则（三路径分类、文档门控、任务分层、审查分流）的权威源是技能文件本身——每会话经 SessionStart hook 注入 `skills/using-superpowers/SKILL.md`，本文件不复述规则，只做指针。

## 硬约束

1. **产出物语言（分层）**：**测试夹具**（test-*.md 等）与**对照层**（6 个英文清单文件，相对官方 diff 0–22、下次同步可直接套 patch）一律英文，保住逐字对照性；**改造层**（其余 7 个，diff≥82，已是翻译交织/重写）用简体中文。技术术语保留英文（TDD、DAG、Produces/Consumes、checkbox）。**英文清单（权威源，无自动化检测，发版前人工核对）**：`verification-before-completion` / `receiving-code-review` / `systematic-debugging` / `dispatching-parallel-agents` / `using-git-worktrees` / `finishing-a-development-branch` 六个 `SKILL.md`，以及 `tests/systematic-debugging/pressure-scenarios/test-*.md`；README 双语。
2. **单一真相源**：工作流行为只在技能文件里改；本文件与 README 只做指针、不复述规则——多副本必然漂移（v6.4.1-l2 发版曾漏同步本文件，即为此故）。
3. **裁决记录**：对官方上游的每项采纳/拒绝都记入 `UPSTREAM.md`，原因比结论重要，否则下次同步会重复争论同一个问题。**只记与官方差异相关的裁决**——自身优化的裁决与过程细节不记（在 git 历史里），台账膨胀即上下文污染。

4. **发版同步**：每次提交发布都要同步 `CLAUDE.md` 与 `README.md` / `README.en.md` 里的事实性陈述——版本行、字节数、技能清单与各技能职责、差异表、台账政策；逐条人工核对。

## 文件索引（按需读，别通读）

- `skills/` —— 13 个技能。流程类：`using-superpowers`（每会话注入，三路径分类与门控）、`brainstorming`（Architectural 需求脑暴与文档产出：蓝图按需 / spec / design）、`writing-plans`（实施计划与任务契约）、执行二选一（`subagent-driven-development` / `executing-plans`）；其余为支撑技能（TDD、调试、代码审查、worktree 等）
- `UPSTREAM.md` —— 上游跟踪台账：判据、逐项裁决 + 原因、同步流程 / 待办、基线
- `README.md` / `README.en.md` —— 面向用户：快速开始、工作流图、与官方的差异、安装方式（插件市场 + 覆盖式）
- `.claude-plugin/` + `hooks/` —— 插件清单（plugin.json + marketplace.json）与 SessionStart 注入器；版本号**七处统一**（plugin.json 为权威源，其余六处：marketplace.json / bootstrap 版本行 / 本文件版本行 / UPSTREAM.md 版本行 / README×2 安装校验针），发版前逐条核对
- `LICENSE` / `NOTICE.md` —— MIT 许可（官方原文）+ 衍生声明
- 设计背景（契约优先 / DAG 分层 / 审查门控分流 / 两条执行路径的分界判据 / Rulings / 指针化派发）：README「与官方的差异」+ 对应技能文件，此处不复述
