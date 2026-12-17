# 上游跟踪台账

**Fork 点：** superpowers **v5.1.0**（2026-04-30）
**当前上游：** superpowers **v7.0.2**（2026-11-03，2026-12-07 核实最新）
**Lite 版本：** `7.0.2-l9`（l1=同步上游+hooks；l2=减少人确认；l3=提示面审计+避坑；l4=README+基线；l5=三层文档+契约边界；l6=计划契约化+全量审查；l7=设计骨架+瘦身+16 KB 红线；l8=蓝图按需/spec/design/plan 流程 + 任务结构简化 + 删 smoke；l9=全流程一致性修复（审查问题 + 平台参考 + 逐技能对照表））
**上次同步：** 2026-12-07（v6.4.1 → v7.0.2，跨 v6.4.2/v7.0.0/v7.0.1/v7.0.2）

上游每个版本的变更都记在官方 `RELEASE-NOTES.md`。**同步时先读它**，不必重跑全量 diff。

Lite 的立场：**跟着官方走，只做优化与简化**。每项上游变更都要裁决（采纳/拒绝/已同构），并记下原因——原因比结论重要，否则下次同步会重复争论同一个问题。

**本文件只记裁决与原因。** 过程细节在 git 历史；技能文件是规则权威源，本文件不复述。

---

## 判据

按优先级排序，冲突时取靠前的：

1. **减少不必要的流程** —— 能力足够时删掉防傻步骤
2. **减少 token** —— 尤其是每会话重复付费的部分
3. **高质量交付** —— 漏检是真实损耗，不因「省」牺牲
4. **最少代码 / 能复用就复用** —— 不新增维护面
5. **避免过度设计** —— 不为假想未来留钩子
6. **减少人确认** —— 用户要回几次也是成本

**第 6 条位置刻意：** 兜底决胜，并强制每个改动量出「用户要回几次」。**高质量在它之前**——会改变方案、猜错整段返工的问题该停下来问。人的时间比 token 贵，但不比交付质量贵。

---

## 已采纳

