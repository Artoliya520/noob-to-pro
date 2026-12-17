# noob-to-pro

[简体中文](./README.md) | **English**

**From "dumping a request on an AI and watching it fall apart" to shipping real engineering projects on your own (Noob to Pro).** The trick isn't a stronger model — it's engineering discipline: a strong model acts as a read-only planner (plan / review / decide), while cost-effective executors focus on writing code; global rules and sanitized project scaffolds pin conventions into files; multi-client skills sync in one command, and lessons learned plus handoff state keep accumulating.

> 👶 **First time building a full project with AI? Skip the directory and script docs below and go straight to the 👉 [10-minute copy-paste beginner guide (README-for-noob.md)](./README-for-noob.md) (ZH)**

## The Three Drawers

| Drawer | What's inside | When to use it |
|---|---|---|
| 🛠 **Tool engine** | `skills/` (upstream originals + overrides + custom), `profiles/` (role lists), `rules/` (global engineering rules), `scripts/` (sync & deploy scripts) | Pull the latest skills and deploy them by role to CodeBuddy / Trae / Antigravity. Zero coupling with the writing sections — want tools only? Take just these four directories |
| 📐 **Templates & retrospective** | `templates/project-scaffold/` (AGENTS / CONTEXT / handoff / ADR / ticket scaffolds), `prompts/` (web-Gemini planner prompt), `skills/custom/project-tech-review` (reverse code-review skill) | Starting a project: copy the scaffold. Finished one: use `project-tech-review` to truly understand the architecture, data flow, and technical details |
| 📚 **Field notes** | `docs/WORKFLOW_GUIDE.md` (battle-tested workflow handbook), `docs/SKILLS_CHEATSHEET.md` (skills cheat sheet), `share/` (one-folder-per-topic field notes & advanced patterns, with reusable `templates/` bundles, tagged with verification status) | Continuously updated AI practice notes: session splitting to avoid token blowups, multi-agent division of labor, handoff relays, pitfall records |

## Why This Repo Exists

You dump the whole request on an AI, and around line 300 it starts forgetting the conventions from line 30 — that's most people's daily life with AI coding. The usual traps: **context blowup** (one session stuffed with requirements, errors, and chit-chat), **rules told verbally** (gone the moment you switch windows), **planning mixed with execution** (the model quietly rewrites the architecture while coding), and **no handoff mechanism** (every new session starts from scratch).

The answer isn't "a stronger model" — it's **engineering discipline**: rules written into files, decisions frozen as ADRs, state persisted in handoff docs, skills deployed by role. Models are just workers; discipline is the backbone of the team.

## Core Architecture

```
┌──────────────────────────────────────────────────────────────┐
│  Read-only planner (Gemini / Antigravity + cv-planner skill) │
│  - plans / reviews / diagnoses / decides; never writes code  │
│  - outputs: specs, tickets, verdicts, next-round commands    │
└──────────────────────────┬───────────────────────────────────┘
                           │ standardized instructions (plain-text block,
                           │  🔒 skill name alone on the first line)
                           ▼
┌──────────────────────────────────────────────────────────────┐
│  Cost-effective executors (CodeBuddy / Trae / WorkBuddy)     │
│  - rules/agent_rule.txt (Karpathy-style global rules)        │
│  - Matt Pocock Skills (implement / tdd / code-review / ...)  │
│  - per-repo AGENTS.md + docs/agents/* (repo constitution)    │
└──────────────────────────┬───────────────────────────────────┘
                           │ each round ends: atomic commit + sync briefing
                           ▼
┌──────────────────────────────────────────────────────────────┐
│  State layer (seamless relay across windows / machines)      │
│  - docs/HANDOFF_LATEST.md (one snapshot, <=250 lines)        │
│  - docs/adr/ (frozen decisions; overturn only with new data) │
│  - GLOSSARY.md (terms) + CONTEXT.md (red lines + parameters) │
└──────────────────────────────────────────────────────────────┘
```

Role isolation is enforced by the `profiles/` lists: **executors never get `cv-planner` (the planner skill), and planners never get `implement` / `implement-spec` / `tdd` (code-writing skills)**. The deploy script aborts on any violation.

**Core pipeline in one line**: `/grill-with-docs` (read the repo + relentless interview; terms land in `GLOSSARY.md`, key decisions in `docs/adr/`) → `/to-spec` in the same window → `/to-tickets` → `/implement` (one ticket at a time) → `/handoff` (update the handoff, relay in a fresh window) → `project-tech-review` retrospective at the end. See the [skills cheat sheet](docs/SKILLS_CHEATSHEET.md) (ZH).

## Quick Start in Three Steps

### ① Import the global rules

Paste the full text of [`rules/agent_rule.en.txt`](./rules/agent_rule.en.txt) into each executor's "Global Rules / User Rules" settings (both CodeBuddy and Trae have one). Five Karpathy-style disciplines — think before coding, simplest implementation, surgical changes, goal-driven verification, code walkthroughs — apply to every project. (Prefer Chinese comments and a `代码导读` walkthrough? Use [`rules/agent_rule.txt`](./rules/agent_rule.txt) instead — ZH output.)

### ② Deploy skills in one command

```powershell
# 1. Copy the config template and fill in your local skill directories
Copy-Item local-targets.example.json local-targets.json
notepad local-targets.json   # paths support the %USERPROFILE% placeholder

# 2. Dry-run first to preview the plan (writes nothing)
.\scripts\deploy.ps1 -Profile all -DryRun

# 3. Deploy for real (full backup to %USERPROFILE%\skill-backups\ before writing)
.\scripts\deploy.ps1 -Profile execution   # upgrade CodeBuddy / Trae
.\scripts\deploy.ps1 -Profile planning    # upgrade Antigravity
```

