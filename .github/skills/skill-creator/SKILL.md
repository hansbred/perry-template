---
name: skill-creator
description: "Create new Perry skills, improve existing ones, or validate skill quality. Use when user says 'give yourself the ability to X', 'create a skill for Y', 'improve the X skill', or 'test my skills'. Also use when reviewing skill quality or updating the skill system."
license: MIT
compatibility: perry
metadata:
  perry-category: meta
  skill-type: meta
  user-invocable: false
  slash-command: null
  model: default
  proactive: false
---

# Skill Creator

Create new Perry skills, improve existing ones, and validate they work correctly.

## When to Use

- "Give yourself the ability to..."
- "Create a skill for..."
- "Add a workflow for..."
- "I want Perry to be able to..."
- "Improve the X skill"
- "Test / validate my skills"

## Creating a Skill

### Step 1: Understand the Request

If the conversation already contains a workflow to capture (e.g. "turn this into a skill"), extract what you can from context first. Then clarify gaps:

- What should the skill do?
- When should it trigger? (specific phrases, contexts, conditions)
- What inputs does it need?
- What output should it produce?
- Are there edge cases worth handling?

### Step 2: Design the Skill

**Choose a skill type** — this determines how to write and validate it:

| Type | Description | Examples | Validation approach |
|------|-------------|----------|-------------------|
| `workflow` | Sequential process steps, session lifecycle | start, end, commit, checkpoint | Check all steps execute, state updates correctly |
| `transform` | Takes input, produces structured output | think, synthesize, research | Compare output structure against expected format |
| `integration` | External system interaction | process-inbox, pptx | Verify system interaction + output |
| `meta` | Skills about skills or the system itself | skill-creator, prompt-files | Verify generated artifacts are correct |

Then determine:
- **name**: Short, kebab-case identifier (e.g., `weekly-review`)
- **category**: session, work, content, research, meta
- **user-invocable**: Does it have a prompt command? (e.g., `#review`)
- **proactive**: Should Perry detect and trigger automatically?

### Step 3: Write the Description

The `description` field in frontmatter is the primary trigger mechanism. It determines whether the skill gets invoked. Write it well:

- **Include both what it does AND when to use it.** Not just "Processes inbox files" but "Process raw notes from inbox/ folder. Use when user types #process-inbox or when unprocessed files are detected in inbox/."
- **Be pushy.** Under-triggering (missing a useful skill) is worse than over-triggering (checking a skill that doesn't apply). Include edge cases and alternate phrasings.
- **Be concrete.** List specific trigger phrases, file types, contexts — not abstract descriptions.

Bad: `"Helps with presentations"`
Good: `"Create, edit, and analyze PowerPoint (.pptx) files. Use when user asks to build slides, modify a deck, add speaker notes, change layouts, or work with any .pptx file."`

### Step 4: Write SKILL.md

Use the template at `.github/skills/_template/SKILL.md`. Key principles:

**Structure:**
```
skill-name/
├── SKILL.md          (required — under 500 lines)
├── references/       (optional — detailed docs loaded on demand)
├── scripts/          (optional — executable code)
└── assets/           (optional — templates, icons, fonts)
```

**Writing philosophy:**
- **Explain *why*, not just *what*.** Today's LLMs are smart. When they understand the reasoning behind an instruction, they handle edge cases better than when they follow rigid rules. If you find yourself writing ALWAYS or NEVER in caps, reframe it as an explanation of why it matters.
- **Keep it lean.** Remove instructions that aren't pulling their weight. If every test run does the same thing without being told, the instruction is redundant.
- **Generalize, don't overfit.** Write for the pattern, not the specific example that prompted the skill. The skill will be used many times on inputs you haven't seen.
- **Use imperative form.** "Read the file" not "You should read the file."
- **Include examples** for non-obvious output formats.

**Progressive disclosure:**
- SKILL.md should contain everything needed for the common case
- Move detailed reference material to `references/` with clear pointers from SKILL.md about when to read them
- Scripts go in `scripts/` — they execute without being loaded into context
- For large reference files (>300 lines), include a table of contents

### Step 5: Write Smoke Tests

Every skill gets a `## Smoke Test` section. This is how we validate the skill works, both now and after future changes.

The approach depends on skill type:
- **Transform skills** — test input/output structure (most verifiable)
- **Workflow skills** — test that steps execute and state updates correctly
- **Integration skills** — test system interaction produces expected artifacts
- **Meta skills** — test that generated artifacts are structurally correct

Write 1-2 scenarios:
```markdown
## Smoke Test

**Scenario 1: {Typical use case}**
- Trigger: {What the user says or does}
- Expected: {What should happen — be specific}
- Verify: {How to check it worked}

**Scenario 2: {Edge case}**
- Trigger: {What the user says or does}
- Expected: {What should happen}
- Verify: {How to check it worked}
```

### Step 6: Add Scripts (if needed)

If test runs show the model repeatedly writing similar helper code, that's a signal to bundle it:

```bash
mkdir -p .github/skills/{skill-name}/scripts
```

### Step 7: Update Indices

Add the new skill to the Skills System table in `.github/copilot-instructions.md`:
```markdown
| `.github/skills/{skill-name}/` | {triggers} | {Has scripts?} |
```

### Step 8: Confirm Creation

Tell the user:
- Skill created at `.github/skills/{skill-name}/SKILL.md`
- How to trigger it
- Skill type and what that means for validation
- Ready to use immediately

## Improving an Existing Skill

When updating a skill, run through this checklist:

1. **Is the description pushy enough?** Would it trigger on realistic user input?
2. **Is it lean?** Are there instructions nobody follows? Remove them.
3. **Does it explain why?** Replace rigid rules with reasoning where possible.
4. **Are there repeated patterns?** If the model does the same thing every time without being told, the instruction is redundant. If it keeps writing the same helper code, bundle it as a script.
5. **Does the smoke test still pass?** Run it after changes.
6. **Is the frontmatter current?** Especially `skill-type` and `description`.

## Validating Skills

To test a skill:

1. Read its `## Smoke Test` section
2. Trigger each scenario
3. Compare actual behavior against expected
4. Document pass/fail
5. If it fails: diagnose whether the issue is in the skill instructions, the description (wrong triggering), or external factors

For a full system validation, work through all skills grouped by type — transform skills first (most verifiable), then workflow, then integration.

## Output Format

```
Created skill: **{skill-name}**
- Location: `.github/skills/{skill-name}/SKILL.md`
- Type: {skill-type}
- Trigger: {how to use it}
- Category: {category}
- Smoke test: {number of scenarios}

The skill is ready to use.
```

## Smoke Test

**Scenario 1: Create a new skill from a user request**
- Trigger: "Give yourself the ability to generate weekly customer summaries"
- Expected: Asks clarifying questions, creates `.github/skills/weekly-customer-summary/SKILL.md` with correct frontmatter (including skill-type), process steps, smoke test section. Updates `copilot-instructions.md` skill table.
- Verify: File exists, frontmatter valid, smoke test section present, index updated.

**Scenario 2: Improve an existing skill**
- Trigger: "The research skill isn't triggering when I ask technical questions"
- Expected: Reads current research skill, reviews description, proposes pushier description text, updates and confirms.
- Verify: Description field updated, skill still structurally valid.

---

*Skill created: 2026-01-22. Updated: 2026-03-10 — added skill taxonomy, description quality guidance, writing philosophy, smoke tests, improvement checklist.*