| 上游项（落点） | 版本 | 采纳原因 |
|---|:--:|---|
| **Native 内联执行**（`executing-plans/` 重建） | 6.4.1 | Bounded 与 SDD 间缺中间档；紧耦合不该用 SDD；无子代理平台原本无路 |
| **执行交接二选一 + 按计划推荐**（writing-plans） | 6.4.1 | 让用户主动选更便宜的路径，与 HARD-GATE 兼容 |
| **SDD `when-to-use` 门槛**（SDD） | 6.4.1 | 官方决策树明说紧耦合 → 不用 SDD |
| **bootstrap 压缩**（using-superpowers） | 6.1.0 | 每会话注入；125 行 → 79 行 |
| **TDD：项目测试套件定义 green**（TDD） | 6.4.1 | 官方探针 11/12 次只跑点名测试，隔壁坏测试无人发现 |
| **审查员禁预判 / 只读 / 「无法从 diff 判定」**（SDD、spec-reviewer-prompt、code-reviewer） | 6.0.0 | 控制器曾教审查员忽略 finding；审查员 checkout 曾孤儿化 commit。官方 code-reviewer.md 亦有只读约束 |
| **整体审查 BASE 用 `git merge-base origin/main HEAD`**（SDD、spec-reviewer-prompt、requesting-code-review） | 6.4.1 | 裸 `origin/main` 在 main 前进后产生幻影删除。官方 requesting-code-review:28 亦有 |
| **finishing：不展示「丢弃」/ 移除 worktree 被拒不 `--force`**（finishing） | 6.2.0–6.3.0 | 与合并并列等于推销销毁；被拒说明有别处不存在的文件，`--force` 永久销毁 |
| **`Match the Form to the Failure`**（writing-skills，已删） | 6.0.0 | 禁止式实测比无指导更差——结论用于 SDD 重写 |
| **修 `@file` force-load 引用**（TDD、writing-skills） | 6.0.0 | `@file` 立即 force-load，烧 200k+ 上下文 |
| **brainstorming 意图回述**（brainstorming） | 6.4.1 | 漏检设计方向的源头；请求已含目的直接回述，不加流程长度 |
| **`Declined to judge` 清单 + 合理用户期望判据**（code-reviewer） | 6.4.1 | spec 沉默 ≠ 许可；搁置判定逐条上呈，不被静默丢弃 |
| **文档审查自审化**（brainstorming / writing-plans） | 6.0.0–6.4.1 | 官方明写 "not a subagent dispatch"；补占位符/范围检查。设计侧试过派发、同日撤回（见「实现者视角」）；两侧都是作者自审 |
| **Native 末尾审查用最强模型**（executing-plans） | 6.4.1 | 内联唯一独立视角，不该降级 |
| **计划 `Spec:` 指针**（writing-plans） | 6.3.0 | 计划冲突对着设计裁决，不靠猜 |
| **小任务合并派发 / 禁嵌套派发**（SDD） | 6.3.0 | 每次派发固定开销数十 k；嵌套 = 重复审查席位 + 上下文指数爆炸 |
| **计划文件 Rulings 区**（SDD / writing-plans） | 6.3.0 | 冲突记 Ruling 继续，不一律上呈 |
| **审查-修复收敛**（SDD / EP / 两审查员模板） | — | SDD 上限 2 轮（第二轮仅审修复 diff 新引入缺陷）／EP 一次修完不重审（1 轮）；冲突上呈；修完重审无终点，多轮结论漂移 |
| **设计文档自审合并为一次**（brainstorming） | — | 两场审计维度重叠，第二场纯付 token；一次跑完、就地修复 |
| **Global Constraints 逐字块 / Review Focus**（writing-plans） | 6.0.0–6.4.1 | 精确值集中照抄不推断；最易咬人的失效模式由归属任务测试钉住 |
| **每任务 Interfaces（Consumes/Produces，Lite 升级为 DAG 分层）**（writing-plans） | 6.0.0 | 契约先定，分层并行前提 |
| **plan-scoped 工作区 / 暂存文件移出 `.git/`**（SDD） | 6.0.3–6.2.0 | 隔离 SDD 产出、不污染工作树与 git 目录 |
| **每次派发声明模型 / 审查员 `file:line` 举证**（SDD / spec-reviewer-prompt） | 6.0.0 | 缺省继承会话模型 = 静默击穿分档；断言可定位 |
| **`writing-good-tests.md` 替代 `testing-anti-patterns.md`**（TDD） | 6.2.0 | 官方新形态更贴合测试质量（Lite 重写 66 行） |
| **hooks 三件安全与兼容修复**（`hooks/` 字节级换官方） | 7.0.0–7.0.2 | 修 shell 劫持、per-user Git、WSL 过滤、ERRORLEVEL；session-start 零子进程/无 bash fallback；hooks.json 加 PowerShell。安全优先，零本地化语义 |
| **`awk '{print $1}'` → `cut`**（requesting-code-review） | 7.0.0 | Claude Code 把 skill body 的 `$1` 替换成参数词，带参调用 base-SHA 命令即废 |
| **调试示例不打印 secret 值**（systematic-debugging） | 7.0.0 | 避免回显签名身份值，只报是否设置 |
| **压力测试场景移出 `skills/`**（tests/systematic-debugging/） | 7.0.2 | 场景开头是「This is a real scenario…」，agent 检索到会当真任务；由规则与人工审查维持 |
| **任务合格判据：恰好一个合理实现 / 篇幅比例自审**（writing-plans） | 6.4.2 | 无歧义非完备；计划几倍于 spec 即代码转录——钉住「契约不是代码副本」 |
| **问问题纪律**（brainstorming） | 7.0.2 | 只在答案会改变构建且材料没答时问；没说 why 先问 why；给选项+推荐；不问流程问题 |
| **`.superpowers/sdd/.gitignore` 仅不存在时创建**（SDD） | 7.0.0 | 覆盖会毁掉仓库自己提交的版本 |
| **实现者视角（builder check）**（brainstorming） | 7.0.0 | 用「换身份重读」不派发；试派发同日撤回——有效的是固定输出形状非 fresh context，每次 8–10k token。形状留在自审 |
| **计划审查改回作者自审**（writing-plans） | 6.4.2 | 官方明写 "not a subagent dispatch" 并删模板；推翻计划侧派发，DAG 机械约束改自审核对 |
| **设计一次呈现，不逐章节批准**（brainstorming） | 7.0.2 | 逐章批准 8–10 轮 → 一次呈现 3–4 轮。代价：失去早期纠偏，返工变多则退回 |
| **finishing 整体复用官方原文**（finishing） | 6.4.1 | diff 205→0 归对照层；官方已覆盖两条独有合理化且多基线防护。代价：放弃中文化、吊销「硬编码 gh」 |

