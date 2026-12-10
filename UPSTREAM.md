# 上游跟踪台账

**Fork 点：** superpowers **v5.1.0**（2026-04-30）
**当前上游：** superpowers **v7.0.2**（2026-11-03；2026-12-07 `git ls-remote --tags` 核实为最新）
**Lite 版本：** `7.0.2-l5`（6.4.1 系列：l1=四轮对比修复+完备性证明；l2=插件市场结构；l3=语言分层，对照层回退英文；l4=审查收敛 + 文档审计合并。7.0.2 系列：l1=同步四个上游版本 + hooks 安全修复；l2=判据加「减少人确认」+ 确认轮次减半；l3=提示面审计（目标 Opus 5）+ Agent 避坑五项；l4=README 重写与对照基线校正；l5=三层文档结构 + 设计层契约边界 + brainstorming 瘦身 + 设计文档内容判据）
**上次同步：** 2026-12-07（v6.4.1 → v7.0.2，跨 v6.4.2 / v7.0.0 / v7.0.1 / v7.0.2）· 上次 2026-09-23（v5.1.0 → v6.4.1）
**发版：** v6.4.1-l1（commit 2a7e5a1）· v6.4.1-l2（commit 2106fce）· v6.4.1-l3（commit 6b1f904）· v6.4.1-l4（commit 6a73f77）· v7.0.2-l1（commit f06fef5）· v7.0.2-l2（commit 3c9d3fb）· v7.0.2-l3（commit a53f6b9）· v7.0.2-l4（commit 8f023b0）· v7.0.2-l5（commit c6801b0）——历史轮次见文末索引

上游每个版本的变更都记在官方 `RELEASE-NOTES.md`。**同步时先读它**，不必重跑全量 diff。

Lite 的立场：**跟着官方走，只做优化与简化**。每项上游变更都要裁决（采纳/拒绝/已同构），并记下原因——原因比结论重要，否则下次同步会重复争论同一个问题。

---

## 判据

按优先级排序，冲突时取靠前的：

1. **减少不必要的流程** —— 大模型能力足够时，防傻步骤应当删掉
2. **减少 token** —— 尤其是每会话重复付费的部分
3. **高质量交付** —— 漏检是真实损耗，不因「省」而牺牲
4. **最少代码 / 能复用就复用** —— 不新增维护面
5. **避免过度设计** —— 不为假想的未来需求留钩子
6. **减少人确认** —— 用户要回几次也是成本（2026-12-08 新增）

**第 6 条的位置是刻意的：** 它兜底决胜（前 5 条判不出差异时用它），并强制每个改动都把「用户要回几次」量出来。**高质量在它之前**——会改变实现方案、猜错整段返工的问题该停下来问，不能为省确认而漏澄清。人的时间比 token 贵，但不比交付质量贵。

---

## 已采纳

| 上游项 | 引入版本 | 落点 | 采纳原因 |
|---|:--:|---|---|
| **Native 内联执行**（`executing-plans` 从 64 行 stub 重建） | 6.4.1 | `executing-plans/`（新建） | ①成本阶梯断层：Bounded 无计划、SDD 最贵，缺中间档；②官方明说紧耦合任务不该用 SDD；③无子代理工具的平台（Codex/Copilot/Gemini）原本无路可走 |
| **执行交接二选一 + 成本说明 + 按计划推荐** | 6.4.1 | `writing-plans/SKILL.md` | 让用户主动选更便宜的路径；与 HARD-GATE 兼容 |
| **SDD `when-to-use` 门槛** | 6.4.1 | `subagent-driven-development/SKILL.md` | 官方决策树明说紧耦合 → 不用 SDD |
| **bootstrap 压缩**（图→散文、折章节） | 6.1.0 | `using-superpowers/SKILL.md` | bootstrap 每会话注入；125 行 → 79 行 |
| **TDD：项目测试套件定义 green** | 6.4.1 | `test-driven-development/SKILL.md` | 官方 12 次探针 11 次只跑被点名测试文件，隔壁坏测试无人发现 |
| **审查员禁预判 / 只读 / 「无法从 diff 判定」** | 6.0.0 | SDD / `spec-reviewer-prompt.md` / `code-reviewer.md` | 真实会话抓到控制器教审查员忽略 finding；审查员 `git checkout` 曾孤儿化 commit。**补记：官方也落在 `code-reviewer.md`**，原台账漏记导致最贵的整体 code-reviewer 席位长期无只读约束 |
| **整体审查 BASE 用 `git merge-base origin/main HEAD`** | 6.4.1 | SDD / `spec-reviewer-prompt.md` / `requesting-code-review/SKILL.md` | 裸 `origin/main` 在 main 前进后把新文件显示成幻影删除。**补记：官方也落在 `requesting-code-review:28`**，原漏记 → Lite 该行曾写「或 origin/main」自相矛盾，已修 |
| **finishing：菜单不展示「丢弃」** | 6.2.0 | `finishing-a-development-branch/SKILL.md` | 「丢弃」与「合并」并列展示等于推销销毁已测试的工作 |
| **finishing：worktree 移除被拒不自行 `--force`** | 6.3.0 | 同上 | 被拒 = 该 worktree 有别处不存在的文件，`--force` 永久销毁；改停下、列文件、征询用户 |
| **writing-skills：`Match the Form to the Failure`** | 6.0.0 | （该技能已删除） | 对输出形状问题禁止式实测比无指导还差——结论已移用至「审计方法学」与 SDD 重写 |
| **修 `@file` force-load 引用（3 处）** | 6.0.0 | TDD / writing-skills | `@file` 语法立即 force-load，烧 200k+ 上下文——直接命中判据 2 |
| **brainstorming 意图回述**（发现意图→回述供纠正→带进设计） | 6.4.1 | `brainstorming/SKILL.md` | 官方头号新增，漏检设计方向的源头；请求已含目的时直接回述，不加流程长度 |
| **code-reviewer `Declined to judge` 清单 + 合理用户期望判据** | 6.4.1 | `requesting-code-review/code-reviewer.md` | spec 沉默 ≠ 许可；搁置判定逐条上呈，不被静默丢弃 |
| **文档审查自审化** | 6.0.0–6.4.1 | brainstorming / writing-plans | 官方 `Self-Review` 明写 "not a subagent dispatch"。**注意：**官方自审 4 项含 `placeholder scan` 与 `scope check`，Lite 已补（v1） |
| **Native 末尾审查用最强模型** | 6.4.1 | `executing-plans/SKILL.md` | 内联执行省了每任务 fresh context，末尾审查员是整轮唯一一次买独立视角，不该降级 |
| **计划 `Spec:` 指针** | 6.3.0 | `writing-plans/SKILL.md` | 计划冲突对着设计裁决，而不是猜 |
| **小任务合并派发** | 6.3.0 | SDD | 每次派发重付数十 k 固定开销，同形小任务最付不起 |
| **禁嵌套派发** | 6.3.0 | SDD | 嵌套 = 重复审查席位 + 上下文树指数爆炸 |
| **计划文件 Rulings 区** | 6.3.0 | SDD / writing-plans | 原先冲突上呈，改为记 Ruling 继续 |
| **审查-修复收敛**（一轮审查 + 逐条核对 + 冲突上呈，轮数上限 2） | — | SDD / EP / 两个审查员模板 | 修复制造新审查面，「修完重审」结构上无终点；审查是判断不是测量，同一 diff 多轮结论本就漂移。核对表的输出形状封死「再报一轮新问题」的入口 |
| **设计文档自审合并为一次**（占位符/一致性/范围/歧义/YAGNI/完整性/需求一致性） | — | brainstorming | 两场审计维度重叠，第二场纯付 token；一次跑完、就地修复、不重新审阅 |
| **计划文档审查改派子代理** | — | writing-plans | 计划有客观结构面（依赖图环、文件冲突、Task 引用）可由外部审查员独立验；作者写长计划时容易漏依赖 |
| 三路径分类 Spike / Bounded / Architectural | 6.3.0 | brainstorming | （fork 前已同构，此处归类采纳） |
| Global Constraints 逐字块 | 6.0.0 | writing-plans | |
| 每任务 Interfaces（Consumes/Produces，Lite 升级为 DAG 自动分层） | 6.0.0 | writing-plans | |
| Review Focus 章节 | 6.4.1 | writing-plans | |
| 工作区 plan-scoped（`.superpowers/sdd/<plan-slug>/`） | 6.2.0 | SDD | |
| 暂存文件移出 `.git/` | 6.0.3 | SDD | |
| 每次派发声明模型 | 6.0.0 | SDD | 缺省继承会话模型 = 静默击穿分档 |
| 审查员用 `file:line` 举证 | 6.0.0 | spec-reviewer-prompt | |
| `writing-good-tests.md` 替代 `testing-anti-patterns.md` | 6.2.0 | TDD（Lite 重写 66 行） | |
| **hooks 三件安全与兼容修复** | 7.0.0–7.0.2 | `hooks/`（字节级换官方） | `run-hook.cmd` 修**当前目录 `bash.cmd`/`where.bat` 劫持**（仓库可植入、session start 触发）、per-user Git 支持、过滤 WSL launcher、传递 ERRORLEVEL（原来失败也报成功）；`session-start` 零子进程 + 无 bash 时 fallback；`hooks.json` 加 powershell 形式（Copilot on Windows）。安全洞优先，零本地化语义——官方仍读 `skills/using-superpowers/SKILL.md`，Lite 中文 bootstrap 直接生效 |
| **`awk '{print $1}'` → `cut -d' ' -f1`** | 7.0.0 | requesting-code-review | Claude Code 把 skill body 里的 `$1` 替换成参数词，带参数调用时 base-SHA 命令即废 |
| **调试示例不再打印 secret 值** | 7.0.0 | systematic-debugging | `${IDENTITY:+SET}` 与 `env \| grep IDENTITY` 都把签名身份值回显进日志；改为只报是否设置 |
| **压力测试场景移出 `skills/`** | 7.0.2 | `tests/systematic-debugging/pressure-scenarios/` | CREATION-LOG + 4 个 test-* 开头是「This is a real scenario. You must choose and act」，agent 中途检索到会当成真任务。smoke 增第 5 类断言守住（已做灵敏度验证） |
| **步骤合格判据：恰好一个合理实现** | 6.4.2 | writing-plans | 「无歧义，不是完备」比时间估算更本质：测试步给名+断言、代码步给签名+文件+spec 值（body 由实现者写）、验证步给命令+通过输出、跨任务引用走 Produces/Consumes |
| **篇幅比例自审（Proportion）** | 6.4.2 | writing-plans | 计划几倍长于 spec 就是代码转录——直接钉住 Lite「计划是契约不是代码副本」的核心 |
| **问问题纪律** | 7.0.2 | brainstorming | 只在答案会改变构建内容、且现有材料没回答时才问；没说 why 先问 why；有可命名的选择给选项+推荐；不问流程问题。官方实测 filler questions 41→23 |
| **`.superpowers/sdd/.gitignore` 只在不存在时创建** | 7.0.0 | SDD | 每次覆盖会毁掉仓库自己提交的版本（例如要跟踪某些产出） |
| **实现者视角纳入自审第 8 维** | 7.0.0 | brainstorming | 官方派 fresh 子代理拿 builder 视角；Lite 用「换身份重读」覆盖——作者握有全部讨论上下文，换视角比换人便宜。**部分采纳：要视角，不要派发** |
| **计划审查改回作者自审** | 6.4.2 | writing-plans | 官方明写 "not a subagent dispatch" + "fix and move on" 并删了模板。**推翻 Lite 2026-09-30 的「计划侧派子代理」裁决**；DAG 机械约束（依赖环 / 文件冲突 / Task 引用）改为自审里的机械核对步骤——机械可验的不该花一次派发 |
| **设计一次呈现，不逐章节批准** | 7.0.2 | brainstorming | 原「每个章节获得用户批准」把一次呈现拆成 N 轮往返（Architectural 全程要用户回 8–10 次）。改为一次呈现整份设计、用户指出要改的章节 → **全程 3–4 次**。官方 v7.0.2 同向。**代价已知**：失去逐章节早期纠偏，赌「整份一次看完」成本更低；真实任务返工变多则退回 |
| **finishing 整体复用官方原文**（含平台中立 PR 创建 + 基线分支防护） | 6.4.1 | `finishing-a-development-branch/SKILL.md` | diff 205→0 归入对照层，消灭维护面（判据 4）；官方正文已覆盖 Lite 两条独有合理化条目，且多一条 Lite 缺失的基线防护。**代价：** 放弃该文件中文化、吊销「硬编码 `gh`」裁定——核销明细见基线表末段 |

