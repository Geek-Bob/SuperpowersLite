# 上游跟踪台账

**Fork 点：** superpowers **v5.1.0**（2026-04-30）
**当前上游：** superpowers **v7.0.2**（2026-11-03；2026-12-07 `git ls-remote --tags` 核实为最新）
**Lite 版本：** `7.0.2-l7`（l1=同步四个上游版本 + hooks 安全修复；l2=判据加「减少人确认」+ 确认轮次减半；l3=提示面审计 + Agent 避坑五项；l4=README 重写与对照基线校正；l5=三层文档结构 + 设计层契约边界 + 内容判据；l6=计划层契约化 + 全量审查 + 断链与污染清理 + 台账瘦身；l7=设计文档骨架 + 技能瘦身 + 16 KB 红线）
**上次同步：** 2026-12-07（v6.4.1 → v7.0.2，跨 v6.4.2 / v7.0.0 / v7.0.1 / v7.0.2）

上游每个版本的变更都记在官方 `RELEASE-NOTES.md`。**同步时先读它**，不必重跑全量 diff。

Lite 的立场：**跟着官方走，只做优化与简化**。每项上游变更都要裁决（采纳/拒绝/已同构），并记下原因——原因比结论重要，否则下次同步会重复争论同一个问题。

**本文件只记裁决与原因。** 逐条问题清单、字节数流水、断言清单等过程细节在 git 历史里；技能文件与 `tests/smoke.sh` 是规则的权威源，本文件不复述。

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
| **writing-skills：`Match the Form to the Failure`** | 6.0.0 | （该技能已删除） | 对输出形状问题禁止式实测比无指导还差——结论已用于 SDD 重写 |
| **修 `@file` force-load 引用（3 处）** | 6.0.0 | TDD / writing-skills | `@file` 语法立即 force-load，烧 200k+ 上下文——直接命中判据 2 |
| **brainstorming 意图回述**（发现意图→回述供纠正→带进设计） | 6.4.1 | `brainstorming/SKILL.md` | 官方头号新增，漏检设计方向的源头；请求已含目的时直接回述，不加流程长度 |
| **code-reviewer `Declined to judge` 清单 + 合理用户期望判据** | 6.4.1 | `requesting-code-review/code-reviewer.md` | spec 沉默 ≠ 许可；搁置判定逐条上呈，不被静默丢弃 |
| **文档审查自审化** | 6.0.0–6.4.1 | brainstorming / writing-plans | 官方 `Self-Review` 明写 "not a subagent dispatch"。官方自审 4 项含 `placeholder scan` 与 `scope check`，Lite 已补（v1）。设计侧试过派发、同日撤回（见「实现者视角」行）；两侧都是作者自审 |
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
| **任务合格判据：恰好一个合理实现** | 6.4.2 | writing-plans | 「无歧义，不是完备」比时间估算更本质。**2026-12-11 改了适用对象**：原判据按步骤三分（测试步 / 代码步 / 验证步），步骤字段已删——Produces 给签名+文件、验收标准给交付物状态（含 spec 值）、跨任务引用走 Consumes |
| **篇幅比例自审（Proportion）** | 6.4.2 | writing-plans | 计划几倍长于 spec 就是代码转录——直接钉住 Lite「计划是契约不是代码副本」的核心 |
| **问问题纪律** | 7.0.2 | brainstorming | 只在答案会改变构建内容、且现有材料没回答时才问；没说 why 先问 why；有可命名的选择给选项+推荐；不问流程问题。官方实测 filler questions 41→23 |
| **`.superpowers/sdd/.gitignore` 只在不存在时创建** | 7.0.0 | SDD | 每次覆盖会毁掉仓库自己提交的版本（例如要跟踪某些产出） |
| **实现者视角（builder check）** | 7.0.0 | brainstorming | 官方派 fresh 子代理拿 builder 视角。Lite 用「换身份重读」覆盖（2026-09-30 裁决「要视角不要派发」）。**2026-12-17 试过全量采纳，同日撤回**：那次外部通读确实抓到语义错误（幂等只挡已写库那次，失败重试仍计费），但起作用的是**固定输出形状**（三类发现、每条带 `file:line`、没有就写「无」），不是 fresh context；且每次派发约 8–10k token，契约化后规则量已从 6 条板式降到 3 条契约。现在形状留在自审里，不派发——**下次别再试派发** |
| **计划审查改回作者自审** | 6.4.2 | writing-plans | 官方明写 "not a subagent dispatch" + "fix and move on" 并删了模板。**推翻 Lite 2026-09-30 的「计划侧派子代理」裁决**；DAG 机械约束（依赖环 / 文件冲突 / Task 引用）改为自审里的机械核对步骤——机械可验的不该花一次派发 |
| **设计一次呈现，不逐章节批准** | 7.0.2 | brainstorming | 原「每个章节获得用户批准」把一次呈现拆成 N 轮往返（Architectural 全程要用户回 8–10 次）。改为一次呈现整份设计、用户指出要改的章节 → **全程 3–4 次**。官方 v7.0.2 同向。**代价已知**：失去逐章节早期纠偏，赌「整份一次看完」成本更低；真实任务返工变多则退回 |
| **finishing 整体复用官方原文**（含平台中立 PR 创建 + 基线分支防护） | 6.4.1 | `finishing-a-development-branch/SKILL.md` | diff 205→0 归入对照层，消灭维护面（判据 4）；官方正文已覆盖 Lite 两条独有合理化条目，且多一条 Lite 缺失的基线防护。**代价：** 放弃该文件中文化、吊销「硬编码 `gh`」裁定——核销明细见基线表末段 |