### 已拒绝

| 上游项 | 版本 | 拒绝原因 / 代价 |
|---|:--:|---|
| **ledger / `progress.md`** | 6.0.0 | checkbox 已是唯一持久化真相源，再造一份只会不同步 / 压缩后靠 `git log` 恢复多花几轮 |
| **SDD/EP 执行脚本**（task-brief / review-package / sdd-workspace / task-start / task-done） | 6.0.0–6.2.0 | offset/limit 指针 + 子代理自跑 diff 更低成本；脚本引入参数/CRLF/执行位缺陷。围栏/range/clean/TDD 证据由规则承接 / prompt 略长，无功能损失 |
| **任务级独立审查**（删 task-reviewer / re-review 模板） | 6.0.0 | 末尾整体审查已覆盖；官方省审查靠 brief+ledger+TDD 三样补偿，Lite 都不成立 / 问题暴露晚，修复略贵 |
| **两审查员→一** | 6.0.0 | Lite 是整体审查门控非每任务双审，不同构 / 无 |
| **`diagnosing-superpowers`** | — | 会话事后诊断，与轻量目标无关 / 无 |
| **writing-skills 整技能** | — | 用户决定删除（2026-09-24）；方法论精华用于 SDD 重写 / 失去元技能入口 |
| **官方 `Real Example from Session`** | — | 官方仍保留，删是单方面偏离 / 无 |
| **平台映射 `claude-code-tools.md`** | — | 内容 100% 是被拒绝的 one-layer-down / 无 |
| **视觉伴侣 server + `visual-companion.md`** | — | 无鉴权（同网可读 brainstorm 或注入事件）→ 删除，也使零脚本成立 / 失去可视化界面 |
| **#2320 控制器降档嵌套** | 6.4.1 | 主会话即控制器，嵌套徒增复杂度；省钱直接换会话模型 / 少一档省法 |
| **#2089 审查员重读不可读证据** | 6.3.0 | 「无法从 diff 判定」+按需读代码已覆盖；零脚本不引入显式重跑 / 极端场景多跑一次套件 |
| **其他平台**（Kimi/Pi/Antigravity/Devin/Hermes/Grok/OpenCode/Muse/Qwen） | 6.0.0–6.4.1 | Lite 只支持 Codex/Copilot/Gemini / 少数平台不可用 |
| **`spec-document-reviewer-prompt.md`** | — | 用户裁决删除；两边都是孤儿，设计审计是自审+固定输出形状 / 无 |
| **pre-flight 预检** | 6.0.0 | 上移至 writing-plans DAG，分层时已解析依赖 / 无 |
| **SDD 拆 7 个 `references/`** | 7.0.1 | 瘦身已达标：2026-12-17 最大 SDD 14,947 / writing-plans 14,016 / brainstorming 11,315 bytes <16 KB，少 7 维护面 / 无 |
| **每任务五轮 fix loop** | 7.0.1–7.0.2 | Lite 无任务级审查；整体审查一轮+核对+上呈。官方 18 轮修复即循环失控 / 无 |
| **删 `CLAUDE.md`（改读 AGENTS.md）** | 6.4.2 | Lite 没有 AGENTS.md，理由不适用；CLAUDE.md 是 30 行指引 / 无 |
| **`plan-document-reviewer-prompt.md`** | 6.4.2 | 官方删除；Lite 曾接回，2026-12-07 撤回并删除 / 无 |