### 已拒绝

| 上游项 | 引入版本 | 拒绝原因 | 错判代价 |
|---|:--:|---|---|
| **ledger / `progress.md`** | 6.0.0 | 计划文件 checkbox 已是唯一持久化真相源；再造一份只会制造第二个会不同步的真相源 | 上下文压缩后需从 `git log` 恢复，多花几轮 |
| **SDD/EP 执行脚本（`task-brief` / `review-package` / `sdd-workspace` / `task-start` / `task-done`）** | 6.0.0–6.2.0 | 用 offset/limit 行号指针 + 子代理自跑 git diff 以更低成本达成同样目的；脚本还引入自身缺陷（参数解析、CRLF、执行位丢失）。**保证已用规则逐项承接**：围栏检查、range 守卫、`git clean` 警告、TDD 证据 | 派发 prompt 略长；无功能损失 |
| **任务级独立审查**（每任务一个 reviewer；连带删除 `task-reviewer-prompt.md` / `re-review-prompt.md` 两模板） | 6.0.0 | 末尾整体审查门控已覆盖。**复核更正原范畴错误：**官方 Native 能省每任务审查，是因为同时付了三样补偿物（brief 作 spec、ledger 作记忆、TDD 作每任务门控），Lite 三样都不成立 | 任务级问题暴露更晚，修复成本略高 |
| **两审查员→一**（v6.0.0） | 6.0.0 | Lite 是整体审查门控（spec 必跑 + code 按交付物），不是每任务双审——机制不同构，无从承接 | 无 |
| **`diagnosing-superpowers`**（20 文件 857 行） | — | 会话事后诊断，与轻量目标无关 | 无 |
| **writing-skills 整技能**（7 文件：SKILL.md / anthropic-best-practices / persuasion-principles / testing-skills-with-subagents / examples / graphviz-conventions / render-graphs.js） | — | **用户决定删除**（2026-09-24）。方法论精华（`Match the Form to the Failure` 等）已提炼进「审计方法学」并用于 SDD 重写 | 失去元技能入口；其核心结论由台账方法学节承接 |
| **官方 `Real Example from Session` 26 行英文案例** | — | 官方 6.4.1 仍保留 → 删除会是 Lite 单方面偏离 | 无 |
| **平台映射 `claude-code-tools.md`** | — | 内容 100% 是被 Lite 拒绝的 one-layer-down | 无 |
| **视觉伴侣 server + `visual-companion.md`** | — | 官方 6.0.0 加 per-session key，Lite 版无鉴权（同网可读整个 brainstorm 或注入事件）→ 整体删除，消除无鉴权洞；连带使「零脚本」宣称成立 | 失去可视化界面；可接受 |
| **#2320 控制器降档嵌套** | 6.4.1 | Lite 极简路线：主会话即控制器，嵌套降档徒增复杂度；要省成本直接换更便宜的会话模型 | 深度成本敏感场景少一档省法；可接受 |
| **#2089 审查员重读不可读证据** | 6.3.0 | 部分承接：「无法从 diff 判定」+ 按需读代码已覆盖主语义；重读 vs 重跑的显式区分不引入（零脚本路线） | 极端场景审查员多跑一次套件；可接受 |
| **Kimi/Pi/Antigravity/Devin/Hermes/Grok/OpenCode/Muse/Qwen 平台** | 6.0.0–6.4.1 | Lite 只支持 Codex/Copilot/Gemini 三平台 | 少数平台用户不可用 |
| **`spec-document-reviewer-prompt.md`**（设计文档审查员模板） | — | **用户裁决删除**（2026-09-30）。设计文档审计改为作者一次自审（占位符 / 内部一致性 / 范围 / 歧义 / YAGNI / 完整性 / 需求一致性），不派子代理；该模板在 `skills/` 内本就零引用（官方与 Lite 两边都是孤儿） | 无——自审清单已覆盖其全部检查项 |
| **pre-flight 预检** | 6.0.0 | 上移至 writing-plans DAG——依赖在分层时已解析 | 无 |
| **SDD 拆 7 个 `references/`**（抗压缩） | 7.0.1 | 官方为防 Claude Code 压缩后重附技能截断在 20,000 字符而拆（fix-loop / final-review / handling-reports / resuming / preflight / batching / cannot-verify）。**Lite 瘦身已达标**：实测最大 writing-plans 14,767 / SDD 14,359 / brainstorming 14,141 bytes，全 <20,000，且少 7 个维护面 | 无 |
| **每任务五轮 fix loop** | 7.0.1–7.0.2 | Lite 早已拒绝任务级审查；整体审查已改「一轮 + 逐条核对 + 冲突上呈（上限 2）」。官方 v7.0.1 报告的「压缩丢了五轮上限、一个任务跑 18 轮修复」正是每任务循环失控——Lite 结构上没有这个循环 | 无 |
| **删 `CLAUDE.md`（改读 AGENTS.md）** | 6.4.2 | 官方理由是「Claude Code 只在没有 CLAUDE.md 时读 AGENTS.md，留着会遮住真指南」。**Lite 没有 AGENTS.md**（不接管），该理由不适用；Lite 的 CLAUDE.md 是 28 行项目指引，删了会丢硬约束 | 无 |
| **`plan-document-reviewer-prompt.md`** | 6.4.2 | 官方删除（"Nothing referenced it"）。Lite 2026-09-30 曾接回并派子代理，2026-12-07 撤回并删除——见「已采纳」末行 | 无 |

### 已独立同构（双方各自走到同一设计，无需动作）

| 机制 | 说明 |
|---|---|
| 三路径分类 | 官方 6.3.0 加入时 Lite 已有（fork 前自研） |
| 计划文件 `## Rulings` 承接官方 ledger | **优于官方**——计划文件受 git 跟踪，官方 ledger 是会被 `git clean -fdx` 毁掉的 scratch |
| diff 走文件 / 子代理自跑 | 指针化 + 自跑 diff，同构且更简 |
| workspace plan-scoped（规则级 plan-slug） | 与官方同构 |
| plan-scoped workspace / review-package range 守卫 | 规则级承接 |
| 全库压缩运动 | fork 时已删（Lite 天然更简） |
| writing-good-tests | Lite 重写版（66 行 vs 官方 198） |
| **三档工作量分类** | 官方 v7.0.0「quick clear task / small change in chat / design document」= Lite 的 Spike / Bounded / Architectural（fork 前自研，官方晚半年走到同一处） |
| **计划记录决策而非代码转录** | 官方 v6.4.2 的核心改动 = Lite 的核心差异。官方实测计划耗时降至 1/4、token 降至 1/3、9/9 通过缺陷探针；**Lite 更严**——官方仍允许签名 + 算法 body，Lite 步骤只写测试描述与验收标准 |
| **审计一轮、修完继续** | 官方 v6.4.2 writing-plans「fix them inline. No need to re-review」+ v7.0.0 builder check「That's the only round of questions」= Lite 2026-09-30 的收敛哲学 |
| **未闭合代码围栏防护** | 官方 v7.0.2 修 task-brief 把 177 行任务读成 1,159 行；Lite 零脚本，用规则覆盖（「计划含代码围栏时先确认命中行不在围栏内」） |
| **技能抗压缩** | 官方 v7.0.1 拆 references/ + 加 20,000 bytes 测试；Lite 用瘦身达标（全库最大 14,767 bytes），两条路同一目标 |

---

## Lite 独有（官方没有）

| 机制 | 价值 |
|---|---|
| **指针化派发**（`offset`/`limit` 行号窗口） | 用规则替代脚本，正文物理上不进上下文 |
| **审查按交付物分流**（spec-review 必跑；code-review 仅交付物含可执行代码时） | 免掉对 Markdown 无效的审查项。**防回退论证（勿删）：** code-review 的检查项（错误处理、类型安全、Schema 迁移、安全隐患）对技能 Markdown 是无效项——无控制流、无类型、无运行时、无 schema，硬跑只产噪音 finding，并诱使修复者为过审改写文档措辞。需求侧对文档完全有效（漏需求/曲解/范围蔓延/任务间接口不一致在文档里同样成立）。夹带内嵌代码片段时只审片段——防一刀切 |
| **零辅助脚本**（官方 SDD 3 个 + executing-plans 2 个） | 无脚本自身缺陷，无维护面 |
| **「轮次比 token 单价更重要」** + 审查员/实现者的中档模型地板 | 官方只按任务类型推荐模型，未考虑轮次成本 |
| **Prompt Caching 前缀稳定** | 命中缓存按 10% 计费 |
| **ASCII → Mermaid 双阶段图表** | 交互快迭代，文档正式表达 |
| **契约与接口章节** | 并行的前提；官方只有 Interfaces 块而无自动分层 |
| **Consumes 文件指针**（`(@路径)`） | 下游子代理直接 Read 契约定义，免去全库 Grep |
| **「固定开销 × 任务数」判据** | 每次派发重付数十 k token 启动开销，任务少时占大头 → 判据从「任务多就走 SDD」变为「隔离收益抵得过启动费才走 SDD」（实测见「成本校准」） |
| **TDD 测试输出重定向** | 全量套件日志数千行；重定向到文件 + grep 失败名与汇总行，只读关键行回上下文 |
| **插件名 superpowers 与官方同名互斥** | 库内几十处 `superpowers:xxx` 技能引用不改前缀，改前缀=全库改动+每次同步多维护一层差异；Lite 语义即「官方替代品」，不能与官方共存。**2026-09-30 实证：** 两个同名源曾并存于本机（`superpowers@superpowerslite` + `superpowers@claude-plugins-official` 5.1.0），升级 l4 后已卸载官方源解除歧义。**连带坑（推断）：** 卸载同名官方插件后 `superpowers@superpowerslite` 变为 `disabled`（`claude plugin list` 可见），hook 不再注入、技能不加载——`claude plugin enable superpowers@superpowerslite` 恢复。同名卸载可能按名字匹配误伤，发版更新后务必复查 `plugin list` 状态列 |
| **同名并存复发与根治**（2026-12-07） | 官方版 10-22 又被装回（v7.0.0，`installedAt == lastUpdated`，**非自动更新**；`autoUpdatesChannel` 只管 Claude Code 自身）。根因：`claude plugin uninstall` 会**删掉** `settings.json` 的 `enabledPlugins` 条目，而不是留 `false`——重装时默认启用，于是并存复发。**根治顺序：`disable` → `uninstall` → 显式写 `"superpowers@claude-plugins-official": false` 墓碑**，并把 Lite 显式设 `true`（不靠默认启用）。`plugins/blocklist.json` 是 Anthropic 服务端下发的安全名单（带 `fetchedAt`，会被刷新覆盖），**不可用作本地屏蔽** |
| **NOTICE.md 衍生声明** | MIT 衍生分发合规（LICENSE 与官方逐字相同，衍生声明单独成件）——勿删 |
| **插件工程面（l2 定界）** | **接管**：`.claude-plugin/`（plugin.json + marketplace.json，自建市场 `superpowerslite`）+ `hooks/` 三件原样拷贝（注入器读 Lite 中文 bootstrap 直接生效，脚本无本地化语义）。**不接管**：tests/、scripts/、AGENTS.md、package.json、index.js、gemini-extension.json、assets/、官方 docs/（移植文档）、CODE_OF_CONDUCT.md——超出「中文轻量技能库」最小必要面 |
| **审查-修复收敛**（一轮审查 + 逐条核对 + 冲突上呈） | 官方是「修复后重跑审查，5 轮自裁」。但修复制造新审查面，重审结构上没有终点；审查是判断不是测量，同一 diff 多轮结论本就漂移——真实会话出现「第三轮推翻第二轮、据改反了」。Lite：完整审查只跑一轮 → ONE fix → 逐条核对（已修 / 判不成立 / 延后）→ 仅「本次修复引入且指认得出 `file:line`」的缺陷可开第二轮（上限 2）；**结论冲突不自动改反**，写进「结论冲突清单」上呈用户 |
| **最小结构冒烟测试**（`tests/smoke.sh`） | 3 项机械断言（frontmatter 合法 / markdown 引用文件存在 / `superpowers:` 技能引用可解析），零依赖，已做灵敏度验证（注入坏引用即红）。官方 66 个测试不适用 Lite 结构——机械约束自动化，判断类留给审查 |