### 已拒绝

| 上游项 | 引入版本 | 拒绝原因 | 错判代价 |
|---|:--:|---|---|
| **ledger / `progress.md`** | 6.0.0 | 计划文件 checkbox 已是唯一持久化真相源；再造一份只会制造第二个会不同步的真相源 | 上下文压缩后需从 `git log` 恢复，多花几轮 |
| **SDD/EP 执行脚本**（`task-brief` / `review-package` / `sdd-workspace` / `task-start` / `task-done`） | 6.0.0–6.2.0 | 用 offset/limit 行号指针 + 子代理自跑 git diff 以更低成本达成同样目的；脚本还引入自身缺陷（参数解析、CRLF、执行位丢失）。**保证已用规则逐项承接**：围栏检查、range 守卫、`git clean` 警告、TDD 证据 | 派发 prompt 略长；无功能损失 |
| **任务级独立审查**（每任务一个 reviewer；连带删除 `task-reviewer-prompt.md` / `re-review-prompt.md` 两模板） | 6.0.0 | 末尾整体审查门控已覆盖。**复核更正原范畴错误：**官方 Native 能省每任务审查，是因为同时付了三样补偿物（brief 作 spec、ledger 作记忆、TDD 作每任务门控），Lite 三样都不成立 | 任务级问题暴露更晚，修复成本略高 |
| **两审查员→一**（v6.0.0） | 6.0.0 | Lite 是整体审查门控（spec 必跑 + code 按交付物），不是每任务双审——机制不同构，无从承接 | 无 |
| **`diagnosing-superpowers`**（20 文件 857 行） | — | 会话事后诊断，与轻量目标无关 | 无 |
| **writing-skills 整技能**（7 文件） | — | **用户决定删除**（2026-09-24）。方法论精华（`Match the Form to the Failure` 等）已用于 SDD 重写 | 失去元技能入口 |
| **官方 `Real Example from Session` 26 行英文案例** | — | 官方 6.4.1 仍保留 → 删除会是 Lite 单方面偏离 | 无 |
| **平台映射 `claude-code-tools.md`** | — | 内容 100% 是被 Lite 拒绝的 one-layer-down | 无 |
| **视觉伴侣 server + `visual-companion.md`** | — | 官方 6.0.0 加 per-session key，Lite 版无鉴权（同网可读整个 brainstorm 或注入事件）→ 整体删除，消除无鉴权洞；连带使「零脚本」宣称成立 | 失去可视化界面；可接受 |
| **#2320 控制器降档嵌套** | 6.4.1 | Lite 极简路线：主会话即控制器，嵌套降档徒增复杂度；要省成本直接换更便宜的会话模型 | 深度成本敏感场景少一档省法；可接受 |
| **#2089 审查员重读不可读证据** | 6.3.0 | 部分承接：「无法从 diff 判定」+ 按需读代码已覆盖主语义；重读 vs 重跑的显式区分不引入（零脚本路线） | 极端场景审查员多跑一次套件；可接受 |
| **Kimi/Pi/Antigravity/Devin/Hermes/Grok/OpenCode/Muse/Qwen 平台** | 6.0.0–6.4.1 | Lite 只支持 Codex/Copilot/Gemini 三平台 | 少数平台用户不可用 |
| **`spec-document-reviewer-prompt.md`**（设计文档审查员模板） | — | **用户裁决删除**（2026-09-30）。该模板在 `skills/` 内本就零引用（官方与 Lite 两边都是孤儿）。设计文档审计是作者自审 + 固定输出形状，不派发 | 无 |
| **pre-flight 预检** | 6.0.0 | 上移至 writing-plans DAG——依赖在分层时已解析 | 无 |
| **SDD 拆 7 个 `references/`**（抗压缩） | 7.0.1 | 官方为防 Claude Code 压缩后重附技能截断在 20,000 字符而拆。**Lite 瘦身已达标**：2026-12-17 实测最大 SDD 14,764 / writing-plans 12,846 / brainstorming 11,144 bytes，全 <16 KB 红线，且少 7 个维护面 | 无 |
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
| **计划记录决策而非代码转录** | 官方 v6.4.2 的核心改动 = Lite 的核心差异。官方实测计划耗时降至 1/4、token 降至 1/3、9/9 通过缺陷探针；**Lite 更严**——官方步骤仍允许签名 + 算法 body，Lite 任务不写步骤（签名在 Produces、验收标准写交付物状态） |
| **审计一轮、修完继续** | 官方 v6.4.2 writing-plans「fix them inline. No need to re-review」+ v7.0.0 builder check「That's the only round of questions」= Lite 2026-09-30 的收敛哲学 |
| **未闭合代码围栏防护** | 官方 v7.0.2 修 task-brief 把 177 行任务读成 1,159 行；Lite 零脚本，用规则覆盖（「计划含代码围栏时先确认命中行不在围栏内」） |
| **技能抗压缩** | 官方 v7.0.1 拆 references/ + 加 20,000 bytes 测试；Lite 用瘦身达标（2026-12-17 全库最大 SDD 14,764 bytes，红线 16 KB），两条路同一目标 |