### 已独立同构（双方各自走到同一设计，无需动作）

| 机制 | 说明 |
|---|---|
| 三路径分类 | 官方 6.3.0 加入时 Lite 已有（fork 前自研） |
| 计划文件 `## Rulings` 承接 ledger | 计划受 git 跟踪，优于官方会被 `git clean -fdx` 毁掉的 scratch |
| diff 走文件 / 子代理自跑 | 指针化 + 自跑 diff，同构更简 |
| 计划记录决策而非代码转录 | 官方 v6.4.2 = Lite 核心差异；Lite 更严：签名在 Produces、验收标准写交付物状态 |
| 审计一轮、修完继续 | 官方 v6.4.2 fix inline + v7.0.0 builder check 一轮 = Lite 收敛哲学 |
| 未闭合代码围栏防护 | 官方 v7.0.2 修围栏；Lite 零脚本用规则覆盖（含围栏时先确认命中行不在围栏内） |
| 技能抗压缩 | 官方 v7.0.1 拆 references/ + 20,000 bytes 测试；Lite 瘦身达标（最大 SDD 14,947 bytes <16 KB） |

## 同步方法与流程

1. **取官方新版本：** `git ls-remote --tags` 核实最新 tag，读官方 `RELEASE-NOTES.md` 新段；别对过时快照同步。
2. **逐条对照台账：** 已采纳/已拒绝/已同构 → 跳过；新条目 → 待裁决，按判据逐条裁决并记下结论+原因。
3. **更新文首「当前上游」「上次同步」，** 同步后逐条核对 `CLAUDE.md` 与 README×2 事实陈述（版本号、字节数、技能清单、差异表、台账政策）。
4. **官方改动触及 Lite 已改造技能时额外 diff 正文，** 不只看 release notes：13 个 SKILL.md 分两档（对照层 6 英文 / 改造层 7 中文，见基线）；对照层只做行级比对、勿整文件回滚；任何 SKILL.md ≥16 KB 不得发布。
5. **跨文件规则人工交叉核对：** 同一规则不要多处副本；README 差异表与台账同属必改面（已同构新增一项，README 对应删一行）；写差异时主语和版本不能省。

---

## 待办（对官方机制的待定实测）

| 项 | 说明 |
|---|---|
| **Spike 的 HARD-GATE** | `using-superpowers/SKILL.md`（三路径门控）。Spike 产出是答案、不写文档、定义是「糙一点没关系」，却仍要先批准试探方案。**仍待实测** |
| **末尾 fresh 子代理整体审查** | SDD / EP 末尾派 fresh 子代理整体审查 vs 主循环内自审。官方 v7.0.2 同设计且更重。**用户裁决：不测就不动**——核心机制，靠推理改它风险最大 |

**实测方法：** 停用该机制，拿熟悉的真实任务跑 A/B，资料与完成要求照常给、测试验收照常做，比**结果质量 / 返工次数 / 用户投入精力**。**不用子代理模拟代替真实任务**。
---

## 基线

### 文件层总览（v7.0.2 对照；Lite 2026-12-17 增 3 份 brainstorming 指南）

`skills/`：官方 80 文件 → Lite 28（**删 57 / 共有 23 / 新增 5**）；顶层新增 5 文件；hooks 三件与官方 v7.0.2 字节级一致。

- **删除 57：** diagnosing-superpowers 20 · writing-skills 10 · SDD 13（脚本 4 + 模板 2 + references 7）· brainstorming 7 · 平台映射 5 · EP 脚本 2
- **新增 5（skills）：** `diagram-driven-design.md` · `spec-reviewer-prompt.md` · `blueprint-guide.md` · `spec-guide.md` · `design-guide.md`
- **逐字相同 5：** finishing SKILL.md + systematic-debugging 附属 4
- **同向不计分歧：** 压力测试场景 5 件；`plan-/spec-document-reviewer-prompt.md` 双方均已删
- **顶层：** `README.md` 中文重写；`LICENSE` 与官方一致；`CLAUDE.md` Lite 独有；官方 tests/（仅取压力场景 5 件）· scripts/ · AGENTS.md · package.json · index.js · gemini-extension.json · assets/ · docs/ · CODE_OF_CONDUCT.md · RELEASE-NOTES.md 不接管