> ⚠️ 注意：官方 6.1.0 曾把 bootstrap 的图换成散文（理由是每会话成本）。Lite 的双阶段图表策略用于**设计文档**，不与 bootstrap 冲突——两处用途不同。

---

## 已裁定等价 / 更优，勿再标记为缺陷

历轮对比中实测确认与官方等价或更优的设计——**勿修复，勿再标记**：

| 项 | 裁决 |
|---|---|
| setup 并入所属任务 | 可接受弱承接 |
| 每任务审查员移除 | CLAUDE.md 决策 5/6 明文的核心取舍 |
| 修复循环 3 轮上呈 vs 官方 5 轮自裁 | 与门控文化自洽的有意分歧 |
| ~~finishing 硬编码 `gh`~~ | **已吊销（2026-09-30）**——finishing 整体复用官方原文，改用官方平台中立写法（`forge's tooling` / creation URL），此项不再是 Lite 独有分歧 |
| UPSTREAM 历史条目带作废标注 | 非死链 |
| 升级失效有双警告 | 运行时察觉 = 已知待办「版本标记」 |
| 无子代理平台兜底 | 两侧等价 |
| EP「不派二次审查」 | 与官方有意对齐 |
| `## Verification` 并入 §4 | 无损合并 |
| 删 Pre-flight 改由 writing-plans DAG 表承接 | 好的简化 |
| `Common Rationalizations` → 红线（writing-skills 删除前） | 好的简化 |
| 文档自审不派子代理（方法论议题） | **两侧都维持自审**。spec 侧：自审输入是「自己刚写的文档」已在上下文中，不产生新污染（2026-09-30 合并为一次审计，2026-12-07 加实现者视角第 8 维）。plan 侧：2026-09-30 曾裁决改派子代理，**2026-12-07 撤回**——官方 v6.4.2 明写 "not a subagent dispatch" 并删了模板；DAG 机械约束（依赖环 / 文件冲突 / Task 引用）改为自审里的机械核对步骤，机械可验的不该花一次派发 |
| 外部记忆（NOTES.md / ledger 议题） | 维持计划文件承担（checkbox + Rulings 区）——复用已在工件，避免第二真相源 |
| 判据排序议题（质量优先 15× token 换 +90%） | 维持「减少流程 > 减少 token > 高质量」——论文基线是无外部记忆的单 agent，Lite 已用指针化+报告契约吃掉大部分污染 |
| `requesting-code-review` 的 `## 与工作流的集成` | Lite 独有，非冗余 |
| SDD / EP 主动重写 | 不适用「官方简化」判据 |
| TDD「为什么顺序重要」节 | 官方实测删整节降级（8/10→5/10），Lite 已补回 5 条论证（约 +8 行，非恢复整节） |
| `.gitignore` 忽略 `docs/`（spec/plan 不受控） | 维持现状（2026-09-28 用户裁决）——docs/ 是开发 superpowers 自身的工件目录，非用户交付物；换机/clone 丢计划的后果已知悉接受。将来需要跨机协作再议 |
| 8 条纯推理机制补实测 | **重开**（2026-12-08）——原 2026-09-28 裁决为「关闭，待反例出现再测」。**反例已出现 4 个**：① 外部实测关掉 Superpowers 画鹈鹕反而更好（n=1 创意任务）；② 官方 v7.0.1 报告 SDD 压缩后丢五轮上限、**一个任务跑 18 轮修复**（流程本身成故障源）；③ 官方 v7.0.2 自砍 brainstorming 问题，filler questions 41→23；④ Anthropic 长任务 Harness 复盘去掉人为迭代轮次、LangChain Deep Agents v0.7 待办改按需。候选与方法见「待办」。**2026-12-10：候选 1/2/3 由用户直接裁决落地（未跑 A/B，见「提示面审计裁决」），候选 4（Spike HARD-GATE）仍待实测** |
| `copilot-tools.md` 去留 | 已删（2026-09-28 用户裁决 a）——核心映射 3 行内联进 using-superpowers 平台适配节，与官方 6.1.0 删除同向；无独立文件 = 无过期面 |

---

## 成本校准（2026-09-24 `/context` 实测）

会话基础开销 ≈ **102k tokens**（System tools 43.8k + MCP tools 39.6k + System prompt 9.8k + Memory 3.9k + Skills 4.9k），每次派发子代理要重付其中大部分；单个任务的实现内容通常只有 10–20k。**三条结论：**

1. **固定开销占单次派发的大头（约七至八成）**——「固定开销 × 任务数」由估计升级为实测；派发**次数**比派发**内容**大得多。
2. **瘦身技能正文的天花板很低**——全库比官方少 616 行折算数 k tokens，而工具定义一项就 83.4k。**不是方向错，是量级差两个数量级。**
3. **最大一笔在 Lite 范围之外**——不常用的话，**禁用 MCP server 比优化任何技能文档都有效**。Lite 不处理此层，仅知会以免在错误的量级上优化。

**不在本台账记录：** git 状态——`git log` / `git status` 是权威来源，记进台账只会制造第二个会过期的真相源（判据 4）。

---

## 审计方法学（历轮沉淀，下轮复用）

**十条规则：**

1. **子代理数字必须主控复测定数** —— haiku 审计+证伪复核双层质量超预期（v3：11 项 P0/P1 复核全确认、主控 20+ 项亲验零翻案），但复核员自己的 SDD diff 数字仍错 20 行（报 1045，实测 1025，主控定数）。盲区批评家是性价比最高的角色
2. **推演必须实测** —— v4 的 H3「静默失败」推演被主控临时目录双场景实测**证伪**（cp 报错、校验失败可见）
3. **主控也会带错前提** —— 写任务书前必须先查台账（v4 F 审计员纠正主控 3 处过时前提，台账本来就有正确答案）
4. **指导形态匹配失败类型**（`Match the Form to the Failure`）—— 纪律型失败用合理化对照表，输出形状问题用正向配方；禁止式对形状问题实测比无指导还差。2026-09-28 SDD 重写（498→143 行）即按此执行；同日全库措辞审查完成（writing-plans 占位符转配方、EP 红线转表、receiving-code-review 3 处转配方——TDD 的 loophole 清单属纪律型正确形态，保留）
5. **跨文件控制流矛盾机械可验，别留给审查** —— 2026-12-10 的审查门控缺陷（模板 ✅ 分支停在 06-20、正文已到 09-30）人读发现不了，因为两处从不同时被读。凡「同一件事在两处给规则」处，把 forbidden 旧串写进 `tests/smoke.sh`（第 6 类），并**负向验证断言真能捞到旧串**——不会失败的断言等于没有断言
6. **改路由必须同改 `description`，并追首提交定责** —— 2026-12-10 第二批 B6：只改 bootstrap 正文不改 brainstorming 的 `description`（「任何创造性工作之前必须使用」），技能照样被加载，改动等于没做。**触发文本才是路由面，正文是被路由后才读到的**。连带面清单：目标技能 description + 每会话注入的 bootstrap + README×2（首句 + Mermaid 节点）。另：判断某机制是「官方带来的」还是「Lite 自己加码的」，`git log` 追首提交 `fe98b18` 比读现状可靠——B6 追出来是 Lite 自己扩大的，B1 追出来官方更重，两项都与直觉相反
7. **对照类文档的基线必须随同步走，且写明主客体与时点** —— 2026-12-10 README 重写：12 行差异表 7 行化石 + 2 行说反，根因是对照面停在 fork 点而仓库已同步到 v7.0.2，台账「已独立同构」节记了 6 项、README 却仍列为 Lite 优势。**每次跨版本同步后，README 的差异表与台账同属必改面**，不是「文档有空再更新」。第二个坑是主客体与时点：同一轮里连犯两次——把台账「Lite 当时那份 server 无鉴权（官方 6.0.0 起已加 key）」写成「官方那个 server 无鉴权」；把「Lite 旧版确认 8–10 次」写成「官方要 8–10 次」（官方 `brainstorming:75-76` 也是一次批准）。**台账里的数字有两种主语：Lite 前后对比、Lite vs 官方。README 引用时必须回镜像取证，不能因为台账里有就直接搬。** 写「谁在哪个版本是什么样」时，主语和版本都不能省
8. **README 的目标读者是安装者，不是维护者** —— 2026-12-10 第二次迭代：事实全对也可能没用。判据排序、smoke 断言、字节数红线、「官方已同向」清单都是维护者/贡献者内容，占显眼位置会把要装的人挡在外面（当时全文 0 句「这解决你什么问题」，安装命令在第 57 行）。**漏斗顺序：价值主张 → 装 → 怎么工作 → 对比 → 适合谁 → 深度信息折叠。** 维护者内容降级折叠而非删除——删掉就回到失真
9. **抽象规则陈述不如一次具体走查** —— 2026-12-10 第三次迭代：读者读完「三路径」「门控」「分流」知道机制，不知道自己用起来是什么样。**说服力排序：一次真实场景的对话流 > 机制描述 > 对比表。** 反过来，表格是给已决定装的人核对的，不是用来说服人的——把它放在卖点前面会让人原地打转（当时 83 行 / 31% 在讲同一件事）。自审 README 时**以「第一次打开的陌生人」视角逐段过**，查三样：这一段对我有什么用、术语我认不认识、这句话是在说我还是在说作者自己
10. **改某层的产出物要求时，查三处——正文、附属文件、自审表** —— 2026-12-10 三层结构：把「模块接口签名」从设计文档移走后，`diagram-driven-design.md` 的「每个项目的设计文档必须包含此图」+ 画满字段的 classDiagram 示例 + 带精确签名的模块接口表仍在把签名拽回去；自审 8 维的「实现者视角」原判据「builder 拿这份文档能不能直接开工」在新规则下**必然**答不了「签名是什么」，会逼作者把签名写回设计文档。**自审判据是判据不是描述——它会主动逼作者违反新规则，而且正文中查不到。** 改产出物要求时这三处都要过一遍

