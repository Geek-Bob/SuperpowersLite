#!/usr/bin/env bash
# 最小结构冒烟测试：纯文件断言、零依赖。跑法：bash tests/smoke.sh
# 覆盖 8 类机械约束（frontmatter 合法 / 文件引用存在 / 技能引用可解析 / 语言分层 / 测试场景不在 skills/ / 跨文件控制流一致 / 版本号七处一致 / 技能文件不超过 16 KB）。
# 判断类问题（规则语义、措辞形态）不在其列——那是审查的职责。
# 全部检查走 bash 内建（不 fork）：Windows 下每次外部进程（grep/awk/sed）约 140ms，整份跑完约 0.3s。
set -u
LC_ALL=C
FAIL=0
fail() { echo "FAIL: $1"; FAIL=1; }

# 文件内容锚点比对（$(<f) 是 bash 内建读取，不启动子进程）
has()    { [[ -f $1 ]] && [[ $(<"$1") == *"$2"* ]]; }
need()   { has "$1" "$2" || fail "$3"; }
forbid() { has "$1" "$2" && fail "$3"; }
exists() { [[ -e $1 ]] || fail "$2"; }

NL=$'\n'
for skill in skills/*/SKILL.md; do
  # 1. frontmatter 合法：首行 ---、含非空 name 与 description、两行 --- 内闭合
  c=$(<"$skill"); c=${c//$'\r'/}
  [[ $c == '---'$'\n'* ]] || fail "$skill: 缺 frontmatter 开栏"
  fm=${c#*$'\n'}
  fm=${fm%%$'\n---'*}
  [[ $fm =~ (^|$NL)name:[[:blank:]]*[^[:space:]] ]] || fail "$skill: frontmatter 缺 name"
  [[ $fm =~ (^|$NL)description:[[:blank:]]*[^[:space:]] ]] || fail "$skill: frontmatter 缺 description"
done

# 2. markdown 相对链接引用存在（[x](y.md)）
re_link='\]\(([A-Za-z0-9_./-]+\.md)'
for f in skills/*/*.md skills/*/*/*.md; do
  [[ -f $f ]] || continue
  c=$(<"$f"); dir=${f%/*}
  while [[ $c =~ $re_link ]]; do
    ref=${BASH_REMATCH[1]}
    [[ -e $dir/$ref ]] || fail "$f 引用的 $ref 不存在"
    c=${c#*"]($ref)"}
  done
done

# 3. superpowers:技能引用可解析（技能目录存在）
re_skill='superpowers:([a-z-]+)'
for f in skills/*/*.md skills/*/*/*.md; do
  [[ -f $f ]] || continue
  c=$(<"$f")
  while [[ $c =~ $re_skill ]]; do
    name=${BASH_REMATCH[1]}
    [[ -d skills/$name ]] || fail "superpowers:$name 无对应技能目录"
    c=${c#*"superpowers:$name"}
  done
done

# 4. 语言分层：对照层（与官方 diff≤60，下次同步可直接套）与测试夹具保持英文，保逐字对照性
#    检测 CJK 首字节：U+4E00-U+9FFF 的 UTF-8 为 0xE4-0xE9 开头三字节（em dash / 全角引号是 E2/E3，不误报）
LANG_EN=(skills/verification-before-completion/SKILL.md
         skills/receiving-code-review/SKILL.md
         skills/systematic-debugging/SKILL.md
         skills/dispatching-parallel-agents/SKILL.md
         skills/using-git-worktrees/SKILL.md
         skills/finishing-a-development-branch/SKILL.md
         tests/systematic-debugging/pressure-scenarios/test-*.md)
CJK=$'[\xe4-\xe9]'
for f in "${LANG_EN[@]}"; do
  [[ -e $f ]] || { fail "$f: 语言契约清单中的文件不存在"; continue; }
  c=$(<"$f")
  [[ $c == *$CJK* ]] && fail "$f: 对照层/测试夹具须保持英文，含中文字符"
done

# 5. 压力测试场景不得留在 skills/ 下——开头是「This is a real scenario. You must
#    choose and act」，agent 中途检索到会被当成真任务（官方 v7.0.2 移入 tests/）
for f in $(find skills -name 'test-*.md' -o -name 'CREATION-LOG.md'); do
  fail "$f: 测试场景须放 tests/，不得留在 skills/ 下"
done

# 6. 跨文件/跨节控制流一致：同一件事在两处不得给出相反规则。
#    2026-12-10 修的两个真实矛盾，机械可验，防下次同步时被官方措辞盖回去。
forbid skills/requesting-code-review/SKILL.md '整体 spec-review 通过后' "requesting-code-review: code-review 被挂回 spec-review 通过之后（应与 spec-review 同轮派发）"
forbid skills/subagent-driven-development/spec-reviewer-prompt.md '进入整体 code-review' "spec-reviewer-prompt: 顺序门控残留（应两侧同轮、finding 合并后 ONE fix）"
forbid skills/using-git-worktrees/SKILL.md 'existing project-local directory > path declared' "using-git-worktrees: house form 的目录优先级与 Step 1b 相反"
#    B6（同日第二批）：分类已内联在 bootstrap，brainstorming 只在 Architectural 加载。
#    description 是路由面——它一放宽，正文改得再对也照样被全量加载，改动等于没做。
forbid skills/brainstorming/SKILL.md '在任何创造性工作之前必须使用' "brainstorming: description 放宽回「任何创造性工作」（应只在 Architectural 触发，否则 B6 分类内联失效）"
forbid skills/using-superpowers/SKILL.md '先 brainstorming 分类' "using-superpowers: 分类被挂回 brainstorming（应先用 bootstrap 内联三行分类）"
#    执行二选一的判据：SDD 任务级只有任务自审（SKILL.md「任务级只有任务自审」），
#    没有每任务审查门。拿它当选择判据 = 承诺一个不存在的机制。
forbid skills/writing-plans/SKILL.md '每任务审查门' "writing-plans: 执行交接判据提到「每任务审查门」——SDD 无此机制，真实判据是上下文隔离"
#    流程三拆（2026-12-17 裁决）：brainstorming 产出按需蓝图 + spec（做什么）+ design（怎么做），
#    writing-plans 只写 tasks 计划。蓝图按复杂度推荐、用户选定（不是每次必写）；模型接口签名与
#    内部共享类型字段级定义仍归计划层 Layer 0；跨端 Request/Response DTO 在 design §4 用 classDiagram 定义。
#    官方没有蓝图/spec/design 四段概念，下游同步时容易被官方措辞盖回去——这些是防回退锚点。
exists skills/brainstorming/spec-guide.md "brainstorming: 缺 spec-guide.md（spec 编写指导）"
exists skills/brainstorming/design-guide.md "brainstorming: 缺 design-guide.md（design 编写指导）"
exists skills/brainstorming/blueprint-guide.md "brainstorming: 缺 blueprint-guide.md（蓝图编写指导）"
[[ -e skills/brainstorming/doc-guide.md ]] && fail "brainstorming: doc-guide.md 应已拆为 blueprint-guide / spec-guide / design-guide"
need skills/brainstorming/blueprint-guide.md '蓝图只定产品战略需求' "brainstorming: 蓝图编写指导缺失（蓝图只定产品战略需求）"
{ has skills/brainstorming/blueprint-guide.md '推荐写蓝图' && has skills/brainstorming/blueprint-guide.md '推荐不写蓝图'; } || fail "brainstorming: 蓝图按需（须同时写明何时推荐写、何时推荐不写）"
{ has skills/brainstorming/SKILL.md '需要蓝图' && has skills/brainstorming/SKILL.md '不需要蓝图'; } || fail "brainstorming: 流程缺蓝图按需分支（复杂新产品才写蓝图）"
need skills/brainstorming/design-guide.md '模块拆分与职责' "brainstorming: design 骨架缺「模块拆分与职责」（职责边界是并行开发的前提）"
for f in skills/brainstorming/spec-guide.md skills/brainstorming/design-guide.md; do
  forbid "$f" '暴露的接口签名' "brainstorming: 仍要求文档写模块接口签名（应归计划层 Layer 0 契约任务）"
  forbid "$f" '公共类型（Domain Types、DTO、Props）' "brainstorming: 仍要求文档写共享类型字段级定义（内部共享类型应归计划层）"
done
need skills/brainstorming/design-guide.md 'Request/Response DTO（classDiagram' "brainstorming: 跨端 Request/Response DTO 未用 classDiagram 定义（跨端契约归 design §4）"
#    classDiagram 两用（2026-12-17）：design §4 画跨端 Request/Response DTO；
#    计划层 Layer 0 画内部模块契约。endpoint / HTTP method / 状态码 / 鉴权 classDiagram 画不出，
#    仍留在跨端契约表。模块接口表与 classDiagram 重合（同为签名），已删。
forbid skills/brainstorming/diagram-driven-design.md '每个项目的设计文档必须包含此图' "diagram-driven-design: classDiagram 被挂回设计文档必含（只有前后端分离项目的 design §4 DTO 画）"
forbid skills/brainstorming/diagram-driven-design.md '模块接口表' "diagram-driven-design: 模块接口表与 classDiagram 重合（同为签名），应只留 classDiagram"
#    内容判据（2026-12-10）：只写模型猜不到或猜错代价高的东西。
#    模型变强后，文档冗余成了阅读成本的主要来源——这条是防回退锚点。
#    2026-12-17 去重：三份 guide 共用规则（内容判据 / 一处定义 / 形态 / 待澄清 / 呈现节奏 / 自审表）上收到 SKILL。
need skills/brainstorming/SKILL.md '模型猜不到' "brainstorming: 共用内容判据缺失（只写模型猜不到或猜错代价高的东西）"
#    spec 骨架（2026-12-17）：五节固定（概述/目标/功能规格/非功能/验收）；design 五节（架构/模块/选型/契约/数据）。
#    骨架保证每份文档同一阅读契约；下次同步重译 brainstorming 时容易被当排版细节清掉。
need skills/brainstorming/spec-guide.md '骨架（五节固定）' "brainstorming: spec 骨架缺失（五节固定是「每份文档同一形状、读者靠章节名导航」的保证）"
need skills/brainstorming/design-guide.md '骨架（五节固定）' "brainstorming: design 骨架缺失（五节固定是「每份文档同一形状、读者靠章节名导航」的保证）"
need skills/brainstorming/design-guide.md '架构模式与分层' "brainstorming: design 骨架缺架构节（架构模式与分层）"
need skills/brainstorming/spec-guide.md '怎么读：拍板读' "brainstorming: spec 骨架缺「怎么读」必读节标注（章节固定后，阅读路径靠它给出）"
#    重复与图表分工（2026-12-16）：实测样本里幂等机制被完整叙述 6 次、失败分支 3 次——
#    根因是图表规范曾要求 flowchart / sequenceDiagram / stateDiagram 各自「覆盖失败分支」。
#    前两条守新规则，第三条挡旧措辞回灌；2026-12-17 起这些共用规则只在 SKILL「文档共用规则」持有。
need skills/brainstorming/SKILL.md '一处定义：' "brainstorming: 「一处定义」规则缺失（同一规则只完整叙述一次，是防重复的锚点）"
need skills/brainstorming/SKILL.md '同一事实不在两张图里各画一次' "brainstorming: 缺「一张图一个职责」原则（防三图重复的锚点）"
#    结构用图（2026-12-17）：样本仍以文字与长表格为主（§8 概念来源链写成文字箭头、
#    §6/§3.1 单元格塞整段解释）——根因是契约「不规定形态」与「优先用图」都是软话。
#    现在结构关系一律用图、表单元格写短语；erDiagram 给 design §5 实体关系一个示例。
need skills/brainstorming/SKILL.md '结构关系一律用图' "brainstorming: 缺「结构关系一律用图」判据（防回退成文字堆）"
need skills/brainstorming/diagram-driven-design.md 'erDiagram' "diagram-driven-design: 缺 erDiagram 示例（design §5 数据设计的实体关系图）"
need skills/brainstorming/design-guide.md 'erDiagram' "brainstorming: design §5 未指向 erDiagram（实体关系用图）"
forbid skills/brainstorming/diagram-driven-design.md '覆盖正常路径 + 异常分支' "diagram-driven-design: flowchart 仍要求覆盖异常分支（失败分支归失败矩阵，三张图各画一遍即重复）"
#    稳定编号与待澄清（2026-12-16，对照 spec-kit / Kiro / OpenSpec）：需求没有可枚举单位时，
#    计划自审的「spec 覆盖」无法逐条执行；章节锚点随改名失效，编号才是稳定引用面。
#    2026-12-17：待澄清定义只有一个家（SKILL 共用规则），guide 不再各自复制。
need skills/brainstorming/spec-guide.md '稳定编号' "brainstorming: 稳定编号规则缺失（R/D/G 编号是 spec 与计划之间的引用面）"
need skills/brainstorming/SKILL.md '待澄清标记：' "brainstorming: 待澄清标记缺失（自审「修掉占位符」与「把问题带给用户」会互相矛盾）"
for f in skills/brainstorming/spec-guide.md skills/brainstorming/design-guide.md; do
  forbid "$f" '**待澄清标记：**' "brainstorming: 待澄清标记又在 guide 里复制了一份（共用规则只在 SKILL）"
done
need skills/writing-plans/SKILL.md '编号是引用面' "writing-plans: 规格索引未以编号为引用面（章节名可改，锚点会失效）"
#    三类发现（2026-12-17 往返）：先加了一次外部通读（fresh 子代理通读），同日撤回——
#    它抓到的是语义错误而非排版，但起作用的是「固定输出形状」不是 fresh context，且每次派发约 8–10k token。
#    现在形状留在自审里：写下三类发现、每条带 file:line、没有就写「无」。自审表合并到 SKILL 共用规则。
need skills/brainstorming/SKILL.md '三类发现' "brainstorming: 自审缺「三类发现」固定输出形状"
#    按需加载指针（2026-12-17）：SKILL.md 只留主干，三份 guide 按阶段先 Read。
#    指针不写「先 Read」会被跳过——规则进了不加载的文件，等于没写。
for g in blueprint-guide spec-guide design-guide; do
  need skills/brainstorming/SKILL.md "先 Read [$g.md]" "brainstorming: 缺 $g.md 的强制指针（按需加载不写「先 Read」会被跳过）"
done
#    四段流程门控与路径（2026-12-17）：蓝图 → spec → design → plan，每份书面文档一道批准门。
need skills/brainstorming/SKILL.md '书面 spec 批准 → 才允许写 design 文件' "brainstorming: HARD-GATE 缺 spec→design 阶段授权（跨层一步批准即跳级）"
need skills/brainstorming/SKILL.md '书面 design 批准 → 才允许调用 writing-plans' "brainstorming: HARD-GATE 缺 design→writing-plans 阶段授权"
need skills/brainstorming/SKILL.md '蓝图只解锁第一个版本的 spec' "brainstorming: Red Flag 未写明蓝图批准只解锁第一个版本的 spec"
#    归属收口（2026-12-17 整体审查）：失败码归 spec §3.3，design §4 只写传输映射；design 自审需求一致性条件化。
need skills/brainstorming/spec-guide.md '失败场景、用户可见表现与失败码 → §3.3' "brainstorming: 失败码归属缺失（归 spec §3.3，design 只写传输映射）"
need skills/brainstorming/design-guide.md '引用 spec 的失败码' "brainstorming: design §4 未写明引用 spec 失败码（不得重定义错误码）"
need skills/brainstorming/SKILL.md '有蓝图时一并对照蓝图' "brainstorming: design 自审需求一致性未条件化（无蓝图时不成立）"
forbid skills/brainstorming/design-guide.md '对照 spec 与蓝图' "brainstorming: design 自审仍无条件对照蓝图（无蓝图时不成立）"
#    共用规则已上收 SKILL（去重防漂移）：guide 不得再各自复制待澄清 / 自审表。
need skills/brainstorming/SKILL.md '文档共用规则' "brainstorming: 缺「文档共用规则」节（共用规则必须单一持有，guide 只留特有部分）"
need skills/brainstorming/SKILL.md 'docs/superpowers/blueprints/YYYY-MM-DD-<topic>-blueprint.md' "brainstorming: 缺蓝图产出路径（蓝图为按需产出）"
need skills/brainstorming/SKILL.md 'docs/superpowers/specs/YYYY-MM-DD-<topic>-spec.md' "brainstorming: 缺 spec 产出路径"
need skills/brainstorming/SKILL.md 'docs/superpowers/designs/YYYY-MM-DD-<topic>-design.md' "brainstorming: 缺 design 产出路径"
for pat in erDiagram classDiagram flowchart; do
  forbid skills/brainstorming/blueprint-guide.md "$pat" "brainstorming: 蓝图不产 Mermaid 正式图表骨架图（正式图表归 spec / design）"
done
#    计划内容判据（2026-12-10）：与设计文档同形，避免犯同样的错。
#    第二条防瘦身误删分层机制——契约任务永远 Layer 0 是分层并行的前提。
need skills/writing-plans/SKILL.md '模型猜不到' "writing-plans: 计划内容判据缺失（只写模型猜不到或猜错代价高的东西）"
need skills/writing-plans/SKILL.md '契约任务（定义共享类型/接口）永远 Layer 0' "writing-plans: 分层不变量缺失（契约任务永远 Layer 0 是分层并行前提，勿在瘦身中删掉）"
#    模板自示范重复（2026-12-10 第五调）：模板里的验收标准与步骤逐字重复、
#    「目标」是「需求描述」的摘要副本、Review Focus 强制 5 条与自审允许空节矛盾。
#    模型照抄模板比技能正文的重复更直接地导致计划写太细——这三条是防回退锚点。
forbid skills/writing-plans/SKILL.md '一句话——此任务交付什么' "writing-plans: 任务结构仍有「目标」字段（它是「需求描述」的摘要副本，合格形态也不检查它）"
forbid skills/writing-plans/SKILL.md '5 类' "writing-plans: Review Focus 仍有「5 类」数字规定（与自审「空节意味着检查过没找到」矛盾）"
#    计划头部去重（2026-12-17）：目标 / 架构 / 技术栈以 spec / design 为单一真相源，
#    计划头部只留执行契约与指针——这三条挡摘要副本复活。
forbid skills/writing-plans/SKILL.md '**目标：** [一句话描述构建什么]' "writing-plans: 计划头部重复 spec 目标（单一真相源归 spec）"
forbid skills/writing-plans/SKILL.md '**架构：** [方案摘要]' "writing-plans: 计划头部重复 design 架构（单一真相源归 design）"
forbid skills/writing-plans/SKILL.md '**技术栈：** [关键技术/库]' "writing-plans: 计划头部重复 design 技术栈（单一真相源归 design）"
need skills/writing-plans/SKILL.md '**不做：**' "writing-plans: 任务结构缺「不做」字段（任务边界无字段承载，内容判据却要求写边界）"
#    步骤字段（2026-12-10 第六调）：任务本身可交付可验收，步骤是任务内部实现路径，
#    属实现者——测试步指向验收标准零信息、代码步签名归 Produces、验证步模型会做对。
#    executing-plans 的执行模型同步改为按验收标准，放弃官方 Expected: 机制。
forbid skills/writing-plans/SKILL.md '**步骤：**' "writing-plans: 任务结构复活「步骤」字段（契约归 Produces、验收归验收标准，步骤是实现者的路径）"
forbid skills/executing-plans/SKILL.md 'Expected:' "executing-plans: 仍依赖计划的 Expected: 行（步骤字段已删，执行模型应按验收标准）"
#    逐级职责（2026-12-10 第七调）：spec / design → 计划，计划只读 spec / design。
#    计划层出现「蓝图」即职责越级——机械可验的边界不该靠人读。
forbid skills/writing-plans/SKILL.md '蓝图' "writing-plans: 计划层出现蓝图引用（计划只对 spec / design 负责，蓝图是上游）"
#    计划层整体审查（2026-12-17）：文件结构映射与各任务「文件」字段重复，已删；不得再用「子项目」；
#    spec / design 覆盖、Global Constraints 只列逐字值、版本/板块拆分退回 brainstorming。
forbid skills/writing-plans/SKILL.md '## 文件结构映射' "writing-plans: 计划头部仍有「文件结构映射」（与各任务「文件」字段重复，已删）"
forbid skills/writing-plans/SKILL.md '子项目' "writing-plans: 术语未统一为「版本/板块」"
need skills/writing-plans/SKILL.md 'spec / design 覆盖' "writing-plans: 自审缺 design 覆盖维度（design §1–§5 的实现落点无人检查）"
need skills/writing-plans/SKILL.md '只列逐字精确值' "writing-plans: Global Constraints 未限定只列逐字精确值（选型理由归 design §3）"
need skills/writing-plans/SKILL.md '退回 brainstorming 拆分为版本/板块' "writing-plans: 范围检查越层（多版本应退回 brainstorming 拆，不在计划层拆）"
#    技能审查（2026-12-11 全量 review）：P0 真实矛盾与 P1 断链的机械守护。
#    取任务命令写成字面量占位符 N——计划里是 Task 0/1/2，按字面 grep 匹配不到任何行，
#    EP 取任务与 SDD 行号解析都靠它，照抄即失效。
for f in skills/subagent-driven-development/SKILL.md skills/subagent-driven-development/implementer-prompt.md skills/executing-plans/SKILL.md; do
  forbid "$f" 'grep -n "^### Task N:"' "$f: 取任务命令写成字面量占位符 N（计划里是 Task 0/1/2，按字面 grep 匹配不到任何行）"
done
#    BASE 两套定义并存：记录侧 git rev-parse HEAD vs 审查侧 git merge-base origin/main HEAD，
#    续跑场景（分支已有前序 commit）两者不等。
for f in skills/subagent-driven-development/SKILL.md skills/executing-plans/SKILL.md; do
  forbid "$f" 'rev-parse HEAD' "$f: Base SHA 记录用 git rev-parse HEAD（与审查侧 git merge-base origin/main HEAD 不一致，续跑时两者不等）"
done
[[ $(<"skills/requesting-code-review/code-reviewer.md") =~ 审查员返回：[^$NL]*搁置判定 ]] || fail "code-reviewer: 「审查员返回」漏了搁置判定（模板要求输出，EP/SDD 都承诺逐条裁决）"
need skills/subagent-driven-development/spec-reviewer-prompt.md '**优点' "spec-reviewer-prompt: 输出格式缺「优点」节（模板却要求认可优点）"
forbid skills/brainstorming/SKILL.md '每一项创建任务' "brainstorming: 「为每一项创建任务」与 using-superpowers「不为每个 checkbox 建任务」矛盾"
forbid skills/executing-plans/SKILL.md '证明每一步' "executing-plans: 残留「证明每一步」（步骤字段已删）"
need skills/writing-plans/SKILL.md 'classDiagram' "writing-plans: 未引用 classDiagram 规范（跨端 DTO 与模块契约的语法都在 diagram-driven-design）"
need skills/writing-plans/SKILL.md '跨端 Request/Response DTO 例外**：design §4 已用 classDiagram 定义' "writing-plans: 缺跨端 DTO 例外说明（design §4 已定义，Layer 0 不重画）"
forbid skills/writing-plans/SKILL.md '技术方案' "writing-plans: 计划层出现「技术方案」（怎么做归 design，计划只写 tasks）"
#    流程断链（2026-12-11 断链普查）：① 技能名裸用——Skill 工具调用要完整名
#    ② Bounded 路径不加载 brainstorming，它独有的「纯文档交付跳过 code-review」规则就没人说了
#    ③ ONE fix / 自己修正是 receiving-code-review 的精确触发点，不指向它等于靠运气
#    ④ brainstorming 的 Spike/Bounded 步骤清单是死内容（Bounded 不加载它，Architectural 只升不降）
for f in skills/subagent-driven-development/SKILL.md skills/subagent-driven-development/spec-reviewer-prompt.md skills/requesting-code-review/SKILL.md; do
  if has "$f" 'finishing-a-development-branch' && ! has "$f" 'superpowers:finishing-a-development-branch'; then
    fail "$f: 引用 finishing-a-development-branch 未带 superpowers: 前缀（Skill 工具调用要完整名）"
  fi
done
need skills/using-superpowers/SKILL.md '跳过 code-review' "using-superpowers: Bounded 行缺 code-review 分流（纯文档交付跳过 code-review 的规则只存在于 brainstorming，而 Bounded 不加载它）"
for f in skills/subagent-driven-development/SKILL.md skills/executing-plans/SKILL.md; do
  need "$f" 'superpowers:receiving-code-review' "$f: 处理审查 finding 时未指向 superpowers:receiving-code-review（ONE fix / 自己修正是它的精确触发点）"
done
{ has skills/brainstorming/SKILL.md 'Spike（5 步）' || has skills/brainstorming/SKILL.md 'Bounded（5 步）'; } && fail "brainstorming: Spike/Bounded 步骤清单是死内容（Bounded 不加载本技能，Architectural 只升不降）"
#    污染清理（2026-12-11）：禁令把模型原本不知道的概念引进上下文（ledger / progress.md），
#    元信息与跨技能对照说明是给人类维护者看的，模型用不上——这三类都要挡在技能文件外。
re_xref="与官方[^$NL]*一致|与 SDD[^$NL]*一致|与 Native[^$NL]*一致|与上游[^$NL]*一致"
for f in skills/*/*.md skills/*/*/*.md; do
  [[ -f $f ]] || continue
  c=$(<"$f")
  shopt -s nocasematch
  [[ $c == *ledger* || $c == *progress.md* ]] && fail "skills 出现 ledger / progress.md（禁令把模型原本不知道的概念引进上下文）：$f"
  shopt -u nocasematch
  [[ $c == *UPSTREAM.md* ]] && fail "skills 出现 UPSTREAM.md 引用（模型读不到台账，元信息是污染）：$f"
  [[ $c =~ $re_xref ]] && fail "skills 出现跨技能对照说明（给人类维护者看的，模型用不上）：$f"
done

# 7. 版本号七处一致：plugin.json 是权威源，其余六处必须跟上。
#    v6.4.1-l2 发版曾漏同步 CLAUDE.md——漏改机械可验，不该留给人读。
#    CLAUDE.md 与 UPSTREAM.md 含多个历史版本号，裸匹配会被别处命中，故锚定版本行。
VER=$(<.claude-plugin/plugin.json)
re_ver='"version"[[:blank:]]*:[[:blank:]]*"([^"]+)"'
if [[ $VER =~ $re_ver ]]; then VER=${BASH_REMATCH[1]}; else VER=""; fi
[ -n "$VER" ] || fail "plugin.json: 读不出 version"
if [ -n "$VER" ]; then
  for f in .claude-plugin/marketplace.json skills/using-superpowers/SKILL.md README.md README.en.md; do
    [[ $(<"$f") == *"$VER"* ]] || fail "$f: 版本号未同步到 $VER（权威源 .claude-plugin/plugin.json）"
  done
  [[ $(<CLAUDE.md) == *"**Lite 版本：** \`$VER\`"* ]] || fail "CLAUDE.md: 版本行未同步到 $VER"
  [[ $(<UPSTREAM.md) == *"**Lite 版本：** \`$VER\`"* ]] || fail "UPSTREAM.md: 版本行未同步到 $VER"
fi

# 8. 技能文件字节数红线：Claude Code 压缩后重附技能截断在 20,000 字符，Lite 自定 16 KB（16,000 bytes）留余量。
#    去掉 CR 再量——不同 checkout 的行尾不同，量的必须是同一份内容。
for f in skills/*/SKILL.md; do
  IFS= read -r -d '' c < "$f"
  c=${c//$'\r'/}
  (( ${#c} > 16000 )) && fail "$f: ${#c} bytes，超过 16 KB 红线"
done

if [ "$FAIL" = 0 ]; then
  n=(skills/*/SKILL.md)
  echo "smoke OK: ${#n[@]} skills checked"
else
  echo "smoke FAILED"; exit 1
fi
