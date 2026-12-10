<div align="center">

# ⚡ Superpowers Lite

**官方 Superpowers 的任务排队跑、每个任务单独审、修复最多来回 5 轮。**
**Lite 让互不依赖的任务同时跑、审查一次跑透、纯文档任务不跑代码审查。**

[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Based on](https://img.shields.io/badge/based%20on-Superpowers%20v5.1.0%20%E2%86%92%20v7.0.2-8A2BE2?style=flat-square)](https://github.com/obra/superpowers)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](https://github.com/Geek-Bob/SuperpowersLite/pulls)

[🇬🇧 **English**](./README.en.md) · [🚀 30 秒装上](#-30-秒装上) · [💡 你会得到什么](#-你会得到什么) · [📋 和官方的差异](#-和官方的差异) · [🎯 适合谁与不适合谁](#-适合谁与不适合谁) · [📚 深度信息](#-深度信息)

</div>

---

## 🚀 30 秒装上

**已装官方 superpowers 的先卸载**——两者插件名相同，互斥：

```bash
claude plugin uninstall superpowers
```

```bash
claude plugin marketplace add https://github.com/Geek-Bob/SuperpowersLite.git
claude plugin install superpowers@superpowerslite
```

装完即用：**13 个技能 + 每会话自动注入中文引导**，无需配置。升级用 `claude plugin update superpowers`。

**验证装对了：** `claude plugin list` 显示 `superpowers@superpowerslite`（enabled）；开新会话开头有中文引导；提需求时 Claude 先宣告路径分类（Spike / Bounded / Architectural）再动手。

> ⚠️ 市场地址必须用完整 HTTPS URL——`Geek-Bob/SuperpowersLite` 简写走 SSH clone，未配 host key 的机器会失败。
> 不想卸载官方插件？见[深度信息](#-深度信息) → 覆盖式安装。

---

## 💡 你会得到什么

### ⚡ 任务同时跑，不排队

官方**明确禁止**并行派发实现者——10 个任务就是 10 次排队。Lite 用 Produces / Consumes 自动建依赖图分层：**同层同时跑，跨层才等**（并行硬顶 20）。

> **对你意味着：** 等待时间按**层数**算，不按任务数算。改 8 个互不依赖的文件，一轮跑完。

### 👀 审查一次跑透，不来回拉锯

官方每个任务派一个审查员，修复最多 5 轮，第 4–5 轮还要换更强的模型。Lite 任务级只做自审，**末尾整体审一轮** → 全部问题打包给同一个实现者**一次修完** → 逐条核对处置（已修 / 判不成立 / 延后）。

> **对你意味着：** 审查开销从「任务数 × 轮数」降到「1 轮 + 1 次核对」。而且审查**按交付物分流**——纯文档 / 技能任务不跑代码审查，因为错误处理、类型安全这些检查项对 Markdown 是无效项，硬跑只产噪音。

### 💾 进度不丢，TDD 不跳

进度实时写进**受 git 跟踪的计划文件** checkbox（官方 ledger 在 scratch 目录，`git clean -fdx` 会毁掉）。TDD **强制加载**（官方是"计划里说要才做"）。

> **对你意味着：** 会话崩了、上下文压缩了，重开从第一个未勾的任务续跑。实现者真走 Red → Green → Refactor，不是声称走了。

---

## 🔄 它怎么工作

**动手前先分类**，三条路径轻重不同——不是所有需求都走完整流程：

| 路径 | 什么时候 | 你要做什么 | 产出 |
|------|---------|-----------|------|
| **Spike** | 问"能不能…"、"糙一点没关系" | 点头批准试探方案 | 一个结论（不写文档、不留代码） |
| **Bounded** | 改本仓库已有流程（加 flag、小端点、单文件修复） | 批准聊天里的短设计 | TDD 直接实现 → 按交付物分流审查 |
| **Architectural** | 新项目、新子系统、改他人依赖的接口 | 批准设计 → 批准计划 → 选执行方式 | 书面 spec + 计划 → 分层执行 |

**三条路径都要先呈现、停下等你批准再动手。** 分类必须说出口，你可以当场推翻。

```mermaid
flowchart TD
    R["需求"] --> B{"动手前分类<br/>（分类必须说出口）"}
    B -->|"可行性问题"| SP["Spike：问题 + 试探方案<br/>🛑 确认 → 汇报结论"]
    B -->|"已有流程的小改动"| BD["Bounded：聊天内短设计<br/>🛑 确认 → TDD 实现"]
    B -->|"新项目 / 新子系统"| AR["Architectural<br/>🛑 确认设计 → 写 spec"]
    AR --> WP["writing-plans<br/>计划是验收契约，不是代码副本"]
    WP --> G1["🛑 确认计划 + 选执行方式"]
    G1 -->|"要上下文隔离 / 计划长"| SDD["每任务派子代理<br/>分层并行"]
    G1 -->|"任务少、计划够细，最省"| NAT["本会话亲自逐任务实现<br/>（最省）"]
    SDD --> GATE{"审查门控"}
    NAT --> GATE
    GATE --> FIN["分支收尾"]
```

```mermaid
flowchart LR
    GATE{"审查门控"} --> SR["spec-review<br/>需求侧：永远跑"]
    GATE --> CD{交付物含<br/>可执行代码？}
    CD -->|"是"| CR["code-review<br/>只审代码部分"]
    CD -->|"否（纯文档 / 技能）"| FIX
    SR --> FIX["两侧问题汇成一张清单<br/>一次修完 → 逐条核对"]
    CR --> FIX
    FIX -->|"核对通过"| FIN2["分支收尾"]
    FIX -.->|"仅「本次修复引入」的缺陷<br/>可开第二轮（上限 2）"| FIX
```

**计划是验收契约，不是代码副本。** 计划只写实现者定不了的事——接口签名、测试断言、验收标准；函数体由实现者通过 TDD 自己写。抄代码的捷径不存在。

**两种执行方式怎么选：** 要不要**上下文隔离**（每任务全新子代理，不背前序任务的包袱）× 计划有多长 × 任务数。任务 ≤3–4 个或计划不长时，本会话亲自实现更划算——派发次数少，省下的启动开销大于隔离收益。两者前提相同：任务基本独立。

---

## 📋 和官方的差异

对照基线是**官方 v7.0.2**（2026-11-03），不是 fork 点。逐条实测。

| # | 官方 v7.0.2 | Lite |
|:--:|-------------|------|
| ⚡ | **明确禁止**并行派发实现者 | 同层并行、跨层串行（硬顶 20） |
| 👀 | 每任务一个审查员 + 最多 5 轮修复循环（第 4–5 轮升模型） | 任务级只自审；末尾**整体一轮** + 逐条核对 |
| 🚦 | 两侧审查都跑，不看交付物 | **按交付物分流**：需求侧必跑，代码侧仅当含可执行代码 |
| 🧪 | TDD 条件式——计划里说要才做 | **强制**加载 TDD 技能，Red → Green → Refactor |
| 💾 | 进度记在 scratch 目录，`git clean -fdx` 会毁 | 写进**受 git 跟踪的计划文件**，唯一持久化真相源 |
| 🔧 | 修复复用同一个实现者（第 1–3 轮） | 换**新实现者** + 原始任务上下文 + 问题清单，一次修完 |
| 🏗️ | 审查检查项到架构层面为止 | 加**文件级**检查：文件职责 / 可测试性 / 结构合规 / 文件膨胀 |
| 🎨 | 浏览器 tab 展示 mockup，需跑一个 node 服务 | ASCII 框图交互 → Mermaid 正式图 + 契约类图，**零脚本** |
| 🈶 | 英文 | 简体中文（对照层保留英文原文，便于跟官方同步） |

> 官方后来也走到了同一处的 5 项（契约优先、接口块、三路径分类等），Lite 不再算作自己的优势——诚实清单见[深度信息](#-深度信息)第一项。

---

## 🎯 适合谁与不适合谁

**适合：**

- 用中文工作，希望技能引导和产出都是中文
- 任务能拆成基本独立的单元——这是分层并行的前提，也是最大收益来源
- 嫌官方流程重：每任务一轮审查、修复来回拉锯
- 希望计划是验收契约，实现者真做 TDD 而不是抄代码

**不适合（说实话）：**

- **要官方英文原文逐字对照** → 用官方。Lite 改造层是中文重写
- **要浏览器里的可视化 mockup** → Lite 删掉了 Visual Companion（换来零脚本），改用 ASCII + Mermaid。想要那个界面就用官方
- **任务紧耦合、拆不开** → 两种执行方式都不适用，Lite 帮不上；该手工做或重新拆设计
- **不想卸载官方插件** → 用覆盖式安装（[深度信息](#-深度信息)末项）：官方底座 + Lite 技能覆盖

---

## 📚 深度信息

<details>
<summary><b>📋 官方已同向的 5 项（不再是差异）</b></summary>

Lite 先走一步的几项，官方后来也独立走到了同一处。继续把它们算作"Lite 优势"是不准确的。

| 机制 | 官方走到 | 说明 |
|------|---------|------|
| 计划记录决策而非代码转录 | v6.4.2 | Lite fork 时自研。**Lite 更严**——官方仍允许签名 + 算法 body，Lite 步骤只写测试描述与验收标准 |
| Interfaces / Produces / Consumes 块 | v7.0.2 已有 | 双方都有。**Lite 用它自动分层**；官方有块但禁并行 |
| 三路径工作量分类 | v7.0.0 | Lite fork 前自研，官方晚半年走到同一处 |
| 文档自审一轮 + 删两个孤儿审查模板 | v6.4.2 / v7.0.0 | 同向。Lite 2026-09-30 独立走到，两个模板都已删 |
| Proportion 自审 · 步骤判据「恰好一个合理实现」 | v7.0.2 | **Lite 反向采纳官方**（2026-12-07）——跟踪是双向的 |

</details>

<details>
<summary><b>⚖️ 取舍判据：冲突时取靠前的</b></summary>

**减少不必要的流程 → 减少 token → 高质量交付 → 最少代码 / 能复用就复用 → 避免过度设计 → 减少人确认**

第 6 条兜底决胜，并强制每个改动量出"用户要回几次"；**高质量排在它之前**——人的时间比 token 贵，但不比交付质量贵。完整判据与逐条理由见 [`UPSTREAM.md`](UPSTREAM.md#判据)（权威源）。

每一处删改都对得上判据，并记入台账。**每项采纳 / 拒绝都记原因**——否则下次同步会重复争论同一个问题。

</details>

<details>
<summary><b>🧪 减法与机械守护（贡献者向）</b></summary>

| 项 | 数字 |
|---|---|
| 技能数 | **13**（官方 15） |
| 最大技能文件 | **14,953 bytes**——Claude Code 压缩后重附技能截断在 20,000，超出部分整会话丢失 |
| Architectural 全程用户确认 | **4 次**（实测；Lite 旧版逐章节批准时是 8–10 次。**这是 Lite 自身前后对比**——官方 v7.0.2 也是一次批准覆盖设计，不构成对官方的差异） |
| 辅助脚本 | **0**——上下文阻断靠规则（指针化派发 + 子代理自跑 git diff） |
| 机械断言 | `bash tests/smoke.sh` **7 类** |

**改了这个仓库？** 唯一验证命令是 `bash tests/smoke.sh`（纯文件断言、零依赖，失败 exit 1）。这里没有 `npm test`——技能仓库，无构建、无运行时代码。

**smoke 守的是人读不出来的东西**：frontmatter 合法 / 文件引用存在 / 技能引用可解析 / 语言分层 / 测试场景不在 `skills/` / **跨文件控制流一致** / **版本号七处一致**。后两类来自真实故障——审查门控的顺序矛盾曾让代码审查整轮被静默跳过（两处规则从不同时被读，人读发现不了）；发版漏同步版本号也发生过。每条断言都做过**负向验证**：先确认它能捞到旧版本，不会失败的断言等于没有断言。

其余靠规则守住的成本上限：**并行硬顶 20**（确定性上限比散文劝诫可靠）、**`FIX_BASE..HEAD` scoped diff**（修复后的核对只看这个窗口，不重审全量）。

**技能清单：** `using-superpowers`（每会话注入的引导）、`brainstorming`（Architectural 设计）、`writing-plans`（契约 + DAG 分层）、`subagent-driven-development`（分层并行 + 门控分流）、`executing-plans`（内联执行，0 脚本）、`requesting-code-review`（中文化 + 文件级检查点）为改造层；`test-driven-development` 中文改写；其余 6 个保持官方英文原文，官方更新可直接套用。工作流规则的**权威源是技能文件本身**，本 README 只做指针。

</details>

<details>
<summary><b>🔧 覆盖式安装（官方底座 + Lite 技能）</b></summary>

适合想保留官方插件主体的场景。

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

> 🟢 **执行阶段是全自动的**，不会在任务之间停下来问你

> 🔴 **如果对某个任务结果有疑虑**，随时打断，会停下来让你检查

---

## 📜 许可

基于 [Superpowers](https://github.com/obra/superpowers) 修改，遵循原项目 [MIT](LICENSE) 许可协议。完整上游裁决台账：[`UPSTREAM.md`](UPSTREAM.md)。

---

<div align="center">

[⬆ 返回顶部](#-superpowers-lite) · [🇬🇧 English](README.en.md)

</div>