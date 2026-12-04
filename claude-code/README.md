# Claude Code cheat sheet: install, permissions, memory, skills and keys

![Claude Code cheat sheet from Pragmatic AI Labs: install, talk, permissions, extend, memory and keys. Plan, edit, test, commit.](claude-code-cheat-sheet.png)

One loop to follow: plan, edit, test, commit. Six boxes to know: start, talk, permissions, extend, memory, keys.
Download: [PDF](claude-code-cheat-sheet.pdf) · [PNG](claude-code-cheat-sheet.png)

## Start
| Command | What it does |
|---|---|
| `curl -fsSL https://claude.ai/install.sh \| bash` | install |
| `claude --version` | check the install |
| `claude` | start a session |

## Talk
| Command | What it does |
|---|---|
| `claude -p "query"` | one answer, then exit |
| `claude --model <model>` | choose the model |
| `claude --continue` | pick up the last session |
| `claude --resume` | choose a past session |
| `/clear` `/compact` `/help` `/model` | in a session |

## Permissions
Plan first. Accept edits once the plan is right.

| Command | What it does |
|---|---|
| `claude --permission-mode plan` | plans, changes nothing |
| `claude --permission-mode acceptEdits` | edits without asking |
| `claude --permission-mode manual` | asks each time |
| `/permissions` | see and change the rules |

## Extend
| Command | What it does |
|---|---|
| `SKILL.md` | a skill (instructions) |
| `/agents` | subagents |
| `/mcp` | MCP server connections |
| `/hooks` | hook configurations |

## Memory
Standing rules go in `CLAUDE.md`.

| Command | What it does |
|---|---|
| `CLAUDE.md` | read every session |
| `/init` | writes a starting `CLAUDE.md` |
| `/memory` | auto memory toggle |

## Keys
| Keys | What they do |
|---|---|
| Esc | stop, close dialog |
| Ctrl C | interrupt, clear input |
| Shift Tab | cycle modes |

## Sources
- Commands ran on claude 2.1.335, 2026-12-03. Tool series: 2.1.x. Contract: `cheatsheet.claude-code`.
- Docs: [Setup](https://code.claude.com/docs/en/setup) · [CLI reference](https://code.claude.com/docs/en/cli-reference) · [Permissions](https://code.claude.com/docs/en/permissions) · [Memory](https://code.claude.com/docs/en/memory) · [Skills](https://code.claude.com/docs/en/skills) · [Subagents](https://code.claude.com/docs/en/sub-agents) · [MCP](https://code.claude.com/docs/en/mcp) · [Hooks](https://code.claude.com/docs/en/hooks) · [Interactive mode](https://code.claude.com/docs/en/interactive-mode)

## From the course
Go deeper in [Claude From Zero on Coursera](https://www.coursera.org/learn/claude?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-claude-code).
More from Pragmatic AI Labs: [newsletter](https://ds500.paiml.com/mailing?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-claude-code).