## 同步方法（历轮沉淀）

1. **跨文件矛盾机械可验，别留给审查** —— 同一件事在两处给规则时，两处从不同时被读，人读发现不了（2026-12-10 的审查门控缺陷：模板 ✅ 分支停在 06-20、正文已到 09-30，spec-review 报 ❌ 时 code-review 整轮被跳过）。把 forbidden 旧串写进 `tests/smoke.sh` 第 6 类，并**负向验证断言真能捞到旧串**——不会失败的断言等于没有断言。官方措辞回灌时 smoke 会拦住。
2. **判断机制是官方带来的还是 Lite 自己加码的，追首提交定责** —— `git log` 追首提交 `fe98b18` 比读现状可靠：2026-12-10 两项结论都与直觉相反（B6「分类必须加载 brainstorming」是 Lite 自己扩大的，B1「末尾 fresh 子代理审查」官方比 Lite 更重）。
3. **对照类文档的基线随同步走，且写明主客体与时点** —— 2026-12-10 实测 README 差异表 12 行里 7 行化石 + 2 行说反，根因是对照面停在 fork 点而仓库已同步到 v7.0.2。**每次跨版本同步后，README 的差异表与本台账同属必改面**。台账里的数字有两种主语——Lite 前后对比、Lite vs 官方——引用时必须回镜像取证，写「谁在哪个版本是什么样」时主语和版本都不能省。

---

## 待办（对官方机制的待定实测）

| 项 | 说明 |
|---|---|
| **Spike 的 HARD-GATE** | `brainstorming/SKILL.md`。Spike 产出是答案、不写文档、定义就是「糙一点没关系」，却仍要先批准试探方案。**仍待实测** |
| **末尾 fresh 子代理整体审查** | SDD / executing-plans 末尾派 fresh 子代理做整体审查 vs 主循环内自审。官方 v7.0.2 同设计且更重。**用户裁决：不测就不动**——核心机制，靠推理改它风险最大 |

