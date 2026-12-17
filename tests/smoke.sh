#!/usr/bin/env bash
# 最小结构冒烟测试：纯文件断言、零依赖。跑法：bash tests/smoke.sh
# 覆盖 8 类机械约束（frontmatter 合法 / 文件引用存在 / 技能引用可解析 / 语言分层 / 测试场景不在 skills/ / 跨文件控制流一致 / 版本号七处一致 / 技能文件不超过 16 KB）。
# 判断类问题（规则语义、措辞形态）不在其列——那是审查的职责。
set -u
FAIL=0
fail() { echo "FAIL: $1"; FAIL=1; }

for skill in skills/*/SKILL.md; do
  # 1. frontmatter 合法：首行 ---、含 name 与 description、三行内闭合
  head -1 "$skill" | grep -qx -- '---' || fail "$skill: 缺 frontmatter 开栏"
  awk '/^---$/{n++} n==2{exit} n>=1' "$skill" | grep -q '^name:' || fail "$skill: frontmatter 缺 name"
  awk '/^---$/{n++} n==2{exit} n>=1' "$skill" | grep -q '^description:' || fail "$skill: frontmatter 缺 description"
  awk '/^---$/{n++} n==2{exit} n>=1' "$skill" | grep -q '^description:.\+' || fail "$skill: description 为空"
done

# 2. markdown 相对文件引用存在（[x](y.md) 与反引号相对路径 .md 引用）
for f in $(find skills -name '*.md'); do
  dir=$(dirname "$f")
  grep -o ']([A-Za-z0-9_./-]*\.md)' "$f" | sed 's/^](\(.*\))$/\1/' | while read -r ref; do
    [ -e "$dir/$ref" ] || echo "FAIL: $f 引用的 $ref 不存在"; done | grep -q FAIL && FAIL=1
done

# 3. superpowers:技能引用可解析（技能目录存在）
grep -rho 'superpowers:[a-z-]*' skills --include='*.md' | sort -u | while read -r ref; do
  name=${ref#superpowers:}
  [ -d "skills/$name" ] || echo "FAIL: $ref 无对应技能目录"
done | grep -q FAIL && FAIL=1

# 4. 语言分层：对照层（与官方 diff≤60，下次同步可直接套）与测试夹具保持英文，保逐字对照性
#    检测 CJK 首字节：U+4E00-U+9FFF 的 UTF-8 为 0xE4-0xE9 开头三字节（em dash / 全角引号是 E2/E3，不误报）
LANG_EN=(skills/verification-before-completion/SKILL.md
         skills/receiving-code-review/SKILL.md
         skills/systematic-debugging/SKILL.md
         skills/dispatching-parallel-agents/SKILL.md
         skills/using-git-worktrees/SKILL.md
         skills/finishing-a-development-branch/SKILL.md
         tests/systematic-debugging/pressure-scenarios/test-*.md)
for f in "${LANG_EN[@]}"; do
  [ -e "$f" ] || { fail "$f: 语言契约清单中的文件不存在"; continue; }
  LC_ALL=C grep -q $'[\xe4-\xe9]' "$f" && fail "$f: 对照层/测试夹具须保持英文，含中文字符"
done

# 5. 压力测试场景不得留在 skills/ 下——开头是「This is a real scenario. You must
#    choose and act」，agent 中途检索到会被当成真任务（官方 v7.0.2 移入 tests/）
for f in $(find skills -name 'test-*.md' -o -name 'CREATION-LOG.md'); do
  fail "$f: 测试场景须放 tests/，不得留在 skills/ 下"
done

# 6. 跨文件/跨节控制流一致：同一件事在两处不得给出相反规则。
#    2026-12-10 修的两个真实矛盾，机械可验，防下次同步时被官方措辞盖回去。
grep -q '整体 spec-review 通过后' skills/requesting-code-review/SKILL.md && fail "requesting-code-review: code-review 被挂回 spec-review 通过之后（应与 spec-review 同轮派发）"
grep -q '进入整体 code-review' skills/subagent-driven-development/spec-reviewer-prompt.md && fail "spec-reviewer-prompt: 顺序门控残留（应两侧同轮、finding 合并后 ONE fix）"
grep -q 'existing project-local directory > path declared' skills/using-git-worktrees/SKILL.md && fail "using-git-worktrees: house form 的目录优先级与 Step 1b 相反"
#    B6（同日第二批）：分类已内联在 bootstrap，brainstorming 只在 Architectural 加载。
#    description 是路由面——它一放宽，正文改得再对也照样被全量加载，改动等于没做。
grep -q '在任何创造性工作之前必须使用' skills/brainstorming/SKILL.md && fail "brainstorming: description 放宽回「任何创造性工作」（应只在 Architectural 触发，否则 B6 分类内联失效）"
grep -q '先 brainstorming 分类' skills/using-superpowers/SKILL.md && fail "using-superpowers: 分类被挂回 brainstorming（应先用 bootstrap 内联三行分类）"
#    执行二选一的判据：SDD 任务级只有任务自审（SKILL.md「任务级只有任务自审」），
#    没有每任务审查门。拿它当选择判据 = 承诺一个不存在的机制。
grep -q '每任务审查门' skills/writing-plans/SKILL.md && fail "writing-plans: 执行交接判据提到「每任务审查门」——SDD 无此机制，真实判据是上下文隔离"
#    流程三拆（2026-12-17 裁决）：brainstorming 产出按需蓝图 + spec（做什么）+ design（怎么做），
#    writing-plans 只写 tasks 计划。蓝图按复杂度推荐、用户选定（不是每次必写）；模型接口签名与
#    内部共享类型字段级定义仍归计划层 Layer 0；跨端 Request/Response DTO 在 design §4 用 classDiagram 定义。
#    官方没有蓝图/spec/design 四段概念，下游同步时容易被官方措辞盖回去——这些是防回退锚点。
[ -e skills/brainstorming/spec-guide.md ] || fail "brainstorming: 缺 spec-guide.md（spec 编写指导）"
[ -e skills/brainstorming/design-guide.md ] || fail "brainstorming: 缺 design-guide.md（design 编写指导）"
[ -e skills/brainstorming/blueprint-guide.md ] || fail "brainstorming: 缺 blueprint-guide.md（蓝图编写指导）"
[ -e skills/brainstorming/doc-guide.md ] && fail "brainstorming: doc-guide.md 应已拆为 blueprint-guide / spec-guide / design-guide"
grep -q '蓝图只定产品战略需求' skills/brainstorming/blueprint-guide.md || fail "brainstorming: 蓝图编写指导缺失（蓝图只定产品战略需求）"
grep -q '推荐写蓝图' skills/brainstorming/blueprint-guide.md && grep -q '推荐不写蓝图' skills/brainstorming/blueprint-guide.md || fail "brainstorming: 蓝图按需（须同时写明何时推荐写、何时推荐不写）"
grep -q '需要蓝图' skills/brainstorming/SKILL.md && grep -q '不需要蓝图' skills/brainstorming/SKILL.md || fail "brainstorming: 流程缺蓝图按需分支（复杂新产品才写蓝图）"
grep -q '模块拆分与职责' skills/brainstorming/design-guide.md || fail "brainstorming: design 骨架缺「模块拆分与职责」（职责边界是并行开发的前提）"
grep -q '暴露的接口签名' skills/brainstorming/spec-guide.md skills/brainstorming/design-guide.md && fail "brainstorming: 仍要求文档写模块接口签名（应归计划层 Layer 0 契约任务）"
grep -q '公共类型（Domain Types、DTO、Props）' skills/brainstorming/spec-guide.md skills/brainstorming/design-guide.md && fail "brainstorming: 仍要求文档写共享类型字段级定义（内部共享类型应归计划层）"
grep -q 'Request/Response DTO（classDiagram' skills/brainstorming/design-guide.md || fail "brainstorming: 跨端 Request/Response DTO 未用 classDiagram 定义（跨端契约归 design §4）"
#    classDiagram 两用（2026-12-17）：design §4 画跨端 Request/Response DTO；
#    计划层 Layer 0 画内部模块契约。endpoint / HTTP method / 状态码 / 鉴权 classDiagram 画不出，
#    仍留在跨端契约表。模块接口表与 classDiagram 重合（同为签名），已删。
grep -q '每个项目的设计文档必须包含此图' skills/brainstorming/diagram-driven-design.md && fail "diagram-driven-design: classDiagram 被挂回设计文档必含（只有前后端分离项目的 design §4 DTO 画）"
grep -q '模块接口表' skills/brainstorming/diagram-driven-design.md && fail "diagram-driven-design: 模块接口表与 classDiagram 重合（同为签名），应只留 classDiagram"
#    内容判据（2026-12-10）：只写模型猜不到或猜错代价高的东西。
#    模型变强后，文档冗余成了阅读成本的主要来源——这条是防回退锚点。
grep -q '模型猜不到' skills/brainstorming/spec-guide.md || fail "brainstorming: spec 内容判据缺失（只写模型猜不到或猜错代价高的东西）"
grep -q '模型猜不到' skills/brainstorming/design-guide.md || fail "brainstorming: design 内容判据缺失（只写模型猜不到或猜错代价高的东西）"
#    spec 骨架（2026-12-17）：五节固定（概述/目标/功能规格/非功能/验收）；design 五节（架构/模块/选型/契约/数据）。
#    骨架保证每份文档同一阅读契约；下次同步重译 brainstorming 时容易被当排版细节清掉。
grep -q '骨架（五节固定）' skills/brainstorming/spec-guide.md || fail "brainstorming: spec 骨架缺失（五节固定是「每份文档同一形状、读者靠章节名导航」的保证）"
grep -q '骨架（五节固定）' skills/brainstorming/design-guide.md || fail "brainstorming: design 骨架缺失（五节固定是「每份文档同一形状、读者靠章节名导航」的保证）"
grep -q '## 4. 整体架构设计' skills/brainstorming/spec-guide.md && fail "brainstorming: spec 骨架仍含架构/模块/选型/契约/数据（应迁到 design）"
grep -q '架构模式与分层' skills/brainstorming/design-guide.md || fail "brainstorming: design 骨架缺架构节（架构模式与分层）"
grep -q '怎么读：拍板读' skills/brainstorming/spec-guide.md || fail "brainstorming: spec 骨架缺「怎么读」必读节标注（章节固定后，阅读路径靠它给出）"
#    重复与图表分工（2026-12-16）：实测样本里幂等机制被完整叙述 6 次、失败分支 3 次——
#    根因是图表规范曾要求 flowchart / sequenceDiagram / stateDiagram 各自「覆盖失败分支」。
#    前两条守新规则，第三条挡旧措辞回灌。
grep -q '一处定义' skills/brainstorming/spec-guide.md || fail "brainstorming: 「一处定义」规则缺失（同一规则只完整叙述一次，是防重复的锚点）"
grep -q '同一事实不在两张图里各画一次' skills/brainstorming/spec-guide.md || fail "brainstorming: 缺「一张图一个职责」原则（防三图重复的锚点）"
#    结构用图（2026-12-17）：样本仍以文字与长表格为主（§8 概念来源链写成文字箭头、
#    §6/§3.1 单元格塞整段解释）——根因是契约「不规定形态」与「优先用图」都是软话。
#    现在结构关系一律用图、表单元格写短语；erDiagram 给 design §5 实体关系一个示例。
grep -q '结构关系一律用图' skills/brainstorming/spec-guide.md || fail "brainstorming: 缺「结构关系一律用图」判据（防回退成文字堆）"
grep -q 'erDiagram' skills/brainstorming/diagram-driven-design.md || fail "diagram-driven-design: 缺 erDiagram 示例（design §5 数据设计的实体关系图）"
grep -q 'erDiagram' skills/brainstorming/design-guide.md || fail "brainstorming: design §5 未指向 erDiagram（实体关系用图）"
grep -q '覆盖正常路径 + 异常分支' skills/brainstorming/diagram-driven-design.md && fail "diagram-driven-design: flowchart 仍要求覆盖异常分支（失败分支归失败矩阵，三张图各画一遍即重复）"
#    稳定编号与待澄清（2026-12-16，对照 spec-kit / Kiro / OpenSpec）：需求没有可枚举单位时，
#    计划自审的「spec 覆盖」无法逐条执行；章节锚点随改名失效，编号才是稳定引用面。
grep -q '稳定编号' skills/brainstorming/spec-guide.md || fail "brainstorming: 稳定编号规则缺失（R/D/G 编号是 spec 与计划之间的引用面）"
grep -q '待澄清' skills/brainstorming/spec-guide.md || fail "brainstorming: 待澄清标记缺失（自审「修掉占位符」与「把问题带给用户」会互相矛盾）"
grep -q '编号是引用面' skills/writing-plans/SKILL.md || fail "writing-plans: 规格索引未以编号为引用面（章节名可改，锚点会失效）"
#    三类发现（2026-12-17 往返）：先加了一次外部通读（fresh 子代理通读），同日撤回——
#    它抓到的是语义错误而非排版，但起作用的是「固定输出形状」不是 fresh context，且每次派发约 8–10k token。
#    现在形状留在自审里：写下三类发现、每条带 file:line、没有就写「无」。
grep -q '三类发现' skills/brainstorming/spec-guide.md || fail "brainstorming: spec 自审缺「三类发现」固定输出形状"
grep -q '三类发现' skills/brainstorming/design-guide.md || fail "brainstorming: design 自审缺「三类发现」固定输出形状"
#    按需加载指针（2026-12-17）：SKILL.md 只留主干，三份 guide 按阶段先 Read。
#    指针不写「先 Read」会被跳过——规则进了不加载的文件，等于没写。
for g in blueprint-guide spec-guide design-guide; do
  grep -q "先 Read \[$g.md\]" skills/brainstorming/SKILL.md || fail "brainstorming: 缺 $g.md 的强制指针（按需加载不写「先 Read」会被跳过）"
done
#    四段流程门控与路径（2026-12-17）：蓝图 → spec → design → plan，每份书面文档一道批准门。
grep -q '书面 spec 批准 → 才允许写 design 文件' skills/brainstorming/SKILL.md || fail "brainstorming: HARD-GATE 缺 spec→design 阶段授权（跨层一步批准即跳级）"
grep -q '书面 design 批准 → 才允许调用 writing-plans' skills/brainstorming/SKILL.md || fail "brainstorming: HARD-GATE 缺 design→writing-plans 阶段授权"
grep -q 'docs/superpowers/blueprints/YYYY-MM-DD-<topic>-blueprint.md' skills/brainstorming/SKILL.md || fail "brainstorming: 缺蓝图产出路径（蓝图为按需产出）"
grep -q 'docs/superpowers/specs/YYYY-MM-DD-<topic>-spec.md' skills/brainstorming/SKILL.md || fail "brainstorming: 缺 spec 产出路径"
grep -q 'docs/superpowers/designs/YYYY-MM-DD-<topic>-design.md' skills/brainstorming/SKILL.md || fail "brainstorming: 缺 design 产出路径"
grep -q 'erDiagram\|classDiagram\|flowchart' skills/brainstorming/blueprint-guide.md && fail "brainstorming: 蓝图不产 Mermaid 正式图表骨架图（正式图表归 spec / design）"
#    计划内容判据（2026-12-10）：与设计文档同形，避免犯同样的错。
#    第二条防瘦身误删分层机制——契约任务永远 Layer 0 是分层并行的前提。
grep -q '模型猜不到' skills/writing-plans/SKILL.md || fail "writing-plans: 计划内容判据缺失（只写模型猜不到或猜错代价高的东西）"
grep -q '契约任务（定义共享类型/接口）永远 Layer 0' skills/writing-plans/SKILL.md || fail "writing-plans: 分层不变量缺失（契约任务永远 Layer 0 是分层并行前提，勿在瘦身中删掉）"
#    模板自示范重复（2026-12-10 第五调）：模板里的验收标准与步骤逐字重复、
#    「目标」是「需求描述」的摘要副本、Review Focus 强制 5 条与自审允许空节矛盾。
#    模型照抄模板比技能正文的重复更直接地导致计划写太细——这三条是防回退锚点。
grep -q '一句话——此任务交付什么' skills/writing-plans/SKILL.md && fail "writing-plans: 任务结构仍有「目标」字段（它是「需求描述」的摘要副本，合格形态也不检查它）"
grep -q '5 类' skills/writing-plans/SKILL.md && fail "writing-plans: Review Focus 仍有「5 类」数字规定（与自审「空节意味着检查过没找到」矛盾）"
grep -q '\*\*不做：\*\*' skills/writing-plans/SKILL.md || fail "writing-plans: 任务结构缺「不做」字段（任务边界无字段承载，内容判据却要求写边界）"
#    步骤字段（2026-12-10 第六调）：任务本身可交付可验收，步骤是任务内部实现路径，
#    属实现者——测试步指向验收标准零信息、代码步签名归 Produces、验证步模型会做对。
#    executing-plans 的执行模型同步改为按验收标准，放弃官方 Expected: 机制。
grep -q '\*\*步骤：\*\*' skills/writing-plans/SKILL.md && fail "writing-plans: 任务结构复活「步骤」字段（契约归 Produces、验收归验收标准，步骤是实现者的路径）"
grep -q 'Expected:' skills/executing-plans/SKILL.md && fail "executing-plans: 仍依赖计划的 Expected: 行（步骤字段已删，执行模型应按验收标准）"
#    逐级职责（2026-12-10 第七调）：蓝图 → 设计文档 → 计划，计划只读设计文档。
#    计划层出现「蓝图」即职责越级——机械可验的边界不该靠人读。
grep -q '蓝图' skills/writing-plans/SKILL.md && fail "writing-plans: 计划层出现蓝图引用（计划只对设计文档负责，蓝图是设计层的上游）"
#    技能审查（2026-12-11 全量 review）：P0 真实矛盾与 P1 断链的机械守护。
#    取任务命令写成字面量占位符 N——计划里是 Task 0/1/2，按字面 grep 匹配不到任何行，
#    EP 取任务与 SDD 行号解析都靠它，照抄即失效。
for f in skills/subagent-driven-development/SKILL.md skills/subagent-driven-development/implementer-prompt.md skills/executing-plans/SKILL.md; do
  grep -qF 'grep -n "^### Task N:"' "$f" && fail "$f: 取任务命令写成字面量占位符 N（计划里是 Task 0/1/2，按字面 grep 匹配不到任何行）"
done
#    BASE 两套定义并存：记录侧 git rev-parse HEAD vs 审查侧 git merge-base origin/main HEAD，
#    续跑场景（分支已有前序 commit）两者不等。
for f in skills/subagent-driven-development/SKILL.md skills/executing-plans/SKILL.md; do
  grep -q 'rev-parse HEAD' "$f" && fail "$f: Base SHA 记录用 git rev-parse HEAD（与审查侧 git merge-base origin/main HEAD 不一致，续跑时两者不等）"
done
grep -q '审查员返回：.*搁置判定' skills/requesting-code-review/code-reviewer.md || fail "code-reviewer: 「审查员返回」漏了搁置判定（模板要求输出，EP/SDD 都承诺逐条裁决）"
grep -q '\*\*优点' skills/subagent-driven-development/spec-reviewer-prompt.md || fail "spec-reviewer-prompt: 输出格式缺「优点」节（模板却要求认可优点）"
grep -q '每一项创建任务' skills/brainstorming/SKILL.md && fail "brainstorming: 「为每一项创建任务」与 using-superpowers「不为每个 checkbox 建任务」矛盾"
grep -q '证明每一步' skills/executing-plans/SKILL.md && fail "executing-plans: 残留「证明每一步」（步骤字段已删）"
grep -q 'classDiagram' skills/writing-plans/SKILL.md || fail "writing-plans: 未引用 classDiagram 规范（跨端 DTO 与模块契约的语法都在 diagram-driven-design）"
grep -q '跨端 Request/Response DTO 例外' skills/writing-plans/SKILL.md || fail "writing-plans: 缺跨端 DTO 例外说明（design §4 已定义，Layer 0 不重画）"
grep -q 'design §4 已用 classDiagram 定义' skills/writing-plans/SKILL.md || fail "writing-plans: 跨端 DTO 例外未指向 design §4（doc-guide 已拆为 spec-guide / design-guide）"
grep -q '技术方案' skills/writing-plans/SKILL.md && fail "writing-plans: 计划层出现「技术方案」（怎么做归 design，计划只写 tasks）"
#    流程断链（2026-12-11 断链普查）：① 技能名裸用——Skill 工具调用要完整名
#    ② Bounded 路径不加载 brainstorming，它独有的「纯文档交付跳过 code-review」规则就没人说了
#    ③ ONE fix / 自己修正是 receiving-code-review 的精确触发点，不指向它等于靠运气
#    ④ brainstorming 的 Spike/Bounded 步骤清单是死内容（Bounded 不加载它，Architectural 只升不降）
for f in skills/subagent-driven-development/SKILL.md skills/subagent-driven-development/spec-reviewer-prompt.md skills/requesting-code-review/SKILL.md; do
  grep -q 'finishing-a-development-branch' "$f" && ! grep -q 'superpowers:finishing-a-development-branch' "$f" \
    && fail "$f: 引用 finishing-a-development-branch 未带 superpowers: 前缀（Skill 工具调用要完整名）"
done
grep -q '跳过 code-review' skills/using-superpowers/SKILL.md || fail "using-superpowers: Bounded 行缺 code-review 分流（纯文档交付跳过 code-review 的规则只存在于 brainstorming，而 Bounded 不加载它）"
for f in skills/subagent-driven-development/SKILL.md skills/executing-plans/SKILL.md; do
  grep -q 'superpowers:receiving-code-review' "$f" || fail "$f: 处理审查 finding 时未指向 superpowers:receiving-code-review（ONE fix / 自己修正是它的精确触发点）"
done
grep -q 'Spike（5 步）\|Bounded（5 步）' skills/brainstorming/SKILL.md && fail "brainstorming: Spike/Bounded 步骤清单是死内容（Bounded 不加载本技能，Architectural 只升不降）"
#    污染清理（2026-12-11）：禁令把模型原本不知道的概念引进上下文（ledger / progress.md），
#    元信息与跨技能对照说明是给人类维护者看的，模型用不上——这三类都要挡在技能文件外。
POLLUTE=$(grep -ril 'ledger\|progress\.md' skills --include='*.md' | tr '\n' ' ')
[ -n "$POLLUTE" ] && fail "skills 出现 ledger / progress.md（禁令把模型原本不知道的概念引进上下文）：$POLLUTE"
LEDGER_REF=$(grep -rl 'UPSTREAM\.md' skills --include='*.md' | tr '\n' ' ')
[ -n "$LEDGER_REF" ] && fail "skills 出现 UPSTREAM.md 引用（模型读不到台账，元信息是污染）：$LEDGER_REF"
XREF=$(grep -rl '与官方.*一致\|与 SDD.*一致\|与 Native.*一致\|与上游.*一致' skills --include='*.md' | tr '\n' ' ')
[ -n "$XREF" ] && fail "skills 出现跨技能对照说明（给人类维护者看的，模型用不上）：$XREF"

# 7. 版本号七处一致：plugin.json 是权威源，其余六处必须跟上。
#    v6.4.1-l2 发版曾漏同步 CLAUDE.md——漏改机械可验，不该留给人读。
#    CLAUDE.md 与 UPSTREAM.md 含多个历史版本号，裸 grep 会被别处命中，故锚定版本行。
VER=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)
[ -n "$VER" ] || fail "plugin.json: 读不出 version"
for f in .claude-plugin/marketplace.json skills/using-superpowers/SKILL.md README.md README.en.md; do
  grep -qF "$VER" "$f" || fail "$f: 版本号未同步到 $VER（权威源 .claude-plugin/plugin.json）"
done
grep -qF "**Lite 版本：** \`$VER\`" CLAUDE.md || fail "CLAUDE.md: 版本行未同步到 $VER"
grep -qF "**Lite 版本：** \`$VER\`" UPSTREAM.md || fail "UPSTREAM.md: 版本行未同步到 $VER"

# 8. 技能文件字节数红线：Claude Code 压缩后重附技能截断在 20,000 字符，Lite 自定 16 KB（16,000 bytes）留余量。
#    去掉 CR 再量——不同 checkout 的行尾不同，量的必须是同一份内容。
for f in skills/*/SKILL.md; do
  size=$(tr -d '\r' < "$f" | wc -c | tr -d '[:space:]')
  [ "$size" -gt 16000 ] && fail "$f: $size bytes，超过 16 KB 红线"
done

[ "$FAIL" = 0 ] && echo "smoke OK: $(ls skills/*/SKILL.md | wc -l) skills checked" || { echo "smoke FAILED"; exit 1; }