No Antigravity? Paste `prompts/gemini-web-cv-planner.md` (ZH) into a web-Gemini Gem / saved instruction to get the same planner.

**Supported clients & default directories:**

| Client | Role | Default skills directory | Template default |
|---|---|---|---|
| CodeBuddy | execution | `%USERPROFILE%\.codebuddy\skills` | enabled |
| Trae CN | execution | `%USERPROFILE%\.trae-cn\skills` | enabled |
| Antigravity | planning | `%USERPROFILE%\.gemini\config\skills` | enabled |
| Claude Code | execution | `%USERPROFILE%\.claude\skills` | disabled (opt-in) |
| Codex CLI | execution | `%USERPROFILE%\.agents\skills` | disabled (opt-in) |
| DSH (DeepSeek Harness) | execution | `%USERPROFILE%\.dsh\skills` | disabled (experimental) |

- **Onboarding a new client**: flip its `enabled` to `true` in `local-targets.json`, then run `deploy.ps1`. Targets with `enabled: false` are reported as `SKIP (disabled)` — no directories created, no backups. Use `-Target` for precision, e.g. `.\scripts\deploy.ps1 -Target claude-code,codex`. Note: **`-Target` does not override `enabled: false`** — flip the target's `enabled` to `true` first.
- **DSH is experimental**: enable the `@deepseek-ai/dsh-skill`, `@deepseek-ai/dsh-skill-filesystem`, and `@deepseek-ai/dsh-tool-skill` plugins first; note DSH truncates skill descriptions at 500 characters by default, so overly long descriptions may lose trigger semantics.

> **Minimal pull on a work machine**: if `share/` grows large and you only want the skill tooling on another machine, use a sparse checkout for the four engine directories:
>
> ```powershell
> git clone --sparse <your-repo-url> noob-to-pro
> cd noob-to-pro
> git sparse-checkout set skills profiles scripts rules
> ```

### ③ Bootstrap a new project / review a finished one

```powershell
# New project: copy the sanitized scaffold into your project root
# /E includes subdirs; /XC /XN /XO skip every existing file — copies only what's missing, never overwrites
robocopy templates\project-scaffold <your-project-dir> /E /XC /XN /XO
```

For skipped existing files (e.g. `.gitignore`, `AGENTS.md`), back them up first, then manually diff and merge the scaffold versions — don't lose your own rules.

In the new project, have the executor run `/setup-matt-pocock-skills` to complete the ticket / triage / domain-doc conventions, then replace the `<placeholders>` with real content.

Finished a project and want to truly own the code? Tell the executor: "use project-tech-review on <project-dir>" — read-only layered reconnaissance that produces a sourced technical report plus your personal contribution highlights. No line the AI wrote stays a black box.

## Daily Maintenance

```powershell
# Sync the latest upstream originals (rebuilds skills/upstream/, never touches
# overrides/custom; prints added/removed/changed and override-conflict hints)
.\scripts\sync-upstream.ps1              # add -GitPath <path-to-git.exe> if git isn't on PATH

# Re-deploy after syncing
.\scripts\deploy.ps1 -Profile all -DryRun
.\scripts\deploy.ps1 -Profile all

# Optional: -Prune removes skills not on the list (kept by default; backed up first)
.\scripts\deploy.ps1 -Profile execution -Prune
```

To customize an upstream skill: copy `skills/upstream/<name>/` to `skills/overrides/<name>/` and edit there. **Never edit `upstream/` directly** — the next sync wipes it. After each sync, do a three-way merge guided by the script's conflict hints.

## Safety Guarantees

- Every real write is preceded by a full backup of the target skills directory to `%USERPROFILE%\skill-backups\deploy-<timestamp>\`;
- `local-targets.json` (your real local paths) is gitignored — **never commit it**;
- This repo is public: no skills or docs containing local paths or company/project private information are accepted.

## Further Reading

- [docs/WORKFLOW_GUIDE.md](docs/WORKFLOW_GUIDE.md) (ZH): session splitting, rules-on-disk, planner/executor division, seamless handoffs.
- [Matt Pocock Skills Cheat Sheet](docs/SKILLS_CHEATSHEET.md) (ZH): which `/skill` to run and when, in one set of tables.
- [share/README.md](share/README.md) (ZH): field-notes index (one folder per topic, with reusable templates, tagged with verification status).
- Upstream skills: [mattpocock/skills](https://github.com/mattpocock/skills) (MIT License).

## Credits & License

- **Upstream core skills**: [mattpocock/skills](https://github.com/mattpocock/skills) (MIT License) — `skills/upstream/` syncs directly from Matt Pocock's open-source engineering skill library, with the original license preserved verbatim (see [skills/upstream/LICENSE](skills/upstream/LICENSE)).
- **Early inspiration**: [gongyijie85/mattpocock-skills-dsh](https://github.com/gongyijie85/mattpocock-skills-dsh) — thanks to the author for early hands-on practice and curation of Matt Pocock Skills. To support multiple clients, this repo later switched to syncing upstream originals directly and contains no DSH adaptation code from that repo.
- **Global rules inspiration**: the engineering principles in `rules/agent_rule.txt` are adapted from community-curated Andrej Karpathy LLM coding practices.
- **This repo's license**: original scripts, docs, sanitized templates, and custom skills are MIT-licensed (see the root [LICENSE](LICENSE)); `skills/upstream/` keeps the upstream MIT license.