**三个测量陷阱（Windows/Bash 环境）：**

- `$'\r'` 在 Bash 工具**不展开** → `grep -c $'\r'` 恒报「全行 CRLF」。正确：`tr -cd '\r' | wc -c`
- `grep -oP '[\x{4e00}-\x{9fff}]'` 恒返回 0，误报「零汉字」。正确：`perl -CSD -p{Han}`
- `diff` 未归一化行尾时每行都报不同、行数虚高数倍。正确：先归一化再 diff

---

## 提示面审计裁决（2026-12-10）

`/doctor prompt-audit` 对「本会话会加载的配置面」跑的一次审计（目标模型 **Claude Opus 5**）。范围：项目 CLAUDE.md + 13 技能与 3 个 prompt 模板 + `~/.claude/CLAUDE.md` + 已安装插件（只报告不改）。21 项发现，用户全部采纳。**未跑 A/B**——按用户裁决直接落地，效果需后续真实任务验证。

| 类 | 处置 | 原因 |
|---|---|---|
| **审查门控顺序矛盾（活缺陷）** | `spec-reviewer-prompt.md` ✅ 分支、`requesting-code-review` 三处、README×2 Mermaid 全改同轮制 | 09-30 收敛重写（`8abc1178`）改了 SDD 正文与模板 ❌ 分支，漏改 ✅ 分支（`a803408d` 06-20）与 requesting-code-review。后果：spec-review 报 ❌ 时走 ONE fix → 核对 → finishing，**code-review 整轮被跳过**，违反「含可执行代码必跑」。已加 smoke 第 6 类断言防回归 |
| **worktree 目录优先级自相矛盾** | house form 行改 `declared preference > existing dir > default`，对齐 Step 1b | 同文件两处相反、同 commit 无法定序 → 取规范章节（编号流程）为准，合理化表只是复述 |
| **SDD description 与行为不符** | 改「派子代理逐任务执行…要本会话亲自实现用 executing-plans」 | 原文「在当前会话中执行实施计划」读起来像内联，与 executing-plans 触发文本撞车 |
| **bootstrap 三处减法** | 1% 阈值 → 触发条件式 + 不确定默认调用（带理由）；清单 → 逐项核对；危险信号 12→5 行 | 判据 1/2。保留 trigger 文本的紧迫感（技能确实欠触发），删的是未测阈值与同义反复 |
| **对照层三处瘦身（英文保留）** | verification「任何积极表述都要先验证」压成「声称完成/通过/已修之前跑命令读输出」+ 删 2 条疲惫类 tic；receiving 致谢禁令簇转正向配方；systematic 删「95%」无出处断言 + 修破损标题 | Opus 5 本就自查，泛化门禁只增轮次；Match the Form：输出形状问题用正向配方。diff 21/22/13 仍全部 ≤60，对照层身份不变 |
| **迁移相对措辞** | `code-reviewer.md`「你不再派发子代理」→「你不派发子代理」 | 「不再」是对模型没见过的旧版本做 diff |
| **全局配置 7 处**（`~/.claude/CLAUDE.md`，**影响所有项目**） | 删 `<SYSTEM_OVERRIDE>` 包装；Read 200 行硬上限 → 条件式；grep 补 `✓✗Traceback` + 核对退出码；工程基线 → 按项目实际具备的验证手段；子代理模型 → 期望总成本 + 中档地板；询问门禁 → 只问会改变构建内容的；删危险/优秀信号重复表 | 三处与本项目技能直接矛盾（无构建却要求全量编译、最弱最便宜 vs 中档地板、不得跳过询问 vs 问问题纪律）。**PBE 状态机锁（00 节）原样保留**——本轮未提议改它；真要「无人批准绝不执行」应由 hook/permissions 兜底，散文门禁不可靠 |
| **镜像指令文件泄漏** | 旧镜像 `CLAUDE.md`、`AGENTS.md` → `*.upstream`（内容零改动）；换 v7.0.2 后官方已无 `CLAUDE.md`，只隔离 `AGENTS.md` | 读该子树会加载上游贡献者政策（94% 拒稿率施压、MUST 簇、PR 必须打 dev），投到 Lite 维护会话里。重命名既止住加载又保住逐字对照 |
| **镜像更新到 v7.0.2**（用户 12-10 指示） | 从 GitHub 取 v7.0.2 tarball（530KB / 309 条目 / 236 文件），先验路径穿越与完整性再替换；全量基线 + 文件层 + hooks 字节级重测 | `git ls-remote --tags` 核实 v7.0.2 仍是最新。**反证一条旧裁决**：v7.0.2 官方确实删了 `CLAUDE.md`，Lite 12-07「拒绝删 CLAUDE.md」落对了 |
| **核实为无缺陷** | `codegraph_node` 不改 | `codegraph --help` 确有 `node` 子命令且明示与同名 MCP 工具同输出；本会话未暴露 ≠ 不存在 |
| **项目 CLAUDE.md** | 零发现 | 13 技能数 / 三处版本号 / smoke 第 4 类 / SessionStart hook / 全部引用路径逐项核对通过 |
| **范围外顺手修** | README×2 badge `v6.4.1` → `v7.0.2` | 与 CLAUDE.md 的当前上游声明不一致 |

### 第二批：Agent 避坑指南启发（同日，用户「都做」+【确认执行】）

外部文章（Anthropic Agent 九大坑）指出三类坑：**每步审查 / 写死流程 / 强制路由**。据此复审 Lite，得 6 项候选。取证方式：真实 v7.0.2 镜像逐条对照 + `git log` 追首提交 `fe98b18`，区分「官方带来的」与「Lite 自己加码的」——**两项结论反直觉**（B1 官方比 Lite 更重、B6 是 Lite 自己扩大的）。

| 项 | Lite 现状 | 处置 | 原因 |
|---|---|---|---|
| **B1 末尾 fresh 子代理审查** | SDD / executing-plans 末尾派 fresh 子代理做整体审查 | **不动，待实测** | 官方 v7.0.2 同设计且更重（每任务都审）。这是 Lite 核心机制，靠推理改它风险最大；按实测方法跑 A/B 再定 |
| **B2 并行无硬顶** | 同层任务全量并发，无上限 | 加**并行硬顶 20**，除非用户明确要求更多 | Opus 5 比前代更爱派子代理；`model-migration.md` 明示确定性 spawn 上限比散文劝诫可靠 |
| **B3 控制器禁令与核对阶段冲突** | 纪律表禁「读代码」，门控第 3 步却要求控制器核对修复 | 禁令收窄为「做完整审查（inline 审全量 diff）」，显式标注**唯一例外：核对阶段自取 `FIX_BASE..HEAD` 的 scoped diff**；ONE fix 派发前记 `FIX_BASE` | 原文自相矛盾，执行时要么违规要么跳过核对。scoped diff 是窗口内的定点核对，不是重审——上下文经济与禁令本意都不冲突 |
| **B4 分层算法写成伪代码** | 4 步伪代码 + 下方「分层原则」段重复 | 合并为**两条建边规则 + 不变量**（契约任务恒 Layer 0 / 同层文件无交集 / 无环） | 写死流程坑：算法步骤是给弱模型的脚手架，Opus 5 从不变量自己能推出分层。不变量机械可验，与自审「DAG 机械核对」同形。净减 7 行 |
| **B5 「我自己看 diff 更快」反驳单理由** | 只讲独立视角 | 补**上下文经济**：diff 与评估留在审查员上下文，只有 finding 回到协调者 | 对协调者而言这才是主要成本项；原文漏掉了 Lite 指针化设计的核心理由 |
| **B6 分类必须加载 brainstorming** | bootstrap 写「准备进入实现前：若尚未 brainstorming，先调用它」，三路径判定却已内联在 bootstrap | 收窄为**动手前先分类**（用 bootstrap 内联三行），**只有 Architectural 才加载 brainstorming**；门控行（先呈现、停下等批准）搬进 bootstrap 保全覆盖 | 强制路由坑。**取证反直觉**：首提交 `fe98b18` 原文是 `About to EnterPlanMode?`（与官方一致），是 Lite 后来自己扩成「任何实现前」——本次是收窄回原始设计，不是削减官方机制。**连带面必须同改**，否则改了不生效：brainstorming 的 `description` 从「任何创造性工作之前必须使用」收窄到 Architectural（触发文本是路由面，正文改了 description 没改照样被加载）；README×2 工作流首句与 Mermaid 分类节点 |

**顺手修的化石数字：** README×2「与官方差异 ≤ 15 行」已被实测证伪（verification 21 / receiving 22），改为指向基线表——数字权威源在台账，README 不复述（硬约束 2）。

**发版 v7.0.2-l3：** 版本号**七处**统一（此前 CLAUDE.md 只写「三处」，漏了 marketplace.json / CLAUDE.md 自身 / 台账版本行 / README 英文版）。新增 `tests/smoke.sh` **第 7 类断言**：以 `plugin.json` 为权威源核对余下六处，CLAUDE.md 与台账含多个历史版本号故**锚定版本行**（裸 grep 会被别处命中，断言等于没做）；负向验证六处对 `HEAD` 旧版本全部未命中——v6.4.1-l2 那次漏同步 CLAUDE.md 的故障从此机械可捞。CLAUDE.md 的「三处」改为指针 + 实际七处。

---

## README 重写与对照基线校正（2026-12-10）

用户指出 README 与现状差异过大、理念已变。取证后确认问题比「有点旧」严重：**「与官方的差异」12 行里 7 行是 fork 点（v5.1.0）时代的化石，2 行说反了**——而本台账「已独立同构」节早就记了官方追上来的 6 项。README 的对照基线从未随 12-07 那次跨四版本同步更新。

| README 原声明 | 对真实 v7.0.2 实测 | 判定 |
|---|---|---|
| 官方计划是代码副本 500-2000 行 | `writing-plans:141` "The implementer writes the body"、:158 "A plan longer than the code it describes has written the code instead" | 化石（v6.4.2 起同构） |
| 官方无契约机制 | `writing-plans:102-104` 已有 Interfaces / Consumes / Produces | 化石 |
| 官方自审跑两遍 + 两个孤儿模板 | `writing-plans:165` 一轮；两模板官方已删 | 化石 |
| 官方 executing-plans 仅 64 行 stub | 官方 **323 行**，:194 已有两条路径推荐话术 | 化石 |
| 官方设计纯文本无可视化 | `brainstorming:296` Visual Companion | 化石 |
| 官方只标记 TaskUpdate，进度丢失 | 官方有 ledger（`SDD:15,22`） | 化石（真差异是持久化**位置**） |
| 官方代码审查无架构检查 | `code-reviewer.md:77` 有 Architecture 节 | 半化石（真差异是文件级检查点） |
| 官方 Controller 自我审查 | 官方派 task-reviewer 子代理，每任务一审 | **说反** |
| 官方修复丢上下文 | `SDD:234` "fix-loop rounds 1-3 **resume this agent**" | **说反** |
| `claude plugins install superpowers@obra` | 官方 README 给的是 `@claude-plugins-official` 或 `obra/superpowers-marketplace` → `@superpowers-marketplace`；**`@obra` 不存在** | **命令错**，照抄必失败 |