**实测方法：** 暂时停用该机制，拿**熟悉的真实任务**跑 A/B，项目资料与完成要求照常给、测试与验收照常做，比三项——**结果质量 / 返工次数 / 用户自己投入的精力**。关掉后一样好且更省心，就有了删的理由。**不用子代理模拟代替真实任务**。

---

## 下次同步流程

1. 取官方新版本（`git ls-remote --tags https://github.com/obra/superpowers.git` 先核实最新 tag，别对着过时快照同步），读 `RELEASE-NOTES.md` 中 v6.4.1 之后的新段
2. 逐条对照本台账：已在「已采纳 / 已拒绝 / 已同构」→ 跳过；新条目 → 列入「待裁决」
3. 对待裁决项按**判据**逐条裁决，把结论与原因追加到对应表格
4. 更新文首的「当前上游」与「上次同步」
5. 若官方改动触及 Lite 已改造的技能，需额外 diff 该技能的**正文**，不只看 release notes——13 个 SKILL.md 分两档（见下方基线表）：**7 个远 divergence**（翻译交织 / 重写，重译落位）+ **6 个对照层**（diff 0–22，英文逐字或小改，可直接套官方 patch）。对照层请**只做行级比对、勿整文件回滚**——它们各自带着 0–2 处有意保留的实质改造（见基线表 drift 清单）。**另查字节数**：任何 SKILL.md ≥16 KB 即由 smoke 报错（Lite 红线；平台截断在 20,000，官方 v7.0.1 实测有 SDD 因此丢了轮次上限）
6. **别漏元技能。** `writing-skills` 曾在 2026-09-23 同步中被漏掉——它是技能的文件来源技能（2026-09-24 已由用户删除，本条仅作历史记录，防的是「同类元层文件被漏」这个模式）
7. **README×2 的差异表与台账同属必改面。** 同步换了对照基线，README 的「与官方的差异」就必须对新版逐条重测——2026-12-10 实测该表 12 行里 7 行化石 + 2 行说反，全因基线停在 fork 点。**「已独立同构」节新增一项，README 的差异表就要少一行**，两处必须同时动。写差异时主语和版本都不能省（见「同步方法」第 3 条）
8. **同步后跑 `bash tests/smoke.sh`。** 2026-12-11 起第 6 类已扩到跨文件矛盾 · 逐级职责 · 污染三类（35 条断言），官方措辞回灌时会被拦住

---

## 基线

### 文件层总览（2026-12-10 对真实 v7.0.2 复核，计数与 12-07 一致）

skills/：官方 80 文件 → Lite 25（**删 57 / 共有 23 / 新增 2**）；另有顶层新增 5 文件、hooks 三件与 v7.0.2 字节级一致。

| 类 | 数 | 明细 |
|---|---:|---|
| 删除 | 57 | diagnosing-superpowers 整技能 20 · writing-skills 整技能 10 · SDD 13（脚本 4 + 任务级模板 2 + `references/` 7）· brainstorming 7（视觉伴侣 6 + `builder-check-prompt.md` 1）· 平台映射 5（antigravity/claude-code/hermes/muse/pi）· EP 脚本 2（task-start/task-done）——裁决见「已拒绝」 |
| 新增（skills） | 2 | `diagram-driven-design.md` · `spec-reviewer-prompt.md`（`copilot-tools.md` 是 Lite 独有、非官方文件，2026-09-28 已删并内联） |
| 新增（顶层） | 5 | `UPSTREAM.md` · `README.en.md` · `NOTICE.md` · `.claude-plugin/` 两件（plugin.json + marketplace.json） |
| 修改 | 18 | 全部为 SKILL.md / 模板文件，diff 明细见下方「技能贴近度」 |
| 逐字相同 | 5 | finishing SKILL.md + systematic-debugging 附属 4（`condition-based-waiting.md` / `-example.ts` / `defense-in-depth.md` / `root-cause-tracing.md`） |
| hooks | 3 | `hooks.json` / `run-hook.cmd` / `session-start` 与官方 v7.0.2 **字节级一致**（2026-12-07 换新版，含安全修复），注入器读 Lite 中文 bootstrap |
| 官方顶层不接管 | — | tests/（Lite 只取 systematic-debugging 压力场景 5 件）· scripts/ · AGENTS.md · package.json · index.js · gemini-extension.json · assets/ · docs/ · CODE_OF_CONDUCT.md · RELEASE-NOTES.md（以官方 git tag 对照即可） |

