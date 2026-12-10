<div align="center">

# ⚡ Superpowers Lite

> **DAG Layered Parallelism · Routed Review Gates · Enforced TDD · Criteria-Driven Subtraction**

[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Based on](https://img.shields.io/badge/based%20on-Superpowers%20v5.1.0%20%E2%86%92%20v7.0.2-8A2BE2?style=flat-square)](https://github.com/obra/superpowers)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)](https://github.com/Geek-Bob/SuperpowersLite/pulls)

<br>

[🇨🇳 **中文**](./README.md)

</div>

---

> 🎯 A lightweight, deeply customized fork of Superpowers that **tracks upstream continuously**. Not a "trimmed-down edition" — an engineering workflow with **explicit trade-off criteria**: parallelize what can run in parallel, cut what earns its cut, and keep every check that prevents a real loss.

---

## 📖 Table of Contents

- [💡 Why Lite](#-why-lite)
- [🚀 Quick Start](#-quick-start)
- [🔄 Workflow](#-workflow-three-tier-triage)
- [📋 Differences vs Official](#-differences-vs-official)
- [🧪 Subtraction and Mechanical Guards](#-subtraction-and-mechanical-guards)
- [📂 Skill Inventory](#-skill-inventory)
- [🔧 Alternative: Overlay Install](#-alternative-overlay-install)
- [📜 License](#-license)

---

## 💡 Why Lite

Four keywords: **Layered Parallelism · Routed Review Gates · Enforced TDD · Criteria-Driven Subtraction**.

- **DAG layered parallelism** — Produces / Consumes build the dependency graph automatically; same-layer tasks run in parallel, cross-layer serial. Upstream explicitly forbids dispatching implementers in parallel
- **Routed review gates** — spec-review always runs; code-review only when the deliverable contains executable code. One thorough review round, all findings fixed in one pass, each disposition verified
- **Enforced TDD + persistent progress** — implementers actually walk Red → Green → Refactor; progress is written into the git-tracked plan file in real time, so it survives the session
- **Criteria-driven subtraction** — every deletion traces back to a criterion and is recorded in [`UPSTREAM.md`](UPSTREAM.md). What gets cut are training-wheels steps, not quality gates

### ⚖️ The criteria: earlier wins on conflict

**Remove unnecessary process → reduce tokens → high-quality delivery → least code / reuse first → avoid over-engineering → fewer human confirmations**

Criterion 6 breaks ties and forces every change to measure "how many replies does this cost the user"; **quality ranks above it** — human time costs more than tokens, but not more than delivery quality. Full criteria and the reasoning for each: [`UPSTREAM.md`](UPSTREAM.md#判据) (the authoritative source).

---

## 🚀 Quick Start

**Uninstall the official superpowers first** (same plugin name — mutually exclusive):

```bash
claude plugin uninstall superpowers
```

**Two-step install:**

```bash
claude plugin marketplace add https://github.com/Geek-Bob/SuperpowersLite.git
claude plugin install superpowers@superpowerslite
```

Works out of the box: 13 skills + a Chinese bootstrap injected into every session (SessionStart hook). Upgrade with `claude plugin update superpowers`.

**Verify it worked:** `claude plugin list` shows `superpowers@superpowerslite` (enabled); a new session opens with the Chinese superpowers bootstrap; when you describe a request, Claude announces its triage (Spike / Bounded / Architectural) before starting.

> The marketplace address must be the full HTTPS URL — the `Geek-Bob/SuperpowersLite` shorthand goes through SSH clone and fails on machines without a configured host key. To keep the official plugin as the base, see the [overlay alternative](#-alternative-overlay-install) at the end.

**Changing this repo?** The only verification command is `bash tests/smoke.sh` (pure file assertions, zero dependencies, exit 1 on failure). There is no `npm test` here — this is a skills repository: no build, no runtime code.

---

## 🔄 Workflow: Three-Tier Triage

Every request is **triaged before any work starts** (the triage rules live in the session-injected `using-superpowers`; the light paths need not load `brainstorming` itself) into one of three fixed paths: **Spike** / **Bounded** / **Architectural**. You must say the classification out loud, go heavier when in doubt, and only ever escalate — never downgrade — if hidden complexity surfaces.

| Path | When | Output | Ends at |
|------|------|--------|---------|
| **Spike** | A feasibility question ("can we…", "rough is fine") — the output is an **answer**, not code worth keeping | Question + 2-3 sentence probe plan | A conclusion (no doc, no code worth keeping) |
| **Bounded** | A small change to an **existing workflow** in this repo (a flag, a small endpoint, a single-file fix) | A short design in chat | TDD straight into implementation → review routed by deliverable |
| **Architectural** | New project, new subsystem, assembling a refactor, changing an interface others depend on | Written spec + plan | writing-plans → execution (either of two) |

> 🎚️ **Gates are stage-scoped:** approval at the conversation level only authorizes writing the spec; approval of the written spec is what unlocks writing-plans. Each reply approves only the stage currently on the table. **All three paths present first and stop for approval before acting** — presenting a design and immediately starting work is one action, which means the gate was skipped.

```mermaid
flowchart TD
    R["Request"] --> B{"Triage before starting<br/>(say it out loud)"}
    B -->|"Feasibility question"| SP["Spike: question + probe plan<br/>🛑 approve → report a conclusion<br/>no doc, no code kept"]
    B -->|"Small change to existing workflow"| BD["Bounded: short design in chat<br/>🛑 approve → TDD implementation<br/>→ review routed by deliverable"]
    B -->|"New project / new subsystem /<br/>interface others depend on"| AR["Architectural: load brainstorming<br/>🛑 approve design → write spec"]
    AR --> WP["writing-plans<br/>contract-first + DAG layering"]
    WP --> G1["🛑 approve plan + pick execution"]
    G1 -->|"Needs context isolation / long plan"| SDD["SDD: subagent per task<br/>layered parallel execution"]
    G1 -->|"Few tasks, detailed plan, cheapest"| NAT["Native inline: this session<br/>implements every task"]
    SDD --> GATE{"Review gate"}
    NAT --> GATE
    GATE --> FIN["finishing: branch wrap-up"]
```

```mermaid
flowchart LR
    GATE{"Review gate"} --> SR["Overall spec-review<br/>(requirement side: always)"]
    GATE --> CD{"Deliverable has<br/>executable code?"}
    CD -->|"Yes"| CR["Overall code-review<br/>(code portion only)"]
    CD -->|"No (pure docs / skills)"| FIX
    SR --> FIX["Both sides' findings in one list<br/>ONE fix: fix them all<br/>→ verify each disposition"]
    CR --> FIX
    FIX -->|"verification passes"| FIN2["finishing: branch wrap-up"]
    FIX -.->|"only defects introduced by<br/>this fix can open round 2 (max 2)"| FIX
```

**The dividing line between the two execution paths:** whether you need **context isolation** (a fresh subagent per task, carrying none of the earlier tasks' context) × how long the plan is × task count × what a shipped mistake would cost. With ≤3–4 tasks or a short plan, inline wins — few dispatches means the startup overhead you save outweighs the isolation you gain. Both share the same precondition (tasks mostly independent); tightly coupled tasks suit neither.

Task-level details (per-task flow, progress persistence, forbidden actions) live in the corresponding skill files under `skills/` — **the skills themselves are the authoritative source for workflow rules**; this README only points at them.

---

## 📋 Differences vs Official

The baseline is **upstream v7.0.2** (2026-11-03), not the fork point. Every row measured; rulings and reasons in [`UPSTREAM.md`](UPSTREAM.md).

### Differences that still hold

| # | Official v7.0.2 | Lite |
|:--:|-----------------|------|
| ⚡ | **Parallelism forbidden**: "Never dispatch multiple implementation subagents in parallel" | DAG layering: same-layer parallel, cross-layer serial (hard cap 20) |
| 👀 | A task-reviewer per task + a 5-round fix loop (rounds 4–5 also escalate the model) | Task level has self-review only; **one overall review round** at the end + per-item disposition verification |
| 🚦 | Both review sides run regardless of deliverable | **Routed by deliverable**: spec-review always, code-review only when there is executable code |
| 🧪 | TDD conditional — "following TDD **if task says to**" | TDD skill loading enforced, Red → Green → Refactor |
| 💾 | Ledger in the plan workspace (scratch; `git clean -fdx` destroys it) | Edit the **plan file's checkboxes**, git-tracked, the single persistent source of truth |
| 🔧 | Fix-loop rounds 1–3 **resume the same implementer** | A **new implementer** + original task context + the finding list, ONE fix for all of them |
| 🏗️ | Review checklist stops at the Architecture section | Adds **file-level** checks: file responsibility / testability / structure compliance / bloat |
| 🎨 | Visual Companion: a browser tab for mockups, requires running `server.cjs` (per-session key since upstream 6.0.0) | ASCII sketches in conversation → Mermaid formal diagrams + classDiagram contracts, **zero scripts** — the cost is losing the browser visual interface |
| 🈶 | English | Simplified Chinese for the rewritten layer; the comparison layer stays verbatim English so upstream updates apply directly |

### Where upstream caught up — no longer differences

An honest disclosure: several things Lite did first, upstream later arrived at independently. Continuing to count them as "Lite advantages" would be inaccurate.

| Mechanism | Upstream since | Note |
|-----------|---------------|------|
| Plans record decisions, not code transcripts | v6.4.2 | Lite built this at fork time. **Lite is stricter** — upstream still permits signatures + algorithm bodies; a Lite step carries only test descriptions and acceptance criteria |
| Interfaces / Produces / Consumes blocks | already in v7.0.2 | Both have them. **Lite uses them to layer automatically**; upstream has the blocks but forbids parallelism |
| Three-tier effort triage | v7.0.0 | Lite built it before the fork; upstream reached the same place six months later |
| One self-review round + both orphan reviewer templates deleted | v6.4.2 / v7.0.0 | Same direction. Lite arrived independently on 2026-09-30; both templates deleted |
| Proportion self-review · "exactly one reasonable implementation" step criterion | v7.0.2 | **Lite adopted these from upstream** (2026-12-07) — tracking runs both ways |

---

## 🧪 Subtraction and Mechanical Guards

Subtraction here is measured, not a matter of feeling tidier:

| Item | Number |
|------|--------|
| Skills | **13** (upstream 15) |
| Largest skill file | **14,953 bytes** — Claude Code truncates re-attached skills at 20,000 after compaction; anything past that is lost for the whole session |
| User confirmations, full Architectural run | **4** (measured; was 8–10) |
| Helper scripts | **0** — context blocking by rules (pointer dispatch + subagents run git diff themselves), no script-borne defects |
| Mechanical assertions | `bash tests/smoke.sh`, **7 categories** |

**smoke guards what a human reader cannot see**: valid frontmatter / file references exist / skill references resolve / language layering / test scenarios out of `skills/` / **cross-file control-flow consistency** / **version string consistent in seven places**. The last two come from real failures — a review-gate ordering contradiction once let code-review be skipped entirely in silence (the two rules were never read together, so no human would catch it), and a release once missed a version sync. Every assertion is **negative-verified**: first confirm it catches the old text. An assertion that cannot fail is not an assertion.

Other cost ceilings held by rules: a **hard parallelism cap of 20** (a deterministic limit beats prose persuasion) and the **`FIX_BASE..HEAD` scoped diff** (post-fix verification looks only at that window, never re-reviewing the whole branch).

---

## 📂 Skill Inventory

| Skill | Change |
|-------|--------|
| `using-superpowers` | 🔴 The session-injected bootstrap: three-tier triage + gates + skill priority |
| `brainstorming` | 🔴 Architectural design stage: intent reflection + diagram-driven + contracts & interfaces + self-review |
| `writing-plans` | 🔴 Full rewrite: task decomposition + Produces/Consumes + DAG layering + Rulings |
| `subagent-driven-development` | 🔴 Routed review gates + pointer dispatch + layered parallel execution |
| `executing-plans` | 🆕 Native inline execution (zero scripts, cheapest) |
| `requesting-code-review` | 🔵 Chinese + added file-level checkpoints |

The other 7 skills come from upstream: `test-driven-development` is a Chinese rewrite; the remaining 6 (`verification-before-completion`, `systematic-debugging`, `dispatching-parallel-agents`, `receiving-code-review`, `using-git-worktrees`, `finishing-a-development-branch`) stay as upstream English — every change is local, so upstream updates apply directly (per-file diff counts in the [`UPSTREAM.md`](UPSTREAM.md) baseline table).

**Every adoption and rejection is recorded in [`UPSTREAM.md`](UPSTREAM.md), with the reason mattering more than the verdict** — otherwise the next sync re-litigates the same question.

---

## 🔧 Alternative: Overlay Install

For when you want to keep the official plugin as the base (official base + Lite skill overlay).

<details>
<summary><b>Click to expand the full procedure</b></summary>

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

> 🟢 **Execution is fully automatic** — the Controller won't pause between tasks

> 🔴 **If unsure about any task result** — interrupt anytime, the Controller will stop for inspection

---

## 📜 License

Modified from [Superpowers](https://github.com/obra/superpowers). Licensed under the original project's [MIT](LICENSE) license.

---

<div align="center">

<br>

[⬆ Back to top](#-superpowers-lite) · [🇨🇳 中文](README.md)

<br>

</div>