**仍成立的差异**（重写后保留，全部实测）：官方明禁并行（`SDD:235`）· 每任务审查 + 5 轮 fix loop（第 4–5 轮升模型）· TDD 条件式（implementer:36 "if task says to"）· ledger 在 scratch · 修复 resume 同一 agent · 审查止于架构节 · 需跑 server.cjs。

**处置：** 双语 README 重写。定位从「官方落后、Lite 领先」改为**「判据驱动的取舍 + 仍然存在的真差异 + 诚实披露官方已同向的 5 项」**。首次把**判据 6 条排序**写进 README（此前完全缺席，包括 l2 的核心产出「减少人确认」与确认轮次 4 次）；新增「减法与机械守护」节（13 技能 / 14,953 bytes / 0 脚本 / smoke 7 类 / 并行硬顶 20 / `FIX_BASE` scoped diff）；补 `bash tests/smoke.sh` 作为贡献者验证入口；Mermaid 补 Spike 的 🛑（原图 Spike 无门控，与 HARD-GATE 矛盾）。**代价已知**：承认官方追上 5 项会让差异表变短——README 的可信度比差异数量重要。

**方案外同根修复：** `writing-plans:226/232/233` 三处也写着「每任务审查门」，而 `SDD:66` 明写**任务级只有任务自审**——拿一个不存在的机制当执行方式的选择判据。改为真实判据「上下文隔离」，并加 smoke 第 6 类断言（负向验证：旧版本 2 处命中）。

**本轮自纠一处：** 重写时把台账 :90 的「**Lite 当时那份** server 无鉴权（官方 6.0.0 起已加 per-session key）」误写成「官方那个 server 无鉴权」，主客体颠倒。实测官方 `server.cjs:115-150` 有 32 字节随机 key + cookie 镜像 + 防 DNS rebinding + chmod 600。已改为准确表述：Lite 零脚本的代价是失去浏览器可视化界面，不是官方有安全洞。**这正是本轮批评 README 的同一类错误**，说明根因不是「文档旧」而是主客体与时点混淆。

### 第二次迭代：信息架构按安装者漏斗重排（同日，用户指出读者错位）

第一次迭代修的是**事实准确性**，没动**目标读者**——那份 README 是写给维护者的。用户指出：看 README 的人是要决定装不装，得让他快速拿到「为什么装你 / 优点 / 方案 / 对比官方」。取证支持这个判断：**全文 0 句「这解决你什么问题」**；安装命令在第 57 行，前面 50 行都是理念；判据排序（维护者决策依据）、smoke 7 类断言与字节数红线（贡献者内容）、「官方已同向 5 项」（对安装者是反向说服）合计约占 23%，全在显眼位置。

**处置：** 按安装者决策顺序重排，内容不删只降级。① 首屏两句价值主张（只用**仍成立**的差异）→ ② **30 秒装上**（安装命令上移到第 22 行）→ ③ **你会得到什么**（每条三段式：官方怎样 → Lite 怎样 → **对你意味着什么**，术语翻译成后果）→ ④ 它怎么工作（三路径 + 两图）→ ⑤ 和官方的差异（9 行，去掉英文引文改中文直述）→ ⑥ **适合谁与不适合谁**（新增，含 4 条劝退项与覆盖式退路）→ ⑦ **深度信息**（4 个 `<details>` 折叠：已同向 5 项 / 判据 / 减法与机械守护 / 覆盖式安装）。安装命令从 57 行提到 22 行，前 6 节双语逐行对齐。

**自纠第二处主客体颠倒（同一轮内）：** 首屏曾写「官方一次完整流程要你回 8–10 次 → Lite 4 次」。实测 8–10 次是**Lite 旧版逐章节批准**的数字（见「已采纳」表「设计一次呈现」条），官方 v7.0.2 `brainstorming:75-76` 明写 "Their approval covers the approach and the design"——**官方也是一次批准**。该卖点整条撤掉，4 次降级到深度信息并显式标注「这是 Lite 自身前后对比，不构成对官方的差异」。「适合谁」里的「确认多」同步改为「每任务一轮审查、修复来回拉锯」。

**方法学教训升级：** 同一轮连犯两次同类错（server 鉴权、确认次数），证明「写明主客体与时点」靠自觉不够。**台账里的数字有两种主语——Lite 前后对比、Lite vs 官方——README 引用时必须回镜像取证，不能因为台账里有就直接搬。** 判据 6「减少人确认」量的是 Lite 自己的改进，天然属于前者。

### 第三次迭代：走查替代抽象卖点（同日，用户要求自审）

用户仍觉得排版与话术不好。**以「第一次打开仓库的陌生人」视角逐段审**，查出排版 8 处 + 话术 12 处，最根本的一条是**全文没有一个具体例子**——全是「三路径」「门控」「分流」这类抽象规则陈述，读者读完知道机制，不知道自己用起来是什么样。

| 维度 | 处置 |
|---|---|
| 首屏拥挤（标题 + 主张 + 3 badge + 7 导航链接挤在 center 块） | badge 3→2（去掉 PRs Welcome 与 fork 点版本号——新读者不知道 v5.1.0 是什么）；导航 7→4（只留装 / 怎么工作 / 对比 / 适合谁） |
| 价值主张以三个否定意象开头（官方排队、单独审、拉锯） | 改从**读者处境**切入：「让 Claude 按计划干活时，你大概遇到过三件事…」→ 对号入座，而非看两个产品互相比 |
| 卸载与安装是两个独立代码块，读者可能漏掉互斥卸载 | 合并为一块，首行注释说明条件 |
| 卖点三条模板化（h3 → 对比段 → 「对你意味着」引用块，共 18 行）；「按交付物分流」被降格塞进第二条的附注 | **改为「一次真实的走查」**：具体场景（给项目加导出 PDF）+ 对话流 + 四个步骤 + 两条岔路；后接三条精简卖点（各 2 行），不再用「对你意味着」引用块——它是主句，对比才是铺垫 |
| 第二张 Mermaid 与文字完全重复 | 删除（分流与一次修完在走查与差异表已说清） |
| 差异表前 4 行与卖点逐条重复；第 40–123 行共 83 行（31%）在讲同一件事 | 差异表 9→7 行（分流并入审查、可视化并入语言），**完整 9 行版移入折叠区不删**；卖点讲后果、表格给核对 |
| 深度信息首项是「官方已同向 5 项」——展开先看到劝退内容 | 挪到最后一项 |
| 卖点节术语泄漏（ledger / scratch / checkbox / Produces-Consumes） | 卖点节**零术语**：进度记录 / 临时目录 / 勾选框 / 依赖关系 |
| 自夸式措辞（「说实话」「诚实清单」「抄代码的捷径不存在」） | 全删 |
| 引号三种风格混用 | 中文统一「」，英文统一 "" |
| 「明确禁止」出现两次像指控 | 改陈述句「官方禁止并行派发实现者」 |

行数 266→249。8 个内链锚点机械核对全部可解析，details 4/4 配对，smoke 绿。

---

## 三层文档结构与契约边界（2026-12-10）

实战检验暴露的缺口：`E:\code\book` 的 spec 自发形成了**蓝图 → 设计 → 计划**三层（蓝图 1086 行定产品战略，B1 设计 678 行只写蓝图没定的部分），而 Lite 只有半条规则——`brainstorming:109` 写着「拆出子项目清单…每个子项目有自己的 设计文档 → 计划 → 实现 周期」，但清单**没有产出物**。同日复盘还发现设计层契约与新模型能力不匹配。逐项裁决：

| 裁决 | 内容 | 原因 |
|---|---|---|
| **结构由用户定，AI 只推荐** | 需求含多个独立子系统时，摆「两层（spec → plan）/ 三层（蓝图 → spec → plan）」两个选项 + 推荐，**用户定** | 原 `:109` 是自动触发器，等于 AI 替用户定了结构。选错结构 → 整份文档返工，属判据 3（高质量）优先于判据 6（减少确认）的情形。单子项目 Architectural 仍两层，净增确认 0 次 |
| **蓝图只定产品战略** | 写：意图与产品定义 / 全局约束 / 产品结构 / 主流程（用户视角）/ 子项目清单与顺序 / 已定裁决。不写：接口签名、数据模型、组件实现、测试策略、契约章节、Mermaid 正式图表 | 写细了，设计文档要么重述、要么冲突。蓝图**不适用**「契约与接口」章节、不产 Mermaid 正式图表——它是战略需求讨论 |
| **设计层契约四条，目录结构第一** | ① 目录结构（新增目录、职责与边界、既有目录落点、目录间依赖方向；**不写具体文件路径**）② 跨端契约（endpoint + 请求/响应**语义**）③ 命名约定 ④ 数据流图 | 目录结构是最重要的契约：改目录 = 文件大规模移动，比改签名贵；目录是职责的物理投影；多实现者并行时往同一处放文件会冲突；计划层的「文件结构映射」（`writing-plans:70`）以它为输入。**粒度分工**：蓝图无目录 / 设计文档目录级 / 计划文件级（`:70`）+ 逐字精确值（`:68`） |
| **设计文档去模块签名** | 删 `:124`（共享类型字段级）与 `:125`（模块接口签名）→ 归计划层 **Layer 0 契约任务** | 模型变强后签名可由计划层定死。**护栏未撤**：计划仍先于实现定死契约，分层并行的前提不变，只是换了层。**代价已知**：前端线从「设计文档完成」后移到「计划 Layer 0 完成」——原本人也要等端点合入，影响有限 |
| **三层都不出现具体代码** | 签名是契约、函数体是实现代码；后者三层都不写 | 「计划是验收契约，不是代码副本」的延伸 |
| **跨子项目接口归先做者** | 蓝图只定顺序与依赖方向；先做的子项目设计文档定义接口，后做的引用它 | 「蓝图不写接口」留下的空洞。book 的 B1 §7 已是这个形态——把 Plan A 的五张表当既成事实引用 |
| **边界声明 + 扩围标注（强制）** | 设计文档开头写三件事：蓝图路径 / 只写蓝图没定的哪些部分 / 蓝图已定的不重述不改动。改了蓝图已定决策须标「有意扩围」并说明理由 | **扩围可被审计是三层结构的核心价值**——没有蓝图，设计文档里每个决定都无对照面。book B1 §3 裁决 #2 已这样做 |
| **蓝图自审只跑 4 维** | 占位符 / 内部一致性 / 范围 / YAGNI | 「需求一致性」与「实现者视角」在蓝图阶段无意义——实现者看的是设计文档。跑全 8 维是给不需要的地方加流程（判据 1） |
| **路径** | `docs/superpowers/specs/YYYY-MM-DD-<topic>-blueprint.md` | 蓝图**不叫 `-design.md`**——book 项目里两者同名同目录，只能靠标题里的「蓝图」二字区分 |

