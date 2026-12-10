<div align="center">

# ⚡ Superpowers Lite

**Upstream Superpowers runs tasks in a queue, reviews every task separately, and loops fixes up to 5 rounds.**
**Lite runs independent tasks at once, reviews once and thoroughly, and skips code review for pure-doc tasks.**

[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Based on](https://img.shields.io/badge/based%20on-Superpowers%20v5.1.0%20%E2%86%92%20v7.0.2-8A2BE2?style=flat-square)](https://github.com/obra/superpowers)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](https://github.com/Geek-Bob/SuperpowersLite/pulls)

[🇨🇳 **中文**](./README.md) · [🚀 Install in 30 seconds](#-install-in-30-seconds) · [💡 What you get](#-what-you-get) · [📋 Differences vs official](#-differences-vs-official) · [🎯 Who it is for](#-who-it-is-for) · [📚 Deep dives](#-deep-dives)

</div>

---

## 🚀 Install in 30 Seconds

**Uninstall the official superpowers first** — same plugin name, mutually exclusive:

```bash
claude plugin uninstall superpowers
```

```bash
claude plugin marketplace add https://github.com/Geek-Bob/SuperpowersLite.git
claude plugin install superpowers@superpowerslite
```

Works out of the box: **13 skills + a Chinese bootstrap injected into every session**, no configuration. Upgrade with `claude plugin update superpowers`.

**Verify it worked:** `claude plugin list` shows `superpowers@superpowerslite` (enabled); a new session opens with the Chinese bootstrap; when you describe a request, Claude announces its triage (Spike / Bounded / Architectural) before starting.

> ⚠️ The marketplace address must be the full HTTPS URL — the `Geek-Bob/SuperpowersLite` shorthand goes through SSH clone and fails on machines without a configured host key.
> Don't want to uninstall the official plugin? See [Deep dives](#-deep-dives) → Overlay install.

---

## 💡 What You Get

### ⚡ Tasks run at once, not in a queue

Upstream **explicitly forbids** dispatching implementers in parallel — 10 tasks means 10 turns in line. Lite builds the dependency graph from Produces / Consumes and layers it: **same layer runs together, only cross-layer waits** (hard cap 20).

> **What this means for you:** waiting scales with the **number of layers**, not the number of tasks. Eight independent files, one round.

### 👀 One thorough review, no back-and-forth

Upstream dispatches a reviewer per task and loops fixes up to 5 rounds, escalating to a stronger model on rounds 4–5. Lite has self-review only at task level, then **one overall review** at the end → every finding handed to a single implementer and **fixed in one pass** → each disposition verified (fixed / overruled / deferred).

> **What this means for you:** review cost drops from "tasks × rounds" to "1 round + 1 verification pass." And review is **routed by deliverable** — pure doc/skill tasks skip code review, because error handling and type safety are meaningless checks for Markdown and only produce noise.

### 💾 Progress survives, TDD is not skipped

Progress is written into the **git-tracked plan file's** checkboxes in real time (upstream's ledger lives in a scratch dir that `git clean -fdx` destroys). TDD skill loading is **enforced** (upstream: "if the task says to").

> **What this means for you:** session crashed, context compacted — reopen and resume from the first unchecked task. Implementers actually walk Red → Green → Refactor, not just claim they did.

---

## 🔄 How It Works

**Triage before any work starts** — three paths of different weight, because not every request needs the full process:

| Path | When | What you do | Output |
|------|------|-------------|--------|
| **Spike** | "Can we…", "rough is fine" | Approve the probe plan | A conclusion (no doc, no code kept) |
| **Bounded** | Changing an existing workflow in this repo (a flag, a small endpoint, a single-file fix) | Approve a short design in chat | TDD straight into implementation → review routed by deliverable |
| **Architectural** | New project, new subsystem, changing an interface others depend on | Approve design → approve plan → pick execution | Written spec + plan → layered execution |

**All three paths present first and stop for your approval before acting.** The classification is said out loud, and you can overrule it on the spot.

```mermaid
flowchart TD
    R["Request"] --> B{"Triage before starting<br/>(say it out loud)"}
    B -->|"Feasibility question"| SP["Spike: question + probe plan<br/>🛑 approve → report a conclusion"]
    B -->|"Small change to existing workflow"| BD["Bounded: short design in chat<br/>🛑 approve → TDD implementation"]
    B -->|"New project / new subsystem"| AR["Architectural<br/>🛑 approve design → write spec"]
    AR --> WP["writing-plans<br/>the plan is an acceptance contract,<br/>not a code clone"]
    WP --> G1["🛑 approve plan + pick execution"]
    G1 -->|"Needs context isolation / long plan"| SDD["Subagent per task<br/>layered parallel"]
    G1 -->|"Few tasks, detailed plan, cheapest"| NAT["This session implements<br/>every task (cheapest)"]
    SDD --> GATE{"Review gate"}
    NAT --> GATE
    GATE --> FIN["Branch wrap-up"]
```

```mermaid
flowchart LR
    GATE{"Review gate"} --> SR["spec-review<br/>requirement side: always"]
    GATE --> CD{"Deliverable has<br/>executable code?"}
    CD -->|"Yes"| CR["code-review<br/>code portion only"]
    CD -->|"No (pure docs / skills)"| FIX
    SR --> FIX["Both sides' findings in one list<br/>fixed in one pass → verified item by item"]
    CR --> FIX
    FIX -->|"verification passes"| FIN2["Branch wrap-up"]
    FIX -.->|"only defects introduced by<br/>this fix can open round 2 (max 2)"| FIX
```

**The plan is an acceptance contract, not a code clone.** It carries only what the implementer cannot decide alone — interface signatures, test assertions, acceptance criteria. Function bodies are written by the implementer through TDD. There is no copy-paste shortcut.

**Choosing between the two execution modes:** whether you need **context isolation** (a fresh subagent per task, carrying none of the earlier tasks' baggage) × how long the plan is × task count. With ≤3–4 tasks or a short plan, implementing in this session is cheaper — few dispatches means the startup overhead you save outweighs the isolation you gain. Both share one precondition: tasks mostly independent.

---

## 📋 Differences vs Official

The baseline is **upstream v7.0.2** (2026-11-03), not the fork point. Every row measured.

| # | Official v7.0.2 | Lite |
|:--:|-----------------|------|
| ⚡ | Parallel implementer dispatch **explicitly forbidden** | Same-layer parallel, cross-layer serial (hard cap 20) |
| 👀 | A reviewer per task + up to 5 fix rounds (stronger model on rounds 4–5) | Task-level self-review only; **one overall round** at the end + item-by-item verification |
| 🚦 | Both review sides run regardless of deliverable | **Routed by deliverable**: requirement side always, code side only when there is executable code |
| 🧪 | TDD conditional — only if the task says to | TDD skill loading **enforced**, Red → Green → Refactor |
| 💾 | Progress in a scratch dir; `git clean -fdx` destroys it | Written into the **git-tracked plan file**, the single persistent source of truth |
| 🔧 | Fixes reuse the same implementer (rounds 1–3) | A **new implementer** + original task context + the finding list, fixed in one pass |
| 🏗️ | Review checklist stops at the architecture level | Adds **file-level** checks: file responsibility / testability / structure compliance / bloat |
| 🎨 | Browser tab for mockups, requires running a node service | ASCII sketches in conversation → Mermaid formal diagrams + contract class diagrams, **zero scripts** |
| 🈶 | English | Simplified Chinese (the comparison layer stays verbatim English so upstream updates apply directly) |

> Five things upstream later arrived at independently (contract-first plans, interface blocks, three-tier triage, and more) are no longer counted as Lite advantages — the honest list is the first item under [Deep dives](#-deep-dives).

---

## 🎯 Who It Is For

**Good fit:**

- You work in Chinese and want the guidance and output in Chinese
- Your tasks decompose into mostly independent units — the precondition for layered parallelism, and where the biggest win comes from
- You find upstream's process heavy: a review round per task, fixes going back and forth
- You want plans to be acceptance contracts, with implementers doing real TDD instead of copying code

**Not a fit (honestly):**

- **You need upstream's verbatim English** → use upstream. Lite's rewritten layer is Chinese
- **You want visual mockups in a browser** → Lite removed the Visual Companion (that's what buys zero scripts) and uses ASCII + Mermaid instead. Want that interface, use upstream
- **Your tasks are tightly coupled and won't decompose** → neither execution mode applies; Lite can't help. Do it by hand or re-split the design
- **You don't want to uninstall the official plugin** → use the overlay install ([Deep dives](#-deep-dives), last item): official base + Lite skills on top

---

## 📚 Deep Dives

<details>
<summary><b>📋 Five things upstream caught up on (no longer differences)</b></summary>

Several things Lite did first, upstream later reached independently. Continuing to count them as "Lite advantages" would be inaccurate.

| Mechanism | Upstream since | Note |
|-----------|---------------|------|
| Plans record decisions, not code transcripts | v6.4.2 | Lite built this at fork time. **Lite is stricter** — upstream still permits signatures + algorithm bodies; a Lite step carries only test descriptions and acceptance criteria |
| Interfaces / Produces / Consumes blocks | already in v7.0.2 | Both have them. **Lite uses them to layer automatically**; upstream has the blocks but forbids parallelism |
| Three-tier effort triage | v7.0.0 | Lite built it before the fork; upstream reached the same place six months later |
| One self-review round + both orphan reviewer templates deleted | v6.4.2 / v7.0.0 | Same direction. Lite arrived independently on 2026-09-30; both templates deleted |
| Proportion self-review · "exactly one reasonable implementation" step criterion | v7.0.2 | **Lite adopted these from upstream** (2026-12-07) — tracking runs both ways |

</details>

<details>
<summary><b>⚖️ The trade-off criteria: earlier wins on conflict</b></summary>

**Remove unnecessary process → reduce tokens → high-quality delivery → least code / reuse first → avoid over-engineering → fewer human confirmations**

Criterion 6 breaks ties and forces every change to measure "how many replies does this cost the user"; **quality ranks above it** — human time costs more than tokens, but not more than delivery quality. Full criteria and the reasoning for each: [`UPSTREAM.md`](UPSTREAM.md#判据) (the authoritative source).

Every deletion traces back to a criterion and is recorded in the ledger. **Every adoption and rejection records its reason** — otherwise the next sync re-litigates the same question.

</details>

<details>
<summary><b>🧪 Subtraction and mechanical guards (for contributors)</b></summary>

| Item | Number |
|------|--------|
| Skills | **13** (upstream 15) |
| Largest skill file | **14,953 bytes** — Claude Code truncates re-attached skills at 20,000 after compaction; anything past that is lost for the whole session |
| Confirmations, full Architectural run | **4** (measured; Lite's own older section-by-section approval took 8–10. **This is Lite before vs after** — upstream v7.0.2 also approves the design in one go, so it is not a difference vs upstream) |
| Helper scripts | **0** — context blocking by rules (pointer dispatch + subagents run git diff themselves) |
| Mechanical assertions | `bash tests/smoke.sh`, **7 categories** |

**Changing this repo?** The only verification command is `bash tests/smoke.sh` (pure file assertions, zero dependencies, exit 1 on failure). There is no `npm test` here — this is a skills repository: no build, no runtime code.

**smoke guards what a human reader cannot see**: valid frontmatter / file references exist / skill references resolve / language layering / test scenarios out of `skills/` / **cross-file control-flow consistency** / **version string consistent in seven places**. The last two come from real failures — a review-gate ordering contradiction once let code review be skipped entirely in silence (the two rules were never read together, so no human would catch it), and a release once missed a version sync. Every assertion is **negative-verified**: first confirm it catches the old text. An assertion that cannot fail is not an assertion.

Other cost ceilings held by rules: a **hard parallelism cap of 20** (a deterministic limit beats prose persuasion) and the **`FIX_BASE..HEAD` scoped diff** (post-fix verification looks only at that window, never re-reviewing the whole branch).

**Skill inventory:** `using-superpowers` (the session-injected bootstrap), `brainstorming` (Architectural design), `writing-plans` (contracts + DAG layering), `subagent-driven-development` (layered parallelism + routed gates), `executing-plans` (inline execution, zero scripts), `requesting-code-review` (Chinese + file-level checkpoints) are the rewritten layer; `test-driven-development` is a Chinese rewrite; the remaining 6 stay as upstream English so upstream updates apply directly. **The skills themselves are the authoritative source for workflow rules**; this README only points at them.

</details>

<details>
<summary><b>🔧 Overlay install (official base + Lite skills)</b></summary>

For when you want to keep the official plugin as the base.

```bash
# Clone the Lite repository
git clone https://github.com/Geek-Bob/SuperpowersLite.git

# Register the official plugin (for non-skill files: hooks, config, etc.)
# Built-in official marketplace:
claude plugin install superpowers@claude-plugins-official
# Or the author's own marketplace:
claude plugin marketplace add obra/superpowers-marketplace
claude plugin install superpowers@superpowers-marketplace

# Overwrite official skills with Lite skills (the version dir is chosen by the
# plugin manager — never hard-code it)
# The path below matches the built-in official marketplace; with the author's
# marketplace, replace claude-plugins-official with superpowers-marketplace
SP="$HOME/.claude/plugins/cache/claude-plugins-official/superpowers"
VER=$(ls -1 "$SP" | sort -V | tail -1)
[ -n "$VER" ] || { echo "error: $SP missing or empty"; exit 1; }

# Delete-before-copy: cp -r only overwrites same-name files and never removes
# extras — every official file Lite deleted (incl. visual-companion and its
# server.cjs) would otherwise survive the overlay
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

# Verify: the bootstrap carries the triage (Spike), executing-plans is
# present, and no Lite-deleted official file survived
grep -q "Spike" "$SP/$VER/skills/using-superpowers/SKILL.md" \
  && grep -q "7.0.2-l4" "$SP/$VER/skills/using-superpowers/SKILL.md" \
  && ls "$SP/$VER/skills/executing-plans/SKILL.md" \
  && [ ! -e "$SP/$VER/skills/writing-skills" ] \
  && [ ! -e "$SP/$VER/skills/brainstorming/scripts" ] \
  && echo "install verified"
```

> ⚠️ **Re-run the overlay after every official plugin upgrade.** An upgrade lands in a new version dir and silently reverts to the official original (English, no triage) with no error whatsoever.

</details>

---

## ⚠️ Notes

> 🟡 **Spec & Plan phases require your review** — read carefully before confirming

> 🟢 **Execution is fully automatic** — no pauses between tasks

> 🔴 **If unsure about any task result** — interrupt anytime, and it will stop for inspection

---

## 📜 License

Modified from [Superpowers](https://github.com/obra/superpowers). Licensed under the original project's [MIT](LICENSE) license. Full upstream ruling ledger: [`UPSTREAM.md`](UPSTREAM.md).

---

<div align="center">

[⬆ Back to top](#-superpowers-lite) · [🇨🇳 中文](README.md)

</div>