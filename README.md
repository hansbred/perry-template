# Perry — AI Chief of Staff

**Perry** (Provocative Engine for Recall, Reasoning & memorY) is a persistent AI thinking partner. Not a chatbot, not a code assistant — a knowledge management system that compounds over time.

Every session builds on prior sessions. The folder is the memory. The skills are the capabilities. The conventions are the habits.

## What Perry Does

- **Session continuity** — Pick up where you left off. Every conversation is logged and builds context.
- **Knowledge building** — Patterns, insights, and mental models accumulate in a Zettelkasten-style knowledge base.
- **Thinking partner** — Pushes back on weak ideas, structures messy thoughts, connects dots across topics.
- **Customer/project memory** — Tracks engagements, stakeholders, decisions, and open threads.
- **Inbox processing** — Drop notes, emails, screenshots. Perry routes them to the right places.
- **Extensible skills** — Add capabilities with markdown files. Create new workflows with `#dev`.

## Quick Start

### Prerequisites

- [GitHub Copilot CLI](https://docs.github.com/en/copilot/using-github-copilot/using-github-copilot-in-the-command-line) or [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
- Git

### Setup

```bash
# 1. Clone the template
git clone https://github.com/HumbleDaan/perry-template.git my-perry
cd my-perry

# 2. Open in your AI client
# For Copilot CLI:
gh copilot

# For Claude Code:
claude
```

```
# 3. Start Perry — it detects the fresh install and walks you through setup
#start
```

That's it. Perry asks your name, role, goals, and preferences — then you're ready to work.

### After Setup

| Command | What It Does |
|---------|--------------|
| `#start` | Begin a session (optional briefing) |
| `#end` | Save context and wrap up |
| `#checkpoint` | Save progress mid-session |
| `#think` | Structure messy thoughts |
| `#research` | Investigate a technical question |
| `#synthesize` | Compress a topic into a permanent note |
| `#process-inbox` | Route notes/emails from inbox/ |
| `#commit` | Review and commit changes |
| `#dev` | Perry system development session |
| `#setup` | Re-run setup or update profile |

## Architecture

```
perry/
├── .github/                    # System (skills, conventions, scripts)
│   ├── soul.md                 # Assistant character and values
│   ├── copilot-instructions.md # Operating manual
│   ├── conventions/            # Standards and policies
│   ├── skills/                 # Capability definitions
│   ├── scripts/                # Automation (startup, audit)
│   └── prompts/                # Command triggers
├── state/                      # Working memory (profile, goals, todos)
├── knowledge/                  # Permanent notes (patterns, models)
├── reference/                  # Customer, project, and article content
│   ├── customers/              # Per-customer engagement folders
│   ├── projects/               # Project-specific notes
│   └── articles/               # Annotated articles
├── sessions/                   # Chronological logs by month
├── inbox/                      # Drop zone for processing
└── outbox/                     # Transient shareable artifacts
```

### How It Works

**State** (`state/`) is your working memory — profile, goals, active context, todos. Updated at session end.

**Knowledge** (`knowledge/`) is permanent — reusable patterns, mental models, technical reference. One concept per file, indexed by README. Grows as you work.

**Reference** (`reference/`) is specific — customer engagements, project notes, articles. Organized by customer/project.

**Sessions** (`sessions/`) is chronological — daily logs with links to everything discussed. Append-only.

**Skills** (`.github/skills/`) are capabilities — each skill is a markdown file with process steps Perry follows. Add your own with `#dev`.

### Key Principles

1. **Lazy loading** — Perry never loads everything. It reads indexes first, then specific files as needed.
2. **Index everything** — Every folder has a README.md. Every file has a Related section. Bidirectional links.
3. **Knowledge building is continuous** — Don't wait for special sessions. Build notes as insights emerge.
4. **Convention + audit > rigid enforcement** — The system has standards, and a periodic auditor catches drift.

## Customization

### Adding Capabilities

Say "give yourself the ability to X" or use `#dev` to enter development mode. Perry creates skills as markdown files in `.github/skills/`.

### Connecting Integrations

Perry works with local files by default. To add integrations:

- **Email → inbox:** Set up Power Automate, IMAP scripts, or manual forwarding. See `inbox/README.md`.
- **Calendar:** Configure a calendar export to `inbox/calendar.json`. See `.github/scripts/update-session-logs.ps1`.
- **MCP servers:** Add to `.mcp.json` for tool integrations (MS Learn docs, web search, etc.).

### Presentation Skills (Optional)

Perry includes skills for creating slide decks (MARP, PowerPoint, Excalidraw). These are optional — remove the `presentations/`, `pptx/`, `excalidraw/`, and `marp/` skill folders if you don't need them.

## FAQ

**Q: Does Perry manage my tasks?**
A: By default, no. Perry captures items that emerge from work and holds them in `state/todos.md` until you triage them into your own task system. If you don't have a task system, Perry can be more proactive.

**Q: What AI client does this work with?**
A: Perry is designed for GitHub Copilot CLI and Claude Code. The system files (`.github/`) are markdown instructions that any LLM-powered coding assistant can read.

**Q: Can I use this with Obsidian?**
A: Yes. The repo is a valid Obsidian vault. Open it as a vault and you get wiki-links, graph view, and local editing alongside the AI assistant.

**Q: How is this different from a regular chat?**
A: Perry remembers. Every session builds on prior sessions through session logs, knowledge notes, and state files. After a month of use, Perry knows your customers, patterns, preferences, and open threads.

## Contributing

Improvements welcome. Fork, create a branch, submit a PR. See `.github/skills/dev/SKILL.md` for the development workflow.

## License

MIT

## Credits

Perry was created by [Daan Humble](https://github.com/HumbleDaan). Inspired by [Sterling Chin's MARVIN](https://github.com/SterlingChin/marvin-template).