**连带面（查所有调用点，漏改会直接矛盾）：** `diagram-driven-design.md` 的 `:147` 明写「每个项目的设计文档必须包含此图」且 classDiagram 示例画满字段与方法签名、`:178` 模块接口表带精确签名——不改会把签名拽回设计文档，与正文对着干。已改为：设计文档的 classDiagram 只画类型与关系、不带字段；模块接口表标注为**计划层用**；跨端契约表改写语义。自审 8 维的「实现者视角」原判据是「builder 拿这份文档能不能直接开工」——新规则下必然答不了「签名是什么」，**会逼作者把签名写回设计文档**，故改为「写计划的人能不能不问你就写出计划」并注明设计文档不需要让实现者直接开工。

**smoke 第 6 类加 4 条断言**（TDD：先 RED 确认 4 条全失败 → 改技能 → GREEN → 负向验证对 `HEAD` 旧版本 4 条全部可捞到）：蓝图规则存在 · 契约含「目录结构」· 不得再要求模块接口签名 · 不得再要求共享类型字段级定义。

**字节数警报（已解除）：** brainstorming 14,352 → 17,381 → **13,101 bytes**（同轮瘦身 −4,280，红线余量回到 35%）。

### 同轮瘦身：删模型本来就知道的与重复的

用户指出 brainstorming 太长——「很多模型知道的事情，就不必说明以及重复」。逐段审出**重复 9 组**（同一件事说 2–5 遍：「先分类说出口」4 处、「先呈现停下等批准」5 处、「探索项目上下文」4 处、「签名归计划层」3 处、「一次呈现整份设计」3 处、路径 3 处…）与**模型本来就知道的 14 处**。

删掉的典型：副标题（标题已说）·「知道应用类型 ≠ 知道用户为什么要它」·「回述要短」· **整段**「图不是装饰，是沟通工具」（常识论证）· 导航说明「以下小节服务于 Bounded 与 Architectural」·「先看项目状态」（重复 4 次）·「严格 YAGNI——移除不必要的功能」（自审表已有该维）·「简单内容几句话，复杂内容可到 200-300 字」（**过度规定**，字数不是判据）· ASCII 与 Mermaid 区别解释 ·「在现有代码库中先探索现有结构」（常识）· **整段**「为什么自己跑就够」（**裁决理由，该在台账**——违反硬约束 2 单一真相源）· 固定门控话术（**输出编排**，门控是控制不是话术模板）· 与 HARD-GATE 逐字重复的「阶段级授权」段 · 与「终端状态」重复的「实现」段。

合并：三条硬规则 → 两条（「分类必须说出口」已由前一句表达）· Red Flags 七行的「现实」列压到一句纠偏（保留配对形态，纪律型失败的正确指导形态）· 理解创意段的三层选项那条压成一行（蓝图小节已有完整说明）· 设计文档路径三处合一。

**保留的**：HARD-GATE（门控是控制）· 三条路径表 · 蓝图小节 · 契约四条 · **自审 8 维表**（这是判据不是描述——上一轮刚发现它会逼作者违反新规则）· Red Flags 配对表 · 两条硬规则 · 边界声明与扩围标注 · description frontmatter（路由面）。195 → 168 行。smoke 第 6 类 4 条断言全程守住三层结构锚点。

### 同轮再调：classDiagram 归计划层

用户指出 classDiagram 与接口表重合。逐项核实后**两张表性质不同**：

| | 裁决 | 原因 |
|---|---|---|
| **模块接口表**（接口 / 方法签名 / 说明） | **删** | classDiagram 的类里本来就有方法签名——同为签名，重合，删掉无损失 |
| **跨端契约表**（endpoint / method / request / response） | **保留** | classDiagram 画不出 **endpoint 路径、HTTP method、状态码**；book spec §6.3 还靠这类表承载 format 白名单、错误码映射、文案表 |
| **classDiagram** | 归**计划层** Layer 0 契约任务，**带字段与方法签名** | 完整契约一次表达，不需要第二张表 |

**顺带消除上一轮遗留的不一致**：契约四条（目录结构 / 跨端契约 / 命名约定 / 数据流图）里本就没有 classDiagram，而 `diagram-driven-design.md` 仍写着「每个项目的设计文档必须包含此图」——改契约四条时没给 classDiagram 重新定位。选定归计划层后两边彻底自洽：设计文档的「类型与模块边界关系」由目录结构（职责与边界、依赖方向）+ 数据流图（谁调谁）表达。

smoke 第 6 类再加 2 条防回退断言（不得写「每个项目的设计文档必须包含此图」· 不得出现「模块接口表」），TDD 走完 RED→GREEN→负向验证。

### 同轮第三调：设计文档内容判据

用户指出实战 spec（`book` 的复述闭环设计，690 行）**写得太细，增加人的阅读难度**——模型变强后很多内容不必写。逐节诊断：§6 契约与接口 215 行（占 31%，大半是 l4 要求的签名，已归计划层）· §4 架构 126 行 · §5 数据模型 110 行；约 **45% 是模型自己会做对的**。

| 留 | 删 |
|---|---|
| 决策、理由、边界、项目特定事实——掌握度公式、概念路径推导、幂等理由（具体到「掌握度从 0.5 再推到 0.75」）、复合主键与数组列而非关联表、`(UserId, RequestId)` 组合唯一约束、套餐 12-20 到期、实测字错率 | 模型查得到或会做对的——完整 HTTP 请求示例 20 行、MediaRecorder 细节（`start(1000)`、`isTypeSupported` 顺序、容器优先级）、format→MIME 映射表、字段类型选择、测试分层、§8.3 复述 `.claude/rules/frontend/design.md` 的视觉约束（**第二副本，违反硬约束 2**） |

**技能缺口：规则没约束「写多细」。** 契约四条本身都不细——冗余来自模型自己过度产出，技能拦不住。**处置**：①「文档化」段加**内容判据**——只写**模型猜不到、或猜错代价高**的东西；不写 API 用法与标准库细节、常规类型选择、MIME / 单位这类映射、测试分层、复述项目已有的规则文件（引用路径即可）。② **扩展自审 YAGNI 维**而非新增第 9 维（判据 1）：现只管「未被要求的功能、过度设计」，加上「写进文档的**模型自己会做对**的内容」。smoke 第 6 类加 1 条防回退断言，TDD 走完 RED→GREEN→负向验证。

**预期**：那份 spec 按新规则重写约 690 → 350–400 行（§6 压到 40–60、§7 到 15、§8 到 15、§10 到 5），决策与边界一节不缩水。**不动那份 book spec**——它是用户项目文档。

---

## 待办（已识别，未执行）

| 项 | 说明 |
|---|---|
| **附属文档中文化**（已作废） | 原计划按「附属 / 主文件」翻译。2026-09-28 语言分层政策**取代此判据**：语言改按「与官方 diff 大小」分层（CLAUDE.md 硬约束 1 + `tests/smoke.sh` 第 4 类断言），不再存在「待翻译的附属文档」。测试夹具保留英文由「建议」升为硬约束。**2026-09-28 前的 10 项待办已全部清算**（用户裁决 3 + 执行 7，见「历史轮次索引」末行与「已裁定等价」表） |
| **实测候选 1/2/3**（已结案 2026-12-10） | 用户直接裁决采纳改法，**未跑 A/B**——见「提示面审计裁决」。1% 阈值 → 触发条件式；「为每项建任务」→ 逐项核对、只为独立执行的工作建任务；危险信号 12→5 行（12 条语义零丢失）。bootstrap 74→64 行 |
| **实测候选 4：Spike 的 HARD-GATE** | `brainstorming/SKILL.md`。Spike 产出是答案、不写文档、定义就是「糙一点没关系」，却仍要先批准试探方案。外部鹈鹕案例正是这个场景。**仍待实测**——本轮审计未提出改法，不在 12-10 采纳范围内 |
| **实测候选 B1：末尾 fresh 子代理整体审查**（2026-12-10 第二批） | SDD / executing-plans 末尾派 fresh 子代理做整体审查 vs 主循环内自审。官方 v7.0.2 同设计且更重（每任务都审），Opus 5 迁移指南主张验证留主循环。**用户裁决：不测就不动**——核心机制，靠推理改它风险最大。比三项：结果质量 / 返工次数 / 用户投入精力 |
| **本地官方镜像版本不符**（2026-12-10 发现，**当日已解决**） | 旧镜像实为 v6.4.1，基线表无法本地复现。已从 GitHub 取 v7.0.2 tarball 替换（236 文件全数解出、指纹三重核对），全量基线与文件层计数对真实 v7.0.2 复测完毕——**12-07 的数字是准的**。`AGENTS.md` 重新隔离为 `*.upstream`；v7.0.2 官方已删 `CLAUDE.md`，无需再隔离 |
| **第三方插件缺陷：`claude-md-management`**（2026-12-10，不修） | `commands/revise-claude-md.md:20` 找 `.claude.local.md`，正确名是 `CLAUDE.local.md`。**不改本地缓存**——`claude plugin update` 会覆盖，改动无寿命；应由上游修，Lite 侧无动作 |

**实测方法（2026-12-08 采纳外部文章的做法）：** 暂时停用该机制，拿**熟悉的真实任务**跑 A/B，项目资料与完成要求照常给、测试与验收照常做，比三项——**结果质量 / 返工次数 / 用户自己投入的精力**。第三项是判据 6 新增后第一次要量的东西。关掉后一样好且更省心，就有了删的理由；某类任务确实更易遗漏，就把该步骤只用在那类任务上。**不用子代理模拟代替真实任务**（子代理场景不等于你的任务）。

---

## 下次同步流程

1. 取官方新版本（`git ls-remote --tags https://github.com/obra/superpowers.git` 先核实最新 tag，别对着过时快照同步），读 `RELEASE-NOTES.md` 中 v6.4.1 之后的新段
2. 逐条对照本台账：已在「已采纳 / 已拒绝 / 已同构」→ 跳过；新条目 → 列入「待裁决」
3. 对待裁决项按**判据**逐条裁决，把结论与原因追加到对应表格
4. 更新文首的「当前上游」与「上次同步」
5. 若官方改动触及 Lite 已改造的技能，需额外 diff 该技能的**正文**，不只看 release notes——13 个 SKILL.md 分两档（见下方基线表）：**7 个远 divergence**（翻译交织 / 重写，重译落位）+ **6 个对照层**（diff 0–22，英文逐字或小改，可直接套官方 patch）。对照层请**只做行级比对、勿整文件回滚**——它们各自带着 0–2 处有意保留的实质改造（见基线表 drift 清单）。**另查字节数**：任何 SKILL.md ≥20,000 bytes 会在 Claude Code 压缩后丢失尾部（官方 v7.0.1 实测有 SDD 因此丢了轮次上限）
6. **别漏元技能。** `writing-skills` 曾在 2026-09-23 同步中被漏掉——它是技能的文件来源技能（2026-09-24 已由用户删除，本条仅作历史记录，防的是「同类元层文件被漏」这个模式）
7. **README×2 的差异表与台账同属必改面。** 同步换了对照基线，README 的「与官方的差异」就必须对新版逐条重测——2026-12-10 实测该表 12 行里 7 行化石 + 2 行说反，全因基线停在 fork 点。**「已独立同构」节新增一项，README 的差异表就要少一行**，两处必须同时动。写差异时主语和版本都不能省（见方法学第 7 条）