### 技能贴近度与有意差异

归一化行尾后 diff（官方 **v7.0.2** → Lite）：**对照层 6 个英文 SKILL.md**（清单见 `CLAUDE.md` 硬约束 1，diff 0–22，可直接套官方 patch）；其余 **7 个为改造层**（中文重译落位）。下次同步后更新基线。

**逐技能 diff（2026-12-17 对官方 v7.0.2 重算，`diff | grep -c '^[<>]'`）：**

| 技能 | diff 行 | 分级 | 形态 | 语言 | 同步动作 |
|---|---:|---|---|---|---|
| finishing-a-development-branch | 0 | 逐字相同 | 官方原文 | 英 | 直接套 |
| dispatching-parallel-agents | 9 | 贴近 | 英文 + 验证内嵌结构 | 英 | 小改 |
| systematic-debugging | 9 | 贴近 | 英文 + 2 处新增 + 删无出处断言 | 英 | 小改 |
| using-git-worktrees | 15 | 贴近 | 英文 + house form 表 | 英 | 小改 |
| verification-before-completion | 21 | 贴近 | 英文 + 铁律句 + When To Apply 瘦身 | 英 | 小改 |
| receiving-code-review | 22 | 贴近 | 英文 + 2 处正向配方 | 英 | 小改 |
| using-superpowers | 82 | 远 | 翻译交织 | 中 | 重译落位 |
| requesting-code-review | 141 | 远 | 翻译交织 | 中 | 重译落位 |
| writing-plans | 250 | 远 | 翻译交织 | 中 | 重译落位 |
| test-driven-development | 337 | 远 | 翻译交织 | 中 | 重译落位 |
| brainstorming | 420 | 远 | 翻译交织 | 中 | 重译落位 |
| executing-plans | 437 | 远 | 全文重写 | 中 | 设计级移植 |
| subagent-driven-development | 465 | 远 | 设计级重写 | 中 | 设计级移植 |

**对照层 drift 处置（剩余差异全为 Lite 有意保留）：**

| 类 | 位置 | 处置 |
|---|---|---|
| 已跟官方 | dispatching L68/73/76 | 措辞对齐；补 `# All three run concurrently.`；去加粗 |
| 已跟官方 | systematic L191/241 | 去加粗；`Ultrathink` → `Ultra-think` |
| 已跟官方 | receiving L30/127 | `CLAUDE.md violation` → `instruction-file violation`；电影梗 → 正向指导语 |
| 有意保留 | verification L10 · systematic L10/286 | 新增铁律句 2 处 + `Related skills` 交叉引用 |
| 有意保留 | dispatching L86/162 | `Spot check` 内嵌进 Integrate 步骤，优于官方独立 Verification 节 |
| 有意保留 | receiving `Response Wording` | 正向配方 vs 官方禁止式——Match the Form 改造 |
| 有意保留 | worktrees L93 / house form | 精简 1 行注释；表 7 行 vs 官方 5 行 |

**字节数红线：** Claude Code 压缩后重附技能截断在 20,000 字符；Lite 红线 16 KB（16,000 bytes，留 20% 余量）。2026-12-17 实测最大 SDD 14,947 / writing-plans 14,016 / brainstorming 11,315 bytes，**全部低于红线**——拒绝官方「拆 references/」的依据。

**语言分层裁决（2026-09-28；finishing 2026-09-30 归入）：** 对照层（6 个英文清单文件，diff 0–22）英文（保住直接套/小改同步）；改造层（其余 7 个，diff≥82）中文。清单见 `CLAUDE.md` 硬约束 1（权威源）。

**辅助文件（v7.0.2）：** `code-reviewer.md` diff=292 / `implementer-prompt.md` diff=314 重写级；`writing-good-tests.md` diff=230（Lite 66 行 vs 官方 198）；systematic-debugging 4 附属文件 diff=0，`find-polluter.sh` 仅注释折行 diff=5；Lite 独有文件零冲突；测试夹具一律英文。
