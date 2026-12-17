<div align="center">

# ⚡ Superpowers Lite

**When you hand Claude a plan, you have probably hit three things: tasks queue up one after another, every task gets reviewed, and fixes go back and forth.**

**Lite turns them into: independent tasks run at once, one review at the end, every finding fixed in one pass.**

[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square)](LICENSE)
[![Based on](https://img.shields.io/badge/based%20on-Superpowers%20v7.0.2-8A2BE2?style=flat-square)](https://github.com/obra/superpowers)

[🇨🇳 中文](./README.md) · [🚀 Install](#-install) · [🔄 How it works](#-how-it-works) · [📋 vs Official](#-vs-official) · [🎯 Who it's for](#-who-its-for)

</div>

---

## 🚀 Install

```bash
# Run this first if you already have the official superpowers (same plugin name, mutually exclusive)
claude plugin uninstall superpowers

claude plugin marketplace add https://github.com/Geek-Bob/SuperpowersLite.git
claude plugin install superpowers@superpowerslite
```

Works out of the box: 13 skills plus a Chinese bootstrap injected into every session, no configuration. Upgrade with `claude plugin update superpowers`.

**How to confirm it worked:**

- `claude plugin list` shows `superpowers@superpowerslite` (enabled)
- A new session opens with the Chinese bootstrap
- When you describe a request, it announces which path it is taking (Spike / Bounded / Architectural) before doing anything

> Use the full HTTPS URL for the marketplace — the `Geek-Bob/SuperpowersLite` shorthand goes through SSH and fails on machines without a configured host key.
>
> Don't want to uninstall the official plugin? Use the overlay install (third item under [Deep dives](#-deep-dives)).

---

## 🔄 How It Works

### A real walkthrough

**You say:** "Add PDF export to this project."

**It says:** "This looks Bounded — there's an existing export feature to build on. I'll give you a short design first; I'll start once you nod."

1. Short design → **you nod**
2. TDD implementation (tests first, then the implementation)
3. One review round when it's done; findings are bundled and fixed in one pass, then each one is checked to confirm it actually got fixed
4. Wrap up

**A different request takes a different path:**

- "Can we…", "rough is fine" → **Spike**: an answer only, no doc, no code kept
- A new subsystem, or changing an interface others depend on → **Architectural**: requirements brainstorm → blueprint (complex new products only) → spec → design → implementation plan; **each document is approved before the next**

All three paths **present first and stop for your approval** before acting. It says the classification out loud, so you can overrule it on the spot.

```mermaid
flowchart TD
    R["Request"] --> B{"Triage first<br/>(say it out loud)"}
    B -->|"Feasibility question"| SP["Spike<br/>🛑 approve probe → report a conclusion"]
    B -->|"Change an existing workflow"| BD["Bounded<br/>🛑 approve short design → TDD"]
    B -->|"New project / new subsystem"| AR["Architectural<br/>brainstorm → blueprint (complex products) → spec → design<br/>🛑 approve each doc before the next"]
    AR --> WP["Write the implementation plan<br/>acceptance contract only, no code"]
    WP --> G1["🛑 approve plan + pick execution"]
    G1 -->|"Needs context isolation / long plan"| SDD["Subagent per task<br/>same-layer parallel"]
    G1 -->|"Few tasks, detailed plan"| NAT["This session implements<br/>(cheapest)"]
    SDD --> GATE{"Review"}
    NAT --> GATE
    GATE --> FIN["Wrap up"]
```

### Three differences you will notice

**⚡ Tasks run at once.** Independent tasks are dispatched together, so what you wait on is the number of layers, not the number of tasks. Upstream forbids dispatching implementers in parallel — 10 tasks means 10 turns in line.

**👀 One review, not one per task.** Everything is reviewed once after all tasks finish; findings are bundled and fixed in one pass, then verified item by item. Pure doc/skill tasks skip code review — error handling and type safety are meaningless checks for Markdown and only produce noise.

**💾 It picks up where it left off.** Progress is ticked in the plan file as it goes, so if the session crashes or the context compacts, reopening resumes from the first unchecked task. Tests come before the implementation, not as a claim that they did.

---

## 📋 vs Official

Measured against **upstream v7.0.2** (2026-11-03), not the fork point. Every row verified.

| # | Official v7.0.2 | Lite |
|:--:|-----------------|------|
| ⚡ | Parallel implementer dispatch is forbidden | Same-layer parallel, cross-layer serial (hard cap 20) |
| 👀 | A reviewer per task + up to 5 fix rounds (a stronger model on rounds 4–5); both review sides run regardless of deliverable | Task-level self-review only; one overall round at the end + item-by-item verification; code side only when the deliverable has executable code |
| 🧪 | TDD only if the plan says so | TDD skill loading enforced, Red → Green → Refactor |
| 💾 | Progress lives in a temp dir; `git clean -fdx` wipes it | Ticked in the git-tracked plan file, the single persistent source of truth |
| 🔧 | Fixes reuse the same implementer (rounds 1–3) | A new implementer + original task context + the finding list, fixed in one pass |
| 🏗️ | Review checklist stops at the architecture level | Adds file-level checks: file responsibility / testability / structure compliance / bloat |
| 🎨 | English; a browser tab for mockups, which needs a node service running | Simplified Chinese (the comparison layer stays verbatim English so upstream updates apply); ASCII sketches + Mermaid + contract class diagrams, zero scripts |

The full 9-row table and the places where upstream caught up: see [Deep dives](#-deep-dives).

---

## 🎯 Who It's For

**Good fit:**

- You work in Chinese and want the guidance and the output in Chinese
- Your tasks decompose into mostly independent units — the precondition for parallelism, and where the biggest win comes from
- You find a review round per task, with fixes going back and forth, tedious
- You want plans to be acceptance contracts and implementers doing real TDD, not copying code off the plan

**Not a fit:**

- **You need upstream's verbatim English** → use upstream. Lite's rewritten layer is Chinese
- **You want visual mockups in a browser** → Lite removed that interface and uses ASCII + Mermaid instead
- **Your tasks are tightly coupled and won't decompose** → neither execution mode applies; do it by hand or re-split the design
- **You don't want to uninstall the official plugin** → use the overlay install (third item under [Deep dives](#-deep-dives))

---

## 📚 Deep Dives

<details>
<summary><b>⚖️ The trade-off criteria: earlier wins on conflict</b></summary>

**Remove unnecessary process → reduce tokens → high-quality delivery → least code / reuse first → avoid over-engineering → fewer human confirmations**

Criterion 6 breaks ties and forces every change to measure how many replies it costs the user; **quality ranks above it** — human time costs more than tokens, but not more than delivery quality. Full criteria and the reasoning for each: [`UPSTREAM.md`](UPSTREAM.md#判据) (the authoritative source).

Every adoption and rejection of an upstream difference records its reason — otherwise the next sync re-litigates the same question. Lite's own optimization rulings are not recorded in the ledger; the process detail lives in git history.

</details>

<details>
<summary><b>🧪 Subtraction and mechanical guards (for contributors)</b></summary>

| Item | Number |
|------|--------|
| Skills | **13** (upstream 15) |
| Largest skill file | **14,764 bytes** — Lite's own red line is 16 KB (16,000 bytes); Claude Code truncates re-attached skills at 20,000 after compaction, so the red line keeps a 20% margin |
| Replies you send, full Architectural run | **4–5** (one approval each for spec / design / plan; a complex new product adds the blueprint approval and method choice. Lite's own older section-by-section approval took 8–10. **This is Lite before vs after** — upstream v7.0.2 also approves the design in one go, so it is not a difference vs upstream) |
| Helper scripts | **0** — context blocking by rules (pointer dispatch + subagents run git diff themselves) |
| Mechanical assertions | `bash tests/smoke.sh`, **8 categories, 93 assertions** |

**Changing this repo?** The only verification command is `bash tests/smoke.sh` (pure file assertions, zero dependencies, exit 1 on failure). There is no `npm test` here — this is a skills repository: no build, no runtime code.

Before a release, check every factual statement in `CLAUDE.md` and both READMEs (version lines, byte counts, skill inventory and responsibilities, difference table, ledger policy) — rule: hard constraint 4 in `CLAUDE.md`.

**smoke guards what a human reader cannot see**: valid frontmatter / file references exist / skill references resolve / language layering / test scenarios out of `skills/` / **cross-file control-flow consistency** (contradictions / layer responsibility / pollution) / **version string consistent in seven places** / **no skill file over 16 KB**. Cross-file consistency and the version string come from real failures — a review-gate ordering contradiction once let code review be skipped entirely in silence (the two rules were never read together, so no human would catch it), and a release once missed a version sync. 16 KB is Lite's own red line: the platform truncates at 20,000, so it keeps a 20% margin. Every assertion is **negative-verified**: first confirm it catches the old text. An assertion that cannot fail is not an assertion.

Other cost ceilings held by rules: a **hard parallelism cap of 20** (a deterministic limit beats prose persuasion) and the **`FIX_BASE..HEAD` scoped diff** (post-fix verification looks only at that window, never re-reviewing the whole branch).

**Skill inventory:** `using-superpowers` (the session-injected bootstrap), `brainstorming` (Architectural design), `writing-plans` (contracts + layering), `subagent-driven-development` (layered parallelism + routed gates), `executing-plans` (inline execution, zero scripts), `requesting-code-review` (Chinese + file-level checkpoints) are the rewritten layer; `test-driven-development` is a Chinese rewrite; the remaining 6 stay as upstream English so upstream updates apply directly. **The skills themselves are the authoritative source for workflow rules**; this README only points at them.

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
  && grep -q "7.0.2-l7" "$SP/$VER/skills/using-superpowers/SKILL.md" \
  && ls "$SP/$VER/skills/executing-plans/SKILL.md" \
  && [ ! -e "$SP/$VER/skills/writing-skills" ] \
  && [ ! -e "$SP/$VER/skills/brainstorming/scripts" ] \
  && echo "install verified"
```

> ⚠️ **Re-run the overlay after every official plugin upgrade.** An upgrade lands in a new version dir and silently reverts to the official original (English, no triage) with no error whatsoever.

</details>

<details>
<summary><b>📋 Full 9-row difference table + five things upstream caught up on</b></summary>

**Full difference table:**

| # | Official v7.0.2 | Lite |
|:--:|-----------------|------|
| ⚡ | Parallel implementer dispatch is forbidden | Same-layer parallel, cross-layer serial (hard cap 20) |
| 👀 | A reviewer per task + up to 5 fix rounds (a stronger model on rounds 4–5) | Task-level self-review only; one overall round at the end + item-by-item verification |
| 🚦 | Both review sides run regardless of deliverable | Routed by deliverable: requirement side always, code side only when there is executable code |
| 🧪 | TDD only if the plan says so | TDD skill loading enforced, Red → Green → Refactor |
| 💾 | Progress lives in a temp dir; `git clean -fdx` wipes it | Ticked in the git-tracked plan file, the single persistent source of truth |
| 🔧 | Fixes reuse the same implementer (rounds 1–3) | A new implementer + original task context + the finding list, fixed in one pass |
| 🏗️ | Review checklist stops at the architecture level | Adds file-level checks: file responsibility / testability / structure compliance / bloat |
| 🎨 | A browser tab for mockups, which needs a node service running | ASCII sketches + Mermaid + contract class diagrams, zero scripts |
| 🈶 | English | Simplified Chinese (the comparison layer stays verbatim English so upstream updates apply) |

**Five things upstream caught up on — no longer Lite advantages.** Lite did them first; upstream later reached the same place independently. Continuing to count them as advantages would be inaccurate.

| Mechanism | Upstream since | Note |
|-----------|---------------|------|
| Plans record decisions, not code transcripts | v6.4.2 | Lite built this at fork time. **Lite is stricter** — upstream steps still permit signatures + algorithm bodies; a Lite task has no steps: contract signatures live in Produces, acceptance criteria carry the deliverable state |
| Interfaces / Produces / Consumes blocks | already in v7.0.2 | Both have them. Lite uses them to layer automatically; upstream has the blocks but forbids parallelism |
| Three-tier effort triage | v7.0.0 | Lite built it before the fork; upstream reached the same place six months later |
| One self-review round + both orphan reviewer templates deleted | v6.4.2 / v7.0.0 | Same direction. Lite arrived independently on 2026-09-30; both templates deleted |
| Proportion self-review · "exactly one reasonable implementation" task criterion | v7.0.2 | **Lite adopted these from upstream** (2026-12-07) — tracking runs both ways |

</details>

---

## 📜 License

Modified from [Superpowers](https://github.com/obra/superpowers). Licensed under the original project's [MIT](LICENSE) license. Full upstream ruling ledger: [`UPSTREAM.md`](UPSTREAM.md).

---

<div align="center">

[⬆ Back to top](#-superpowers-lite) · [🇨🇳 中文](README.md)

</div>