---

## 文件层总览（2026-12-10 对真实 v7.0.2 复核，计数与 12-07 一致）

skills/：官方 80 文件 → Lite 25（**删 57 / 共有 23 / 新增 2**）；另有顶层新增 5 文件、hooks 三件与 v7.0.2 字节级一致。

| 类 | 数 | 明细 |
|---|---:|---|
| 删除 | 57 | diagnosing-superpowers 整技能 20 · writing-skills 整技能 10 · SDD 13（脚本 4 + 任务级模板 2 + `references/` 7）· brainstorming 7（视觉伴侣 6 + `builder-check-prompt.md` 1）· 平台映射 5（antigravity/claude-code/hermes/muse/pi）· EP 脚本 2（task-start/task-done）——裁决见「已拒绝」 |
| 新增（skills） | 2 | `diagram-driven-design.md` · `spec-reviewer-prompt.md`（曾有的 `copilot-tools.md` 是 Lite 独有、非官方文件，2026-09-28 已删并内联） |
| 新增（顶层） | 5 | `UPSTREAM.md` · `README.en.md` · `NOTICE.md` · `.claude-plugin/` 两件（plugin.json + marketplace.json） |
| 修改 | 18 | 全部为 SKILL.md / 模板文件，diff 明细见下方「技能贴近度基线」 |
| 逐字相同 | 5 | finishing SKILL.md + systematic-debugging 附属 4（`condition-based-waiting.md` / `-example.ts` / `defense-in-depth.md` / `root-cause-tracing.md`） |
| hooks | 3 | `hooks.json` / `run-hook.cmd` / `session-start` 与官方 v7.0.2 **字节级一致**（2026-12-07 换新版，含安全修复），注入器读 Lite 中文 bootstrap |
| 官方顶层不接管 | — | tests/（Lite 只取 systematic-debugging 压力场景 5 件）· scripts/ · AGENTS.md · package.json · index.js · gemini-extension.json · assets/ · docs/ · CODE_OF_CONDUCT.md · RELEASE-NOTES.md（以官方 git tag 对照即可） |

**两处「删除」其实是同构而非拒绝：** 压力测试场景 5 件官方 v7.0.2 也移到了 `tests/systematic-debugging/pressure-scenarios/`（Lite 同路径）；`plan-document-reviewer-prompt.md` 与 `spec-document-reviewer-prompt.md` 官方也已删——两侧同向，不计入分歧。

顶层另有一处**重写**而非新增：`README.md`（中文重写 + Mermaid 工作流图）；`LICENSE` 与官方逐字相同（2026-12-10 复核 diff=0）。`CLAUDE.md` 是 **Lite 独有**——官方 v7.0.2 已删除该文件（12-07 裁决「拒绝删 CLAUDE.md」），不存在「重写官方贡献者指南」一说。

---

## 技能贴近度基线（2026-12-10 对真实 v7.0.2 全量复测；下次同步后更新）

归一化行尾后 diff（官方 **v7.0.2** → Lite），变更行计数 `diff | grep -c '^[<>]'`。**基准已核实**：2026-12-10 从 GitHub 取 v7.0.2 tarball 替换本地镜像（旧镜像停在 v6.4.1，见「提示面审计裁决」），指纹三重核对——`plugin.json` = 7.0.2 / RELEASE-NOTES 首条 v7.0.2（2026-11-03）/ 236 文件全数解出。**12-07 那轮的数字是准的**，当时只是本地镜像未更新导致无法复现。**语言列**（CLAUDE.md 硬约束 1）：英=对照层，同步可直接套 / 小改；中=改造层，重译落位：

| 技能 | diff 行 | 分级 | 形态 | 语言 | 预计动作 |
|---|---:|---|---|---|---|
| finishing-a-development-branch | 0 | 逐字相同 | 官方原文 | 英 | 直接套 |
| dispatching-parallel-agents | 9 | 贴近 | 英文 + 验证内嵌结构 | 英 | 小改 |
| systematic-debugging | 9 | 贴近 | 英文 + 2 处新增 + 删无出处断言 | 英 | 小改 |
| using-git-worktrees | 15 | 贴近 | 英文 + house form 表 | 英 | 小改 |
| verification-before-completion | 21 | 贴近 | 英文 + 铁律句 + When To Apply 瘦身 | 英 | 小改 |
| receiving-code-review | 22 | 贴近 | 英文 + 2 处正向配方 | 英 | 小改 |
| using-superpowers | 85 | 远 | 翻译交织 | 中 | 重译落位 |
| requesting-code-review | 136 | 远 | 翻译交织 | 中 | 重译落位 |
| writing-plans | 302 | 远 | 翻译交织 | 中 | 重译落位 |
| test-driven-development | 340 | 远 | 翻译交织 | 中 | 重译落位 |
| executing-plans | 441 | 远 | 全文重写 | 中 | 设计级移植 |
| brainstorming | 452 | 远 | 翻译交织 | 中 | 重译落位 |
| subagent-driven-development | 465 | 远 | 设计级重写 | 中 | 设计级移植 |

**字节数红线（官方 v7.0.1 新增约束）：** Claude Code 压缩后重附技能时截断在 20,000 字符，超出部分整会话丢失。2026-12-10 第二批改动后实测 Lite 全库最大 SDD 14,953 / writing-plans 14,354 / brainstorming 14,352 bytes，**全部低于红线**——这是拒绝官方「拆 references/」方案的依据。

**2026-09-28 语言分层裁决（收回当日上午的「全文中文化」决策）：** 测试夹具与 diff≤60 的对照层一律英文——保住「直接套 / 小改」的同步能力；diff≥84 的改造层用简体中文——对照性本就靠人读两份文档，翻译不额外损失。清单与检测是 `tests/smoke.sh` 第 4 类断言（权威源）。5 文件（verification / systematic / dispatching / receiving / worktrees）回退英文，「贴近」档从 0 恢复到 5 个；回退时以英文形态保留了两处 Match the Form 实质改造（receiving 的正向配方、worktrees 的 house form 表），未走 `git checkout` 整文件回滚。

**2026-09-30 追加（finishing 归入对照层）：** finishing-a-development-branch 整文件复用官方原文，diff 205→0，归入对照层（「贴近」档 5→6）；已并入 `tests/smoke.sh` 第 4 类英文清单。核销依据：官方正文 L106 `clean up the worktree (Step 6), then delete the branch` 与 L163 `worktree removal must run from outside the worktree` 已覆盖 Lite 原两条独有合理化条目（「先删分支再清 worktree」/「就在 worktree 里移除它」）；且官方多一条 Lite 完全缺失的基线防护（`The base branch is obviously main` → `Confirm the fork point or ask`，Lite 原 Step 3 仅有 `git merge-base` 命令）。

**意外收获：** worktrees 的 house form 转表**与官方 v6.4.1 的演进方向一致**（官方尾部已是 `Common Rationalizations` 表），故转表后 diff 反从 54 降到 15——上一轮的实质改造实际是补齐了官方形态。

**对照层 drift 处置记录（2026-09-28 跟进 7 处官方更新；剩余差异全为 Lite 有意保留）：**

| 类 | 位置 | 处置 |
|---|---|---|
| **已跟官方** | dispatching L68/L73/L76 | 措辞对齐（`subagent dispatches` + 破折号）；代码块补 `# All three run concurrently.`（同步时丢失）；去加粗 |
| **已跟官方** | systematic L191/L241 | 去加粗；`Ultrathink` → `Ultra-think` |
| **已跟官方** | receiving L30/L127 | `CLAUDE.md violation` → `instruction-file violation`（官方通用化，脱离 Claude Code 专名）；Circle K 电影梗 → 官方正向指导语 |
| **有意保留** | verification L10 · systematic L10/L286 | Lite 新增铁律句 2 处 + `Related skills` 交叉引用 |
| **有意保留** | dispatching L86/L162 | `Spot check` 内嵌于 `### 4. Review and Integrate`（4 步等价且多 `Integrate all changes`），优于官方文末独立 `## Verification` 节 |
| **有意保留** | receiving `Response Wording` | Lite 正向配方 vs 官方 `Forbidden Responses` 禁止式——Match the Form 改造 |
| **有意保留** | worktrees L93 / house form | Lite 精简 1 行 `# Determine path...` 注释；house form 表 Lite 7 行 vs 官方 5 行（多「基线测试」「依赖 setup」） |

跟进的定性依据：首提交 `fe98b18` 与官方 v6.4.1 逐行比对 + `git log -S` 词频（`Ultra-think` / `instruction-file` 在 Lite 历史 0 命中 = 官方新措辞，从未跟过）。**下次同步时对照层请只做行级比对**——剩余差异都是有理由的设计选择，勿当 drift 清掉。

辅助文件（2026-12-10 对真实 v7.0.2 复核）：`code-reviewer.md` diff=285 / `implementer-prompt.md` diff=315 为重写级；`writing-good-tests.md` diff=230（Lite 重写 66 行 vs 官方 198 行）；systematic-debugging 的 **4 个**附属文件 diff=0（`condition-based-waiting.md` / `-example.ts` / `defense-in-depth.md` / `root-cause-tracing.md`，英文，随对照层），`find-polluter.sh` 仅注释折行差异（diff=5）、代码同官方修好版；Lite 独有 2 文件（`diagram-driven-design.md` / `spec-reviewer-prompt.md`）零冲突（`copilot-tools.md` 已于 2026-09-28 删除并内联，`plan-document-reviewer-prompt.md` 已于 2026-12-07 删除）；测试夹具 `test-*.md` 一律英文。

---

## 历史轮次索引

四轮对比-修复与发版的完整过程记录（发现清单、修复明细、方法学原始数据、逐条 77 条对账表）在 **git 历史**中——重构前版本即本文档的父提交；各轮原始报告在 `.superpowers/compare/`（gitignored）。

