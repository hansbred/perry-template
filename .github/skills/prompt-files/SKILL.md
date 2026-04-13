---
name: prompt-files
description: "Create and maintain GitHub Copilot prompt files (.prompt.md). Use when building new reusable chat workflows, fixing prompt file syntax, or advising on prompt file best practices."
license: MIT
compatibility: perry
metadata:
  perry-category: meta
  skill-type: meta
  user-invocable: true
  slash-command: null
  model: default
  proactive: true
---

# Prompt Files Skill

Create well-structured GitHub Copilot prompt files (`.prompt.md`) that follow the official spec.

## When to Use

- User asks to create a new prompt file / slash command
- User asks to fix or improve an existing prompt file
- Perry is generating a prompt file as part of another workflow
- Proactive: correct syntax errors spotted in prompt files (e.g. `mode:` instead of `agent:`)

## Key Reference

Official docs: https://code.visualstudio.com/docs/copilot/customization/prompt-files

## Prompt File Specification

### File Location & Naming

- **Workspace prompts:** `.github/prompts/<name>.prompt.md`
- **User-level prompts:** stored in VS Code profile `prompts/` folder
- **Extension:** always `.prompt.md`
- **Naming:** kebab-case, descriptive (e.g. `create-readme.prompt.md`, `security-review.prompt.md`)
- The filename (minus `.prompt.md`) becomes the slash command: `/create-readme`

### YAML Frontmatter

The frontmatter block is **optional** but recommended. Wrap in `---` fences at the top of the file.

| Field | Required | Description |
|-------|----------|-------------|
| `description` | No | Short description shown when browsing prompts |
| `name` | No | Override the slash command name (defaults to filename) |
| `argument-hint` | No | Hint text shown in chat input to guide the user |
| `agent` | No | The agent to run the prompt: `ask`, `agent`, `plan`, or a custom agent name. Defaults to current agent; defaults to `agent` if `tools` are specified |
| `model` | No | Language model to use (e.g. `Claude Opus 4.6 (copilot)`) |
| `tools` | No | List of tool/tool set names. Can include built-in tools, MCP tools (`<server>/*`), or extension tools |

#### Common Mistakes

| Wrong | Right | Why |
|-------|-------|-----|
| `mode: agent` | `agent: agent` | `mode` is not a valid frontmatter key. The field is called `agent`. Many blog posts and older guides use `mode` — it does not work. |
| `mode: ask` | `agent: ask` | Same issue — always use `agent:` |
| `tools: ['codebase']` | `tools: ["codebase"]` | Use double quotes in YAML arrays for consistency |
| No frontmatter | Add `description` at minimum | Without a description, the prompt is harder to discover |

#### Valid `agent` Values

| Value | Behavior |
|-------|----------|
| `ask` | Answer questions, no tool use, no file changes |
| `agent` | Full agentic mode — can use tools, run commands, edit files |
| `plan` | Creates an implementation plan before executing |
| `<custom-agent>` | Routes to a custom agent defined via extension or agent skill |

### Body Content

The body is **Markdown**. Write clear instructions for the AI to follow.

#### Referencing Files

Use standard Markdown links with **relative paths** (relative to the prompt file location):

```markdown
Follow the conventions in [coding standards](../../docs/standards.md).
```

#### Referencing Tools Inline

Use `#tool:<tool-name>` syntax:

```markdown
Use #tool:githubRepo to search the repository.
```

#### Variables

| Variable | Description |
|----------|-------------|
| `${workspaceFolder}` | Absolute path to workspace root |
| `${workspaceFolderBasename}` | Workspace folder name |
| `${selection}` / `${selectedText}` | Currently selected text in editor |
| `${file}` | Current file path |
| `${fileBasename}` | Current filename |
| `${fileDirname}` | Current file's directory |
| `${fileBasenameNoExtension}` | Filename without extension |
| `${input:varName}` | Prompt user for input |
| `${input:varName:placeholder}` | Prompt with placeholder text |

## Process

### Step 1: Determine Purpose & Agent Type

Ask (or infer):
- **What task** does this prompt automate?
- **Does it need tools?** → `agent: agent` with `tools: [...]`
- **Read-only / advisory?** → `agent: ask`
- **Should it plan first?** → `agent: plan`

### Step 2: Write the Frontmatter

```yaml
---
description: <one-line description of what this prompt does>
agent: <ask|agent|plan>
model: <model name, or omit for default>
tools: ["tool1", "tool2"]  # only if needed
---
```

Rules:
- Always include `description`
- Only include `tools` if the prompt genuinely needs them
- Only include `model` if a specific model is required
- **Never use `mode:`** — the correct key is `agent:`

### Step 3: Write the Body

Structure:
1. **Role/context** — one paragraph explaining what the AI should act as
2. **Rules/constraints** — numbered list of behavioral guidelines
3. **Process/steps** — ordered steps the AI should follow
4. **Output format** — what the response should look like

Use Markdown links to reference other files for shared conventions rather than duplicating content.

### Step 4: Save & Test

1. Save to `.github/prompts/<name>.prompt.md`
2. In VS Code Chat, type `/<name>` to invoke
3. Verify it runs with the correct agent and tools
4. Iterate — use the play button in the editor title bar for fast testing

## Template

```markdown
---
description: <What this prompt does — shown in prompt picker>
agent: agent
tools: ["tool1"]
---

# <Prompt Title>

<One paragraph describing the AI's role and goal.>

## Rules

1. <Constraint or behavioral rule>
2. <Another rule>

## Process

### Step 1: <First Step>
<Instructions>

### Step 2: <Second Step>
<Instructions>

## Output Format

<Describe expected output structure>
```

## Examples from This Workspace

| Prompt | Agent | Tools | Purpose |
|--------|-------|-------|---------|
| `start.prompt.md` | `agent` | none | Start Perry session, load context, give briefing |
| `research.prompt.md` | `agent` | `search` | Research a technical question, return compressed finding |
| `secretary.prompt.md` | `agent` | `askWorkIQ` | Query M365 data via WorkIQ |
| `commit.prompt.md` | `agent` | none | Review changes, create logical git commits |

## Anti-Patterns

- **Using `mode:` instead of `agent:`** — `mode` is not recognized; the prompt will ignore it and use whatever agent is currently active in chat
- **Overloading with tools** — only list tools the prompt actually uses
- **Giant monolithic prompts** — split complex workflows into multiple focused prompts or use sub-agents
- **Duplicating instructions** — link to shared instruction files instead of copy-pasting rules
- **Missing description** — makes prompts hard to discover and understand at a glance

---

*Skill created: 2026-02-19*

## Smoke Test

**Scenario 1: Create a new prompt file**
- Trigger: "Create a prompt file for weekly customer summaries."
- Expected: Creates `.github/prompts/weekly-summary.prompt.md` with correct frontmatter (`agent: agent`, description, tools if needed). Body has clear role description, rules, and process steps.
- Verify: File exists. Frontmatter uses `agent: agent` (not `mode: agent`). Description is meaningful. Can be invoked via `#weekly-summary` in VS Code Chat.

**Scenario 2: Fix a broken prompt file**
- Trigger: User reports a prompt file isn't triggering properly.
- Expected: Reads the file. Identifies common issues (wrong `mode:` instead of `agent:`, missing description, malformed YAML). Fixes and explains what was wrong.
- Verify: Fixed file has valid frontmatter. Anti-patterns resolved.
