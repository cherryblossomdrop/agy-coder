# Agy Coder (`agy-coder`)

English | [简体中文](README.md)

A language-agnostic **Orchestrator + isolated `coder` subagent** orchestration plugin for **Antigravity**.

`agy-coder` solves two core multi-agent engineering problems: **context isolation** and **role boundary enforcement**. It contains zero framework- or language-specific rulebooks; instead, it pairs cleanly with your own `~/.gemini/GEMINI.md`, `~/.gemini/rules/`, or project `AGENTS.md` through the Work Order's external rule-path slot.

---

## Design Philosophy

- **Orthogonal Role Boundaries**:
  - **Main Agent (Orchestrator)**: Handles requirement clarification, read-only codebase exploration & root-cause analysis, architectural decomposition, scoped work orders, zero-trust `git diff` review, and user communication. Never writes production code or gets stuck in build-fix loops directly.
  - **`coder` Subagent**: Executes scoped implementation edits, build/lint verification, and unit tests inside an isolated context window.
- **Bidirectional Context Isolation**:
  - `agents/coder.md` sets `inheritCustomizations: false` and `inheritMcp: false` for engine-level clean isolation.
  - Downstream handoffs pass only structured work orders and relevant rule-file paths (no chat history or full rulebook dumps). Upstream reports return only changed file paths, concise edit summaries, verification results, and blockers—keeping bulky file reads and build logs inside the subagent context.
- **Pluggable External Rule Slot**: Keep your domain standards (Flutter, Android, UI, team conventions) in `~/.gemini/GEMINI.md`, `~/.gemini/rules/*.md`, or repo-level `AGENTS.md`. The Orchestrator cites only triggered rule paths in each work order for `coder` to read on demand.
- **Disjoint Parallel Write Sets & Two-Strike Fail-Fast**: Supports dispatching parallel `coder` instances on independent modules with strictly non-overlapping write sets, and forces immediate escalation if the same error persists after 2 consecutive fix attempts.
- **Anti-Hijack Routing**: Always routes implementation tasks to `coder` using its declared native tools only, ignoring competing plugin-bundled coder/reviewer agents or external MCP routing hints.

---

## Installation

### Option 1: One-Line Terminal Install (Recommended)

The installer backs up and removes only a conflicting standalone `~/.gemini/config/agents/coder.md` (if present). It **never touches** your `~/.gemini/GEMINI.md`, `~/.gemini/rules/`, or `config.json`.

- **Windows (PowerShell)**:

```powershell
irm https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.ps1 | iex
```

- **macOS / Linux / WSL**:

```sh
curl -fsSL https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.sh | sh
```

> Set `AGY_KEEP_LOOSE=1` before running if you want to keep an existing standalone `~/.gemini/config/agents/coder.md`.

### Option 2: Prompt Antigravity Directly

```text
Please install the agy-coder plugin on this machine:
1. Run the one-line installer for this OS (PowerShell: `irm https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.ps1 | iex`, macOS/Linux: `curl -fsSL https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.sh | sh`).
2. Run `agy plugin validate ~/.gemini/config/plugins/agy-coder --strict` and `agy plugin list --json` to confirm `agy-coder` is enabled with agent `coder`, rule `AGENTS.md`, and skill `agy-coder`.
```

### Option 3: Git Clone + Native CLI

```sh
git clone https://github.com/cherryblossomdrop/agy-coder.git
agy plugin install ./agy-coder
```

---

## Layout

```text
agy-coder/
├── plugin.json                 # Antigravity plugin manifest
├── assets/logo.svg             # 128x128 square SVG icon
├── agents/coder.md             # Context-isolated coder subagent (inheritMcp/Customizations: false)
├── rules/AGENTS.md             # Pure orchestration protocol & language-agnostic coding hygiene
├── skills/agy-coder/SKILL.md   # Health & isolation diagnostics skill
├── install.ps1 / install.sh    # Cross-platform installers
└── uninstall.ps1 / uninstall.sh
```

---

## Upgrade & Uninstall

- **Upgrade**: Re-run the one-line installer for your OS.
- **Uninstall**:
  - **Windows (PowerShell)**: `irm https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/uninstall.ps1 | iex` (or `.\uninstall.ps1`)
  - **macOS / Linux / WSL**: `curl -fsSL https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/uninstall.sh | sh` (or `sh ./uninstall.sh`)

> Uninstalling only removes `~/.gemini/config/plugins/agy-coder` and never modifies `config.json`, `~/.gemini/GEMINI.md`, or `~/.gemini/rules/`.

---

## License

Licensed under the [MIT License](LICENSE).
