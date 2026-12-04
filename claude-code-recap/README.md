# Claude Code recap: resume, permissions, in-session commands, memory

![Claude Code recap cheat sheet from Pragmatic AI Labs: four steps plan, edit, test, commit, with resume, permissions, session commands and memory.](claude-code-recap-cheat-sheet.png)

The same loop, once more: plan, edit, test, commit. Four boxes to revisit: resume, permissions, in a session, memory and extend.
Download: [PDF](claude-code-recap-cheat-sheet.pdf) · [PNG](claude-code-recap-cheat-sheet.png)

## Resume
| Command | What it does |
|---|---|
| `claude --continue` | the last session |
| `claude --resume` | choose a past session |
| `claude -p "query"` | one answer, then exit |
| `claude --model <model>` | choose the model |

## Permissions
Plan first. Accept edits once the plan is right.

| Command | What it does |
|---|---|
| `claude --permission-mode plan` | plans, changes nothing |
| `claude --permission-mode acceptEdits` | edits without asking |
| `claude --permission-mode manual` | asks each time |
| `/permissions` | see and change the rules |

## In a session
| Command | What it does |
|---|---|
| `/clear` | start over, same session |
| `/compact` | summarize history, keep going |
| `/model` | switch the model |
| `/help` | list the commands |

## Memory and extend
Standing rules go in `CLAUDE.md`.

| Command | What it does |
|---|---|
| `CLAUDE.md` | read every session |
| `/init` | writes a starting `CLAUDE.md` |
| `/agents` · `/mcp` | subagents, MCP servers |
| `/hooks` | hook configurations |

## Sources
- Commands ran on claude 2.1.336, 2026-12-04. `--permission-mode` choices checked with `claude --help`.
- Docs: [CLI reference](https://code.claude.com/docs/en/cli-reference) · [Permissions](https://code.claude.com/docs/en/permissions) · [Memory](https://code.claude.com/docs/en/memory) · [Subagents](https://code.claude.com/docs/en/sub-agents) · [MCP](https://code.claude.com/docs/en/mcp) · [Hooks](https://code.claude.com/docs/en/hooks) · [Interactive mode](https://code.claude.com/docs/en/interactive-mode)

## From the course
Go deeper in [Claude From Zero on Coursera](https://www.coursera.org/learn/claude?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-claude-code-recap).
More from Pragmatic AI Labs: [newsletter](https://ds500.paiml.com/mailing?utm_source=sheet-page&utm_medium=organic&utm_campaign=cheatsheet-claude-code-recap).