**两处「删除」其实是同构而非拒绝：** 压力测试场景 5 件官方 v7.0.2 也移到了 `tests/systematic-debugging/pressure-scenarios/`（Lite 同路径）；`plan-document-reviewer-prompt.md` 与 `spec-document-reviewer-prompt.md` 官方也已删——两侧同向，不计入分歧。

顶层另有一处**重写**而非新增：`README.md`（中文重写 + Mermaid 工作流图）；`LICENSE` 与官方逐字相同（2026-12-10 复核 diff=0）。`CLAUDE.md` 是 **Lite 独有**——官方 v7.0.2 已删除该文件（12-07 裁决「拒绝删 CLAUDE.md」），不存在「重写官方贡献者指南」一说。

### 技能贴近度（2026-12-10 对真实 v7.0.2 全量复测；下次同步后更新）

归一化行尾后 diff（官方 **v7.0.2** → Lite），变更行计数 `diff | grep -c '^[<>]'`。**基准已核实**：2026-12-10 从 GitHub 取 v7.0.2 tarball 替换本地镜像（旧镜像停在 v6.4.1），指纹三重核对——`plugin.json` = 7.0.2 / RELEASE-NOTES 首条 v7.0.2（2026-11-03）/ 236 文件全数解出。**12-07 那轮的数字是准的**，当时只是本地镜像未更新导致无法复现。**语言列**（CLAUDE.md 硬约束 1）：英=对照层，同步可直接套 / 小改；中=改造层，重译落位：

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

**字节数红线：** Claude Code 压缩后重附技能时截断在 20,000 字符，超出部分整会话丢失；Lite 自定红线 16 KB（16,000 bytes，留 20% 余量），由 `tests/smoke.sh` 第 8 类机械守住。2026-12-17 实测 Lite 全库最大 SDD 14,764 / writing-plans 12,846 / brainstorming 11,144 bytes，**全部低于红线**——这是拒绝官方「拆 references/」方案的依据。

**2026-09-28 语言分层裁决（收回当日上午的「全文中文化」决策）：** 测试夹具与 diff≤60 的对照层一律英文——保住「直接套 / 小改」的同步能力；diff≥84 的改造层用简体中文——对照性本就靠人读两份文档，翻译不额外损失。清单与检测是 `tests/smoke.sh` 第 4 类断言（权威源）。5 文件（verification / systematic / dispatching / receiving / worktrees）回退英文，「贴近」档从 0 恢复到 5 个；回退时以英文形态保留了两处 Match the Form 实质改造（receiving 的正向配方、worktrees 的 house form 表），未走 `git checkout` 整文件回滚。

**2026-09-30 追加（finishing 归入对照层）：** finishing-a-development-branch 整文件复用官方原文，diff 205→0，归入对照层（「贴近」档 5→6）；已并入 `tests/smoke.sh` 第 4 类英文清单。核销依据：官方正文 L106 `clean up the worktree (Step 6), then delete the branch` 与 L163 `worktree removal must run from outside the worktree` 已覆盖 Lite 原两条独有合理化条目；且官方多一条 Lite 完全缺失的基线防护（`The base branch is obviously main` → `Confirm the fork point or ask`，Lite 原 Step 3 仅有 `git merge-base` 命令）。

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

辅助文件（2026-12-10 对真实 v7.0.2 复核）：`code-reviewer.md` diff=285 / `implementer-prompt.md` diff=315 为重写级；`writing-good-tests.md` diff=230（Lite 重写 66 行 vs 官方 198 行）；systematic-debugging 的 **4 个**附属文件 diff=0（英文，随对照层），`find-polluter.sh` 仅注释折行差异（diff=5）；Lite 独有 2 文件（`diagram-driven-design.md` / `spec-reviewer-prompt.md`）零冲突；测试夹具 `test-*.md` 一律英文。

