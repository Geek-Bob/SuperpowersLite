<div align="center">

# ⚡ Superpowers Lite

> **DAG 分层并行 · 审查门控分流 · 强制 TDD · 判据驱动的减法**

[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Based on](https://img.shields.io/badge/based%20on-Superpowers%20v5.1.0%20%E2%86%92%20v7.0.2-8A2BE2?style=flat-square)](https://github.com/obra/superpowers)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](https://github.com/Geek-Bob/SuperpowersLite/pulls)

<br>

[🇬🇧 **English**](./README.en.md)

</div>

---

> 🎯 官方 Superpowers 的轻量化深度定制版，**持续跟踪上游**。不是"精简版"，是**按明确判据做取舍**的工程工作流：能并行的并行，该省的省，漏检真实损耗的地方一步不减。

---

## 📖 目录

- [💡 为什么是 Lite](#-为什么是-lite)
- [🚀 快速开始](#-快速开始)
- [🔄 工作流](#-工作流三路径分档)
- [📋 与官方的差异](#-与官方的差异)
- [🧪 减法与机械守护](#-减法与机械守护)
- [📂 技能清单](#-技能清单)
- [🔧 备选：覆盖式安装](#-备选覆盖式安装)
- [📜 许可](#-许可)

---

## 💡 为什么是 Lite

四个关键词：**分层并行 · 门控分流 · 强制 TDD · 判据驱动的减法**。

- **DAG 分层并行**——Produces / Consumes 自动建依赖图，同层任务并行、跨层串行。官方明确禁止并行派发实现者
- **审查门控分流**——spec-review 永远跑；code-review 只在交付物含可执行代码时跑。审查一轮跑透，finding 一次修完，逐条核对处置
- **强制 TDD + 进度持久化**——实现者真走 Red → Green → Refactor；进度实时写进受 git 跟踪的计划文件，会话结束不丢
- **判据驱动的减法**——每一处删改都对得上判据，并记入 [`UPSTREAM.md`](UPSTREAM.md)。删的是防傻步骤，不是质量关卡

### ⚖️ 判据：冲突时取靠前的

**减少不必要的流程 → 减少 token → 高质量交付 → 最少代码 / 能复用就复用 → 避免过度设计 → 减少人确认**

第 6 条兜底决胜，并强制每个改动量出"用户要回几次"；**高质量排在它之前**——人的时间比 token 贵，但不比交付质量贵。完整判据与逐条理由见 [`UPSTREAM.md`](UPSTREAM.md#判据)（权威源）。

---

## 🚀 快速开始

**已装官方 superpowers 先卸载**（两者同名互斥，不卸会冲突）：

```bash
claude plugin uninstall superpowers
```

**两步安装：**

```bash
claude plugin marketplace add https://github.com/Geek-Bob/SuperpowersLite.git
claude plugin install superpowers@superpowerslite
```

装完即用：13 技能 + 每会话自动注入中文引导（SessionStart hook）。升级用 `claude plugin update superpowers`。

**验证装对了：** `claude plugin list` 显示 `superpowers@superpowerslite`（enabled）；开新会话开头有中文 superpowers 引导；提需求时 Claude 先宣告路径分类（Spike / Bounded / Architectural）再动手。

> 市场地址必须用完整 HTTPS URL——`Geek-Bob/SuperpowersLite` 简写形式走 SSH clone，未配 host key 的机器会失败。想保留官方插件主体的，见[文末备选方式](#-备选覆盖式安装)。

**改了这个仓库？** 唯一验证命令是 `bash tests/smoke.sh`（纯文件断言、零依赖，失败 exit 1）。这里没有 `npm test`——技能仓库，无构建、无运行时代码。

---

## 🔄 工作流：三路径分档

所有需求**动手前先分类**（分类规则在每会话注入的 `using-superpowers` 里，轻路径不必加载 `brainstorming` 正文），路径名固定为 **Spike** / **Bounded** / **Architectural**。分类必须说出口，怀疑时走重的那条，中途发现复杂度只升不降。

| 路径 | 判定 | 产出 | 终点 |
|------|------|------|------|
| **Spike** | 可行性问题（"能不能…"、"糙一点没关系"），产出是**答案**而非要保留的代码 | 问题 + 试探方案（2-3 句话） | 汇报结论（不写文档、不留代码） |
| **Bounded** | 本仓库**已有流程**的小改动（加 flag、小端点、单文件修复） | 聊天内短设计 | TDD 直接实现 → 按交付物分流审查 |
| **Architectural** | 新项目、新子系统、重构组件拼装、改他人依赖的接口 | 书面 spec + 计划 | writing-plans → 执行二选一 |

> 🎚️ **门控是阶段级授权：** 对话层批准只允许写 spec；书面 spec 批准才解锁 writing-plans；一次回复只批准当前呈现的那个阶段。**三条路径都要先呈现、停下等批准再动手**——呈现设计与随即开工是同一个动作，等于跳过门控。

```mermaid
flowchart TD
    R["需求"] --> B{"动手前分类<br/>（分类必须说出口）"}
    B -->|"可行性问题"| SP["Spike：问题 + 试探方案<br/>🛑 确认 → 汇报结论<br/>不写文档、不留代码"]
    B -->|"已有流程的小改动"| BD["Bounded：聊天内短设计<br/>🛑 确认 → TDD 实现<br/>→ 按交付物分流审查"]
    B -->|"新项目 / 新子系统 /<br/>改他人依赖的接口"| AR["Architectural：加载 brainstorming<br/>🛑 确认设计 → 写 spec"]
    AR --> WP["writing-plans<br/>契约优先 + DAG 分层"]
    WP --> G1["🛑 确认计划 + 选执行方式"]
    G1 -->|"要上下文隔离 / 计划长"| SDD["SDD：每任务派子代理<br/>分层并行执行"]
    G1 -->|"任务少、计划够细，最省"| NAT["Native 内联：本会话亲自<br/>逐任务实现"]
    SDD --> GATE{"审查门控"}
    NAT --> GATE
    GATE --> FIN["finishing：分支收尾"]
```

```mermaid
flowchart LR
    GATE{"审查门控"} --> SR["整体 spec-review<br/>（需求侧：永远跑）"]
    GATE --> CD{交付物含<br/>可执行代码？}
    CD -->|"是"| CR["整体 code-review<br/>只审代码部分"]
    CD -->|"否（纯文档 / 技能）"| FIX
    SR --> FIX["两侧 finding 汇成一张清单<br/>ONE fix：一次修完<br/>→ 逐条核对处置"]
    CR --> FIX
    FIX -->|"核对通过"| FIN2["finishing：分支收尾"]
    FIX -.->|"仅「本次修复引入」的缺陷<br/>可开第二轮（上限 2）"| FIX
```

**两条执行路径的分界：** 要不要**上下文隔离**（每任务全新子代理，不背前序任务的上下文）× 计划有多长 × 任务数 × 出错上线的代价。任务数 ≤3–4 或计划本身不长时，内联更划算——派发次数少，省下的启动开销大于隔离收益。两者前提相同（任务基本独立），紧耦合任务两条路都不适用。

任务级细节（Per-Task 流程、进度持久化、禁止事项）见 `skills/` 对应技能文件——**工作流规则的权威源是技能本身**，本 README 只做指针。

---

## 📋 与官方的差异

对照基线是**官方 v7.0.2**（2026-11-03），不是 fork 点。逐项实测，裁决与原因见 [`UPSTREAM.md`](UPSTREAM.md)。

### 仍然存在的差异

| # | 官方 v7.0.2 | Lite |
|:--:|-------------|------|
| ⚡ | **明禁并行**："Never dispatch multiple implementation subagents in parallel" | DAG 分层：同层并行、跨层串行（并行硬顶 20） |
| 👀 | 每任务派 task-reviewer + fix loop 5 轮（第 4–5 轮还要升模型） | 任务级只有任务自审；末尾**整体审查一轮** + 逐条核对处置 |
| 🚦 | 两侧审查都跑，不看交付物 | **按交付物分流**：spec-review 必跑，code-review 仅当含可执行代码 |
| 🧪 | TDD 条件式——"following TDD **if task says to**" | 强制加载 TDD 技能，Red → Green → Refactor |
| 💾 | ledger 在 plan workspace（scratch，`git clean -fdx` 会毁） | Edit **计划文件 checkbox**，受 git 跟踪，是唯一持久化真相源 |
| 🔧 | fix loop 第 1–3 轮 **resume 同一个实现者** | 换**新实现者** + 原始任务上下文 + finding 清单，ONE fix 一次修完 |
| 🏗️ | 审查检查项到 Architecture 节为止 | 加**文件级**检查：文件职责 / 可测试性 / 结构合规 / 文件膨胀 |
| 🎨 | Visual Companion：浏览器 tab 展示 mockup，需跑 `server.cjs`（官方 6.0.0 起有 per-session key） | ASCII 框图交互 → Mermaid 正式图 + classDiagram 契约图，**零脚本**——代价是失去浏览器可视化界面 |
| 🈶 | 英文 | 改造层简体中文；对照层保留英文原文，官方更新可直接套 |

### 官方已同向——这些不再是差异

诚实披露：Lite 先走一步的几项，官方后来也走到了同一处。继续把它们算作"Lite 优势"是不准确的。

| 机制 | 官方走到 | 说明 |
|------|---------|------|
| 计划记录决策而非代码转录 | v6.4.2 | Lite fork 时自研。**Lite 更严**——官方仍允许签名 + 算法 body，Lite 步骤只写测试描述与验收标准 |
| Interfaces / Produces / Consumes 块 | v7.0.2 已有 | 双方都有。**Lite 用它自动分层**；官方有块但禁并行 |
| 三路径工作量分类 | v7.0.0 | Lite fork 前自研，官方晚半年走到同一处 |
| 文档自审一轮 + 删两个孤儿审查模板 | v6.4.2 / v7.0.0 | 同向。Lite 2026-09-30 独立走到，两个模板都已删 |
| Proportion 自审 · 步骤判据「恰好一个合理实现」 | v7.0.2 | **Lite 反向采纳官方**（2026-12-07）——跟踪是双向的 |

---

## 🧪 减法与机械守护

减法不是"感觉更清爽"，是量出来的：

| 项 | 数字 |
|---|---|
| 技能数 | **13**（官方 15） |
| 最大技能文件 | **14,953 bytes**——Claude Code 压缩后重附技能截断在 20,000，超出部分整会话丢失 |
| Architectural 全程用户确认 | **4 次**（实测；原 8–10 次） |
| 辅助脚本 | **0**——上下文阻断靠规则（指针化派发 + 子代理自跑 git diff），不引入脚本自身的缺陷 |
| 机械断言 | `bash tests/smoke.sh` **7 类** |

**smoke 守的是人读不出来的东西**：frontmatter 合法 / 文件引用存在 / 技能引用可解析 / 语言分层 / 测试场景不在 `skills/` / **跨文件控制流一致** / **版本号七处一致**。后两类来自真实故障——审查门控的顺序矛盾曾让 code-review 整轮被静默跳过（两处规则从不同时被读，人读发现不了）；发版漏同步版本号也发生过。每条断言都做过**负向验证**：先确认它能捞到旧版本，不会失败的断言等于没有断言。

其余靠规则守住的成本上限：**并行硬顶 20**（确定性上限比散文劝诫可靠）、**`FIX_BASE..HEAD` scoped diff**（修复后的核对只看这个窗口，不重审全量）。

---

## 📂 技能清单

| 技能 | 改动 |
|------|------|
| `using-superpowers` | 🔴 每会话注入的引导：三路径分类 + 门控 + 技能优先级 |
| `brainstorming` | 🔴 Architectural 设计阶段：意图回述 + 图表驱动 + 契约与接口 + 自审 |
| `writing-plans` | 🔴 完全重写：任务分解 + Produces/Consumes + DAG 分层 + Rulings |
| `subagent-driven-development` | 🔴 审查门控分流 + 指针化派发 + 分层并行执行 |
| `executing-plans` | 🆕 Native 内联执行（0 脚本，最省） |
| `requesting-code-review` | 🔵 中文化 + 新增文件级检查点 |

其余 7 个技能来自官方：`test-driven-development` 为中文改写；剩下 6 个（`verification-before-completion`、`systematic-debugging`、`dispatching-parallel-agents`、`receiving-code-review`、`using-git-worktrees`、`finishing-a-development-branch`）保持官方英文原文——改动都是局部的，官方更新可直接套用（逐文件 diff 行数见 [`UPSTREAM.md`](UPSTREAM.md) 基线表）。

**每项采纳 / 拒绝都记入 [`UPSTREAM.md`](UPSTREAM.md)，原因比结论重要**——否则下次同步会重复争论同一个问题。

---

## 🔧 备选：覆盖式安装

适合想保留官方插件主体的场景（官方底座 + Lite 技能覆盖）。

<details>
<summary><b>点击展开完整步骤</b></summary>

```bash
# 克隆 Lite 仓库
git clone https://github.com/Geek-Bob/SuperpowersLite.git

# 注册官方插件（获取非技能文件：hooks、配置等）
# 内置官方市场：
claude plugin install superpowers@claude-plugins-official
# 或作者自己的市场：
claude plugin marketplace add obra/superpowers-marketplace
claude plugin install superpowers@superpowers-marketplace

# 用 Lite 技能覆盖官方技能（版本目录由插件管理器决定，别写死）
# 下面的路径对应内置官方市场；用作者市场时把 claude-plugins-official 换成 superpowers-marketplace
SP="$HOME/.claude/plugins/cache/claude-plugins-official/superpowers"
VER=$(ls -1 "$SP" | sort -V | tail -1)
[ -n "$VER" ] || { echo "错误：$SP 不存在或为空"; exit 1; }

# 先删后拷：cp -r 只覆盖同名文件、不删多余文件——Lite 已删的官方文件（含 visual-companion 及其 server.cjs）会全部残留
rm -rf "$SP/$VER/skills/writing-skills" \
       "$SP/$VER/skills/diagnosing-superpowers" \
       "$SP/$VER/skills/brainstorming/scripts" \
       "$SP/$VER/skills/brainstorming/visual-companion.md" \
       "$SP/$VER/skills/subagent-driven-development/scripts" \
       "$SP/$VER/skills/subagent-driven-development/task-reviewer-prompt.md" \
       "$SP/$VER/skills/subagent-driven-development/re-review-prompt.md" \
       "$SP/$VER/skills/executing-plans/scripts" \
       "$SP/$VER/skills/using-superpowers/references/antigravity-tools.md" \
       "$SP/$VER/skills/using-superpowers/references/claude-code-tools.md" \
       "$SP/$VER/skills/using-superpowers/references/hermes-tools.md" \
       "$SP/$VER/skills/using-superpowers/references/muse-tools.md" \
       "$SP/$VER/skills/using-superpowers/references/pi-tools.md"
cp -r SuperpowersLite/skills/* "$SP/$VER/skills/"

# 校验：bootstrap 含三路径分类（Spike），executing-plans 已就位，且 Lite 已删的官方文件无残留
grep -q "Spike" "$SP/$VER/skills/using-superpowers/SKILL.md" \
  && grep -q "7.0.2-l4" "$SP/$VER/skills/using-superpowers/SKILL.md" \
  && ls "$SP/$VER/skills/executing-plans/SKILL.md" \
  && [ ! -e "$SP/$VER/skills/writing-skills" ] \
  && [ ! -e "$SP/$VER/skills/brainstorming/scripts" ] \
  && echo "安装校验通过"
```

> ⚠️ **官方插件升级后必须重跑覆盖。** 升级会落到新的版本目录，Lite 覆盖层留在旧目录，运行时静默回退成官方原版（英文、无三路径），且不会有任何报错。

</details>

---

## ⚠️ 注意事项

> 🟡 **Spec 和 Plan 阶段**需要你**主动审阅**，仔细看完再确认

> 🟢 **执行阶段是全自动的**，Controller 不会在任务之间停下来问你

> 🔴 **如果对某个任务结果有疑虑**，随时打断，Controller 会停下来让你检查

---

## 📜 许可

基于 [Superpowers](https://github.com/obra/superpowers) 修改，遵循原项目 [MIT](LICENSE) 许可协议。

---

<div align="center">

<br>

[⬆ 返回顶部](#-superpowers-lite) · [🇬🇧 English](README.en.md)

<br>

</div>