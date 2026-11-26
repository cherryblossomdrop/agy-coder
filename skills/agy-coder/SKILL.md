---
name: agy-coder
description: Verify agy-coder plugin health, check coder subagent context isolation, and detect conflicting standalone coder agent definitions.
---

# Agy Coder

Use this skill when the user asks to inspect `agy-coder` health, verify `coder` subagent isolation settings, or check for conflicting standalone `coder` agent files.

## Health Check Steps

1. Confirm the installed plugin directory exists at `~/.gemini/config/plugins/agy-coder` (Windows: `%USERPROFILE%\.gemini\config\plugins\agy-coder`) containing `plugin.json`, `agents/coder.md`, `rules/AGENTS.md`, and `skills/agy-coder/SKILL.md`.
2. Run `agy plugin validate ~/.gemini/config/plugins/agy-coder --strict` (resolved OS home path) and confirm 0 errors and 0 warnings.
3. Run `agy plugin list --json` and verify `"name": "agy-coder"` is listed with `"enabled": true`, `"agents": ["coder"]`, `"rules": ["AGENTS.md"]`, and `"skills": ["agy-coder"]`.
4. Read `agents/coder.md` inside the plugin directory and confirm `subagent: true`, `mainAgent: false`, `inheritMcp: false`, and `inheritCustomizations: false` are all set so the `coder` subagent runs in an isolated context window.
5. Check whether a conflicting loose standalone agent file exists at `~/.gemini/config/agents/coder.md`.
   - If found, back it up to `~/.gemini/backup-pre-plugin/config/agents/coder.md` and remove the loose duplicate so it does not shadow the plugin's `coder` agent.
   - **Important**: NEVER touch, move, or delete `~/.gemini/GEMINI.md` or `~/.gemini/rules/*.md` — those belong to the user's separate domain/stack standards and are orthogonal to `agy-coder`.
   - Never hand-edit `~/.gemini/config/config.json`.