| 轮次 | 日期 | 核心产出 | commit |
|---|---|---|---|
| 初次同步 + 二次复核 | 2026-09-23 | v5.1.0 → v6.4.1 全量裁决；26 项采纳落地 | a30c0c0 前后 |
| 技能层对比（v1） | 2026-09-24 | 90+ 发现；修复 21 项（P0×1/P1×9/P2×10）；视觉伴侣删除 | 8ed4055 前后 |
| v2 | 2026-09-24 | 对修复后 Lite 重跑；12 项修复；3 处子报告断言更正 | 5b49695 前后 |
| v3 | 2026-09-24 | 四维动态工作流（9 子代理）；33+6 发现；修复 20 项 | 011b590 前后 |
| v4 + 正向映射 | 2026-09-24 | 官方无增量（四路核实）；10 项修复；77 条完备性证明 | 2a7e5a1（l1） |
| l2 发版 | 2026-09-24 | 插件市场结构（plugin.json / marketplace.json / hooks） | 2106fce |
| 文档瘦身四连 | 2026-09-24~28 | CLAUDE.md 190→28 行；README 463/470→225/229；SDD 498→143 行（方法论重构）；UPSTREAM 553→230 行（台账整合）+ 文件层查漏补缺 | c7981a2 / 7c12907 / d49f380 / f92eadd |
| 待办清算轮 | 2026-09-28 | 10 项待办全清（裁决 3 + 执行 7）：6 文件中文化（5 SKILL.md + finishing）、house form 转表（finishing/worktrees，17+27 条规则零丢失）、全库措辞审查、报告顾虑标签 `[bug]/[观察]/[下一步]`、自审命名统一（文档自审/任务自审）、平台映射同步（codex/gemini 按 v6.4.1 重译）、`tests/smoke.sh`、copilot-tools 内联删除 | b8c2035 / fa82935 |
| 语言分层轮 | 2026-09-28 | 收回「全文中文化」决策：测试夹具 + 对照层（diff≤60）一律英文、改造层（diff≥84）中文。5 文件回退英文（保留 2 处 Match the Form 实质改造），「贴近」档 0→5；`tests/smoke.sh` 增第 4 类语言断言（先 RED 后 GREEN）；基线表三次刷新并补 drift 清单 | 6b1f904（l3） |
| 审查收敛与瘦身轮 | 2026-09-30 | 斩断审查-修复死循环：完整审查只跑一轮 → ONE fix → **逐条核对**（已修/判不成立/延后），核对表输出形状封死「再报新问题」入口，仅本次修复引入的可指认缺陷开第二轮（上限 2）；**结论冲突上呈用户，不自动改反**。spec 两场审计合并为一次（删孤儿模板）；计划审查改派子代理（`plan-document-reviewer-prompt.md`）。三技能瘦身：brainstorming 271→157、writing-plans 297→238、SDD 143→146（含新增收敛条款） | 8abc117 / fd19773 |
| finishing 对照层归并 | 2026-09-30 | finishing-a-development-branch **整文件复用官方原文**（diff 205→0），对照层 5→6 个；`tests/smoke.sh` 第 4 类英文清单纳入 finishing；台账基线表四次刷新 + 文件层计数校正（「修改 21」实为 20，「逐字相同」9→10） | 9394d60（**当日做完未提交，2026-12-07 随第一批入库**） |
| 同名并存根治 | 2026-12-07 | 官方 superpowers 10-22 被装回（v7.0.0）与 Lite 并存。查明 `uninstall` 会删掉 `enabledPlugins` 条目而非留 `false`；根治顺序 disable → uninstall → 显式写 `false` 墓碑，Lite 显式设 `true` | 0f00f48 |
| v6.4.1 → v7.0.2 同步 | 2026-12-07 | 跨 4 个上游版本。**第一批**：hooks 三件换官方（安全洞 + Windows 兼容 + 失败可见）、awk→cut、secret 示例、压力场景移出 skills/ + smoke 第 5 类断言。**第二批**：计划审查撤回到作者自审（推翻 09-30 裁决）+ 删模板、builder 视角纳入自审第 8 维、步骤判据「恰好一个合理实现」、Proportion 自审、问问题纪律、`.gitignore` 只在不存在时创建。**拒绝**：SDD 拆 references/（瘦身已达标 <20k）、每任务五轮 loop、删 CLAUDE.md（Lite 无 AGENTS.md）。基线表与文件层对 v7.0.2 全量重测 | 9394d60 / 3b07ed8 / f06fef5 |
| 判据 6 与第一轮减法 | 2026-12-08 | 判据加第 6 条**「减少人确认」**（末位：兜底决胜 + 强制度量；高质量在它之前，防「为省确认漏澄清」）。**章节批准合并为一次呈现**（Architectural 确认 8–10 → 4 次（实测））；删 writing-plans 重复宣告（对照层三处保留——20 token 属噪音级，不值得让 finishing 丢掉 diff=0）。「8 条纯推理机制补实测」**重开**（4 个反例已出现），4 条候选入待办并附 A/B 方法（结果 / 返工 / 用户精力三项） | fe873e2 / 3c9d3fb |
| 提示面审计轮 | 2026-12-10 | `/doctor prompt-audit`（目标 Opus 5）21 项发现全采纳。**修活缺陷**：审查门控顺序矛盾——模板 ✅ 分支与 requesting-code-review 停在旧顺序门控，spec-review 报 ❌ 时 code-review 整轮被跳过；README×2 Mermaid 同错。worktree 目录优先级同文件相反。SDD description 与行为不符。bootstrap 三处减法（74→64 行）；对照层三处瘦身（英文保留，diff 21/22/9）；全局配置 7 处（含三处与本项目技能直接矛盾）；镜像指令文件重命名止泄漏。smoke 增第 6 类跨文件控制流断言（含负向验证）。**镜像更新 v6.4.1 → 真实 v7.0.2**（用户指示），全量基线 + 文件层 + hooks 字节级复测：12-07 数字准确，另修正台账两处错数（systematic 附属 9→4、CLAUDE.md「重写官方」→ Lite 独有） | a53f6b9（l3） |
| Agent 避坑第二批 | 2026-12-10 | 外部「Agent 九大坑」文章启发，三方对照（Lite 现状 / 官方 v7.0.2 / Lite 首提交）得 6 项候选，执行 5 项：**B2** 并行硬顶 20；**B3** 控制器禁令与核对阶段矛盾（记 `FIX_BASE`、scoped diff 为唯一例外）；**B4** 分层伪代码 → 两条建边规则 + 不变量（净减 7 行）；**B5** 补「上下文经济」理由；**B6** 分类不再强制加载 brainstorming（连带改 description + README×2）。**B1 末尾 fresh 子代理审查不动**——官方同设计且更重，待 A/B。顺手修 README×2 化石数字「≤15 行」（实测 21/22）。方法学加第 6 条（改路由必须同改 description + 追首提交定责）。smoke 绿、13 技能 diff 与字节数全量复测 | a53f6b9（l3，与上一行同一 commit——两批改动在 README / bootstrap / smoke 中交织，无法按文件分离） |
| README 重写与基线校正 | 2026-12-10 | 用户指出 README 与现状脱节。实测 12 行差异表 **7 行化石 + 2 行说反 + 1 条命令错**（`@obra` 市场不存在）。双语 README 重写：定位改为「判据驱动的取舍 + 真差异 + 诚实披露官方已同向 5 项」，首次写入判据 6 条排序与「减少人确认」，新增「减法与机械守护」节，Mermaid 补 Spike 门控，修覆盖式安装市场名。**方案外同根修复** `writing-plans` 三处「每任务审查门」（SDD 无此机制）→「上下文隔离」+ smoke 断言。自纠一处主客体颠倒（server 无鉴权说的是 Lite 旧版非官方现版）。方法学加第 7 条 | 8f023b0（l4） |
| README 漏斗重排 | 2026-12-10 | 用户指出目标读者错位（写给维护者非安装者）。按安装者决策顺序重排双语 README：首屏价值主张 → 30 秒装（命令 57→22 行）→ 你会得到什么（三段式落到「对你意味着什么」）→ 怎么工作 → 对比 → **适合谁与不适合谁**（新增 4 条劝退项）→ 深度信息 4 个折叠（判据 / smoke / 已同向 / 覆盖式，内容不删只降级）。**自纠第二处主客体颠倒**：8–10 次确认是 Lite 旧版数字，官方 `brainstorming:75-76` 也是一次批准 → 该卖点撤掉，4 次标注为 Lite 前后对比。方法学加第 8 条（README 读者是安装者）+ 第 7 条升级（台账数字有两种主语，引用必回镜像取证）。9 个内链锚点机械核对全可解析 | db990cb |
| README 走查重排 | 2026-12-10 | 用户要求自审。以「第一次打开的陌生人」视角查出排版 8 处 + 话术 12 处，**最根本是全文无一个具体例子**。处置：首屏 badge 3→2、导航 7→4、价值主张改从读者处境切入；卸载与安装合并为一块；**新增「一次真实的走查」替代抽象三条卖点**（具体场景 + 对话流 + 岔路）；差异表 9→7 行（完整版入折叠）；删与文字重复的第二张 Mermaid；「官方已同向」挪到折叠末项；卖点节零术语；删自夸措辞；引号统一。266→249 行，8 个内链锚点全解析，details 4/4 配对，smoke 绿 | 0be43de |
| 三层文档结构 | 2026-12-10 | 实战检验（book 项目自发形成三层）暴露 Lite 只有半条规则。裁决：**结构由用户定、AI 只推荐**（两层/三层选项）；蓝图只定产品战略（不写接口/数据模型/契约/Mermaid）；**设计层契约四条、目录结构第一**（目录级 vs 计划层文件级）；设计文档去模块签名与共享类型字段级定义 → 计划层 Layer 0 契约任务（护栏未撤，只换层）；三层都不出现具体代码；跨子项目接口归先做者；边界声明 + 扩围标注强制；蓝图自审 4 维；路径 `-blueprint.md`。**连带面**：`diagram-driven-design.md` 三处 + 自审「实现者视角」维（原判据会逼作者把签名写回设计文档）。smoke 第 6 类加 4 条断言，TDD 走完 RED→GREEN→负向验证。**字节数警报**：brainstorming 14,352 → 17,381，距 20,000 红线余 13% | 3a77963 |
| brainstorming 瘦身 | 2026-12-10 | 用户指出「很多模型知道的事情，就不必说明以及重复」。逐段审出**重复 9 组**（先分类 4 处、先呈现停下等批准 5 处、探索上下文 4 处、签名归计划层 3 处…）+ **模型本来就知道的 14 处**，含两处审计类型（「200-300 字」= 过度规定 Group 1c、固定门控话术 = 输出编排 Group 1f）与一处硬约束违反（「为什么自己跑就够」整段裁决理由该在台账）。17,381 → **13,101 bytes**（−25%），195 → 168 行，比加蓝图层之前还小。保留：HARD-GATE / 三条路径表 / 蓝图 / 契约四条 / **自审 8 维**（判据不是描述，上一轮刚发现它会逼作者违反新规则）/ Red Flags 配对表 / 两条硬规则 / 边界声明与扩围标注 | 6bc38ce |
| 设计文档内容判据 | 2026-12-10 | 用户指出实战 spec（690 行）写得太细、增加阅读难度。逐节诊断约 **45% 是模型自己会做对的**（§6 契约 215 行占 31%、完整 HTTP 请求示例 20 行、MediaRecorder 细节、format→MIME 映射、测试分层、复述项目规则文件）。**技能缺口：规则没约束写多细**——冗余来自模型自己过度产出。处置：「文档化」段加内容判据（只写**模型猜不到或猜错代价高**的）；扩展自审 YAGNI 维而非新增第 9 维（判据 1）。smoke 加 1 条防回退断言，TDD 走完。预期那份 spec 重写 690 → 350–400 行 | 07f72c3 |
| v7.0.2-l5 发版 | 2026-12-10 | 累积四轮技能改动一次发版：**三层文档结构**（蓝图层由用户定、AI 只推荐 / 设计层契约四条、目录结构第一 / 模块签名与共享类型字段级归计划层 Layer 0 / classDiagram 归计划层带完整签名、删模块接口表、跨端契约表保留 / 跨子项目接口归先做者 / 边界声明 + 扩围标注强制 / 蓝图自审 4 维）· **brainstorming 瘦身** 17,381 → 13,487 bytes · **设计文档内容判据**（只写模型猜不到或猜错代价高的）。smoke 第 6 类本轮累计加 7 条断言（蓝图 4 + classDiagram 2 + 内容判据 1），第 7 类守住版本号七处 | c6801b0（l5） |
