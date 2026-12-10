#!/usr/bin/env bash
# 最小结构冒烟测试：纯文件断言、零依赖。跑法：bash tests/smoke.sh
# 覆盖 7 类机械约束（frontmatter 合法 / 文件引用存在 / 技能引用可解析 / 语言分层 / 测试场景不在 skills/ / 跨文件控制流一致 / 版本号七处一致）。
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
#    三层结构（2026-12-10）：蓝图由用户定、AI 只推荐；设计层契约四条以「目录结构」为首，
#    模块接口签名与共享类型字段级定义归计划层 Layer 0 契约任务。官方无蓝图概念，
#    下游同步时容易被官方措辞盖回去——这四条是防回退的锚点。
grep -q '蓝图' skills/brainstorming/SKILL.md || fail "brainstorming: 蓝图层规则缺失（三层结构被同步覆盖）"
grep -q '目录结构' skills/brainstorming/SKILL.md || fail "brainstorming: 设计层契约缺「目录结构」（应为契约第一条）"
grep -q '暴露的接口签名' skills/brainstorming/SKILL.md && fail "brainstorming: 仍要求设计文档写模块接口签名（应归计划层 Layer 0 契约任务）"
grep -q '公共类型（Domain Types、DTO、Props）' skills/brainstorming/SKILL.md && fail "brainstorming: 仍要求设计文档写共享类型字段级定义（应归计划层）"
#    classDiagram 归计划层（2026-12-10）：带字段与方法签名，由 Layer 0 契约任务画；
#    设计文档不画。模块接口表与它重合（同为签名），已删。跨端契约表保留——
#    endpoint / HTTP method / 状态码 classDiagram 画不出。
grep -q '每个项目的设计文档必须包含此图' skills/brainstorming/diagram-driven-design.md && fail "diagram-driven-design: classDiagram 被挂回设计文档必含（应归计划层 Layer 0 契约任务）"
grep -q '模块接口表' skills/brainstorming/diagram-driven-design.md && fail "diagram-driven-design: 模块接口表与 classDiagram 重合（同为签名），应只留 classDiagram"
#    设计文档内容判据（2026-12-10）：只写模型猜不到或猜错代价高的东西。
#    模型变强后，文档冗余成了阅读成本的主要来源——这条是防回退锚点。
grep -q '模型猜不到' skills/brainstorming/SKILL.md || fail "brainstorming: 设计文档内容判据缺失（只写模型猜不到或猜错代价高的东西）"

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

[ "$FAIL" = 0 ] && echo "smoke OK: $(ls skills/*/SKILL.md | wc -l) skills checked" || { echo "smoke FAILED"; exit 1; }
