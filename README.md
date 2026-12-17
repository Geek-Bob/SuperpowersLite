<div align="center">

# ⚡ Superpowers Lite

**让 Claude 按计划干活时，你大概遇到过三件事：任务一个接一个排队、每个任务都要审一遍、修复来回拉锯。**

**Lite 把它们变成：互不依赖的任务同时跑、末尾审一轮、问题一次修完。**

[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Based on](https://img.shields.io/badge/based%20on-Superpowers%20v7.0.2-8A2BE2?style=flat-square)](https://github.com/obra/superpowers)

[🇬🇧 English](./README.en.md) · [🚀 装上](#-装上) · [🔄 它怎么工作](#-它怎么工作) · [📋 和官方比](#-和官方比) · [🎯 适合谁](#-适合谁)

</div>

---

## 🚀 装上

```bash
# 已装官方 superpowers 的先执行这一条（插件名相同，互斥）
claude plugin uninstall superpowers

claude plugin marketplace add https://github.com/Geek-Bob/SuperpowersLite.git
claude plugin install superpowers@superpowerslite
```

装完即用，13 个技能 + 每会话自动注入的中文引导，不用配置。升级用 `claude plugin update superpowers`。

**怎么确认装对了：**

- `claude plugin list` 显示 `superpowers@superpowerslite`（enabled）
- 开新会话，开头有中文引导
- 提个需求，它先说走哪条路（Spike / Bounded / Architectural）再动手

> 市场地址要用完整的 HTTPS URL——`Geek-Bob/SuperpowersLite` 这种简写走 SSH，没配 host key 的机器会失败。
>
> 不想卸载官方插件？可以用覆盖式安装（[深度信息](#-深度信息)第三项）。

---

## 🔄 它怎么工作

### 一次真实的走查

**你说：** 「给这个项目加个导出 PDF 的功能」

**它说：** 「这看起来是 Bounded——仓库里已经有导出功能可以改。我先给一份短设计，你点头我再动手。」

1. 短设计 → **你点头**
2. TDD 实现（先写测试，再写实现）
3. 做完审一轮，发现的问题打包一次修完，再逐条核对有没有真修好
4. 收尾

**换个需求就是另一条路：**

- 问「能不能…」「糙一点没关系」→ **Spike**：只答结论，不写文档、不留代码
- 新子系统、或要改别人依赖的接口 → **Architectural**：需求脑暴 → 蓝图（仅复杂新产品）→ spec → design → 写实施计划，**每份文档你批准再进下一份**

三条路都**先呈现、停下等你批准**才动手。分类它会说出口，你可以当场推翻。

```mermaid
flowchart TD
    R["需求"] --> B{"先分类<br/>（说出口）"}
    B -->|"可行性问题"| SP["Spike<br/>🛑 批准试探方案 → 汇报结论"]
    B -->|"改已有流程"| BD["Bounded<br/>🛑 批准短设计 → TDD 实现"]
    B -->|"新项目 / 新子系统"| AR["Architectural<br/>需求脑暴 → 蓝图（复杂新产品）→ spec → design<br/>🛑 每份文档批准再进下一份"]
    AR --> WP["写实施计划<br/>只写验收契约，不写代码"]
    WP --> G1["🛑 批准计划 + 选执行方式"]
    G1 -->|"要上下文隔离 / 计划长"| SDD["每任务派子代理<br/>同层并行"]
    G1 -->|"任务少、计划够细"| NAT["本会话亲自实现<br/>（最省）"]
    SDD --> GATE{"审查"}
    NAT --> GATE
    GATE --> FIN["收尾"]
```

### 三个你会注意到的差别

**⚡ 任务同时跑。** 互不依赖的任务同时派出去，等的是层数不是任务数。官方禁止并行派发实现者，10 个任务就是排 10 次队。

**👀 审一轮，不是每任务一轮。** 所有任务做完审一次，问题打包一次修完，再逐条核对。纯文档 / 技能任务不跑代码审查——错误处理、类型安全这些检查对 Markdown 是无效项，硬跑只产噪音。

**💾 崩了能接着跑。** 进度实时勾在计划文件里，会话崩了、上下文压缩了，重开从第一个没勾的继续。测试先写、实现在后，不是声称写了。

---

## 📋 和官方比

对照的是**官方 v7.0.2**（2026-11-03），不是 fork 点。逐条实测。

| # | 官方 v7.0.2 | Lite |
|:--:|-------------|------|
| ⚡ | 禁止并行派发实现者 | 同层并行、跨层串行（硬顶 20） |
| 👀 | 每任务一个审查员 + 最多 5 轮修复（第 4–5 轮换更强的模型）；两侧审查都跑，不看交付物 | 任务级只自审；末尾整体一轮 + 逐条核对；代码侧仅当交付物含可执行代码 |
| 🧪 | 计划里说要才做 TDD | 强制加载 TDD 技能，Red → Green → Refactor |
| 💾 | 进度记在临时目录，`git clean -fdx` 会清掉 | 勾在受 git 跟踪的计划文件里，唯一持久化真相源 |
| 🔧 | 修复复用同一个实现者（第 1–3 轮） | 换新实现者 + 原始任务上下文 + 问题清单，一次修完 |
| 🏗️ | 审查检查项到架构层面为止 | 加文件级检查：文件职责 / 可测试性 / 结构合规 / 文件膨胀 |
| 🎨 | 英文；浏览器 tab 展示 mockup，要跑一个 node 服务 | 简体中文（对照层保留英文原文便于同步）；ASCII 框图 + Mermaid + 契约类图，零脚本 |

完整 9 行版本与官方已同向的部分，见[深度信息](#-深度信息)。

---

## 🎯 适合谁

**适合：**

- 用中文工作，希望引导和产出都是中文
- 任务能拆成基本独立的单元——这是并行生效的前提，也是最大收益来源
- 嫌每任务审一轮、修复来回拉锯太磨
- 希望计划是验收契约、实现者真做 TDD，而不是照着计划抄代码

**不适合：**

- **要官方英文原文逐字对照** → 用官方，Lite 的改造层是中文重写
- **要浏览器里的可视化 mockup** → Lite 删掉了那个界面，改用 ASCII + Mermaid
- **任务紧耦合、拆不开** → 两种执行方式都不适用，该手工做或重新拆设计
- **不想卸载官方插件** → 用覆盖式安装（[深度信息](#-深度信息)第三项）

---

## 📚 深度信息

<details>
<summary><b>⚖️ 取舍判据：冲突时取靠前的</b></summary>

**减少不必要的流程 → 减少 token → 高质量交付 → 最少代码 / 能复用就复用 → 避免过度设计 → 减少人确认**

第 6 条兜底决胜，并强制每个改动量出「用户要回几次」；**高质量排在它之前**——人的时间比 token 贵，但不比交付质量贵。完整判据与逐条理由见 [`UPSTREAM.md`](UPSTREAM.md#判据)（权威源）。

对官方差异的每项采纳 / 拒绝都记原因——否则下次同步会重复争论同一个问题。自身优化的裁决不记入台账，过程细节在 git 历史里。

</details>

<details>
<summary><b>🧪 减法与机械守护（贡献者向）</b></summary>

| 项 | 数字 |
|---|---|
| 技能数 | **13**（官方 15） |
| 最大技能文件 | **14,764 bytes**——Lite 红线 16 KB（16,000 bytes）；Claude Code 压缩后重附技能截断在 20,000，红线留 20% 余量 |
| Architectural 全程要你回几次 | **4–5 次**（spec / design / 计划各一次批准；复杂新产品加一次蓝图批准与走法选择。Lite 旧版逐章节批准时是 8–10 次。**这是 Lite 自身前后对比**——官方 v7.0.2 也是一次批准覆盖设计，不构成对官方的差异） |
| 辅助脚本 | **0**——上下文阻断靠规则（指针化派发 + 子代理自己跑 git diff） |
| 机械断言 | `bash tests/smoke.sh` **8 类 81 条** |

**改了这个仓库？** 唯一验证命令是 `bash tests/smoke.sh`（纯文件断言、零依赖，失败 exit 1）。这里没有 `npm test`——技能仓库，无构建、无运行时代码。

发版前逐条核对 `CLAUDE.md` 与两份 README 的事实性陈述（版本行、字节数、技能清单与职责、差异表、台账政策）——规则见 `CLAUDE.md` 硬约束 4。

**smoke 守的是人读不出来的东西**：frontmatter 合法 / 文件引用存在 / 技能引用可解析 / 语言分层 / 测试场景不在 `skills/` / **跨文件控制流一致**（矛盾 / 逐级职责越级 / 污染） / **版本号七处一致** / **技能文件不超过 16 KB**。跨文件一致与版本号来自真实故障——审查门控的顺序矛盾曾让代码审查整轮被静默跳过（两处规则从不同时被读，人读发现不了）；发版漏同步版本号也发生过。16 KB 是自定红线：平台截断在 20,000，留 20% 余量。每条断言都做过**负向验证**：先确认它能捞到旧版本，不会失败的断言等于没有断言。

其余靠规则守住的成本上限：**并行硬顶 20**（确定性上限比散文劝诫可靠）、**`FIX_BASE..HEAD` scoped diff**（修复后的核对只看这个窗口，不重审全量）。

**技能清单：** `using-superpowers`（每会话注入的引导）、`brainstorming`（Architectural 设计）、`writing-plans`（契约 + 分层）、`subagent-driven-development`（分层并行 + 门控分流）、`executing-plans`（内联执行，0 脚本）、`requesting-code-review`（中文化 + 文件级检查点）为改造层；`test-driven-development` 中文改写；其余 6 个保持官方英文原文，官方更新可直接套用。工作流规则的**权威源是技能文件本身**，本 README 只做指针。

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
  && grep -q "7.0.2-l7" "$SP/$VER/skills/using-superpowers/SKILL.md" \
  && ls "$SP/$VER/skills/executing-plans/SKILL.md" \
  && [ ! -e "$SP/$VER/skills/writing-skills" ] \
  && [ ! -e "$SP/$VER/skills/brainstorming/scripts" ] \
  && echo "安装校验通过"
```

> ⚠️ **官方插件升级后必须重跑覆盖。** 升级会落到新的版本目录，Lite 覆盖层留在旧目录，运行时静默回退成官方原版（英文、无三路径），且不会有任何报错。

</details>

<details>
<summary><b>📋 完整 9 行差异表 + 官方已同向的 5 项</b></summary>

**完整差异表：**

| # | 官方 v7.0.2 | Lite |
|:--:|-------------|------|
| ⚡ | 禁止并行派发实现者 | 同层并行、跨层串行（硬顶 20） |
| 👀 | 每任务一个审查员 + 最多 5 轮修复（第 4–5 轮换更强的模型） | 任务级只自审；末尾整体一轮 + 逐条核对 |
| 🚦 | 两侧审查都跑，不看交付物 | 按交付物分流：需求侧必跑，代码侧仅当含可执行代码 |
| 🧪 | 计划里说要才做 TDD | 强制加载 TDD 技能，Red → Green → Refactor |
| 💾 | 进度记在临时目录，`git clean -fdx` 会清掉 | 勾在受 git 跟踪的计划文件里，唯一持久化真相源 |
| 🔧 | 修复复用同一个实现者（第 1–3 轮） | 换新实现者 + 原始任务上下文 + 问题清单，一次修完 |
| 🏗️ | 审查检查项到架构层面为止 | 加文件级检查：文件职责 / 可测试性 / 结构合规 / 文件膨胀 |
| 🎨 | 浏览器 tab 展示 mockup，要跑一个 node 服务 | ASCII 框图 + Mermaid + 契约类图，零脚本 |
| 🈶 | 英文 | 简体中文（对照层保留英文原文便于同步） |

**官方已同向的 5 项——这些不再是 Lite 的优势。** Lite 先走一步，官方后来独立走到了同一处；继续算作优势是不准确的。

| 机制 | 官方走到 | 说明 |
|------|---------|------|
| 计划记录决策而非代码转录 | v6.4.2 | Lite fork 时自研。**Lite 更严**——官方步骤仍允许签名 + 算法 body，Lite 任务不写步骤：契约签名在 Produces，验收标准写交付物状态 |
| Interfaces / Produces / Consumes 块 | v7.0.2 已有 | 双方都有。Lite 用它自动分层；官方有块但禁并行 |
| 三路径工作量分类 | v7.0.0 | Lite fork 前自研，官方晚半年走到同一处 |
| 文档自审一轮 + 删两个孤儿审查模板 | v6.4.2 / v7.0.0 | 同向。Lite 2026-09-30 独立走到，两个模板都已删 |
| Proportion 自审 · 任务判据「恰好一个合理实现」 | v7.0.2 | **Lite 反向采纳官方**（2026-12-07）——跟踪是双向的 |

</details>

---

## 📜 许可

基于 [Superpowers](https://github.com/obra/superpowers) 修改，遵循原项目 [MIT](LICENSE) 许可协议。完整上游裁决台账：[`UPSTREAM.md`](UPSTREAM.md)。

---

<div align="center">

[⬆ 返回顶部](#-superpowers-lite) · [🇬🇧 English](README.en.md)

</div>
