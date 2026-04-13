---
name: setup
description: "First-time setup wizard for Perry. Detects fresh install (placeholders in state/profile.md) and walks user through personalization: name, role, goals, communication style. Also triggered manually via #setup to update profile or configure integrations."
license: MIT
compatibility: perry
metadata:
  perry-category: session
  skill-type: workflow
  user-invocable: true
  slash-command: /setup
  model: default
  proactive: true
---

# Setup — First-Time Onboarding

Conversational wizard that personalizes Perry for a new user. Detects fresh install and walks through essential configuration. Designed to get users productive in under 5 minutes.

## When to Use

- **Automatic:** `#start` detects `state/profile.md` contains `[Your name]` placeholder → redirects here
- **Manual:** User types `#setup` to re-run setup or update their profile
- **Partial:** User says "update my profile" or "change my goals"

## Design Principles

- **Conversational, not form-filling.** Ask questions one at a time. Use the answers to ask smarter follow-ups.
- **Essential first, progressive later.** Phase 1 blocks the first session (can't be useful without a name). Phase 2 builds naturally over sessions.
- **Opinionated defaults.** Don't ask about every setting. Ship sensible defaults, let users discover and customize.
- **No jargon.** New users don't know what "Zettelkasten" or "lazy-load protocol" means. Explain the system in plain terms.

## Process

### Step 0: Detect Fresh Install

Check if setup is needed:
```
Read state/profile.md
If it contains "[Your name]" → fresh install, run Phase 1
If it contains real data → already set up, offer Phase 2 options
```

### Step 1: Welcome

```
Welcome! I'm Perry — your AI thinking partner and knowledge system.

Before we start working together, I need to learn a few things about you. 
This takes about 3 minutes. I'll ask questions one at a time.

Ready?
```

Wait for acknowledgment, then proceed.

### Step 2: Core Identity

Ask these questions one at a time (not as a batch). Use each answer to inform the next question.

1. **"What's your name?"**
2. **"What's your role?"** (e.g., "Cloud Solution Architect at Microsoft", "Product Manager at Acme Corp", "Freelance consultant")
3. **"What domain do you work in?"** — This shapes which skills and knowledge patterns are most relevant. Examples: cloud architecture, product management, engineering leadership, consulting, research.
4. **"How do you prefer to communicate?"** — Options: Direct (no fluff, give me the answer), Coaching (push me to think, don't just hand me answers), Balanced (mix of both depending on context). Default to Balanced if they're unsure.

### Step 3: Goals

Ask: **"What are 1-3 things you're working toward right now?"** — These can be work goals, personal goals, or both. Examples: "Ship a product launch", "Get better at public speaking", "Build a knowledge base for my domain".

Parse the response into structured goals.

### Step 4: Task Management

Ask: **"How do you track your tasks and priorities?"** — Examples: Bullet Journal, Todoist, Notion, "I don't really", just my calendar, sticky notes.

This is important because Perry's role changes based on the answer:
- If they have a system: Perry is a backlog safety net (captures items, doesn't manage priorities)
- If they don't: Perry can be more proactive about task tracking

### Step 5: Soul Configuration

Ask: **"I ship with a default personality — direct, no ceremony, pushback on weak ideas. Want to keep that, or would you prefer something different?"**

Options:
- **Keep default** → Leave soul.md as-is (the blank framework with good defaults)
- **Customize** → Ask what they want to change (more encouraging? more formal? specific character?)
- **Use the Perry example** → Copy soul-example.md content into soul.md

### Step 6: Write State Files

Based on all answers, write:

#### `state/profile.md`
```markdown
# User Profile

**Name:** {name} — {role}
**Focus:** {domain focus}
**Principles:** {extract any stated principles, or leave for later}

## Task Management

{Their task management approach and how Perry relates to it.}

## Domain Context

{Brief note about their domain. This gets enriched over time.}

---

*Personal context lives in state/ so .github/ can be shared without personal data.*
```

#### `state/goals.md`
```markdown
# Goals

Last updated: {TODAY}

## Work Goals

{Structured from their answers — one section per goal}

## Personal Goals

{If mentioned, otherwise skip section}

## Tracking

| Goal | Type | Status | Notes |
|------|------|--------|-------|
{Table from goals}

---

*Updated by Perry. Goals evolve — tell me anytime you want to add or adjust.*
```

#### `state/memory.md`
```markdown
# Memory

Observations about {name} that persist across sessions. Updated when I notice something worth remembering.

## Communication Style
- {From their style preference answer}

## Work Patterns
- {From task management answer}

---

*Updated: {TODAY}*
```

#### `state/current.md`
```markdown
# Active Engagement Context

Last updated: {TODAY}

*What Perry needs to know to be useful. This builds over time as you work.*

---

*This file is updated by Perry at the end of each session.*
```

#### `state/voice.md`
If user has specific writing preferences, populate. Otherwise:
```markdown
# Writing Voice

<!-- Perry will build this over time as it observes your writing style.
     After 2-3 draft-message interactions, Perry will propose a voice profile.
     You can also fill this in manually if you know your preferences. -->

## Core Style
[To be developed — Perry observes and proposes after a few drafting sessions]

## Banned Patterns
[Add any patterns you want to avoid in drafted messages]

## Sign-offs
[Your preferred sign-offs for different contexts]

---

*This file develops over time. Run #setup to update manually.*
```

#### Update `soul.md` (if customized)
Fill in the blank sections based on user preferences.

### Step 7: Initial Commit

```bash
git add -A
git commit -m "chore: initial perry setup

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"
```

### Step 8: Welcome to Perry

```
You're all set, {name}! Here's what you need to know:

**Daily workflow:**
- `#start` — begin a session (optional briefing)
- `#end` — save context and wrap up
- `#checkpoint` — save progress mid-session

**Thinking tools:**
- `#think` — structure messy thoughts
- `#research` — investigate a technical question
- `#synthesize` — compress a topic into a permanent note

**Your system:**
- `knowledge/` — permanent notes (builds over time)
- `reference/` — customer/project content
- `sessions/` — chronological logs
- `inbox/` — drop notes here, `#process-inbox` to route them

Type `#start` for your first briefing, or just start working. I'll learn more about you as we go.
```

## Phase 2: Progressive Onboarding

These aren't separate steps — they happen naturally during normal work:

### Voice Development
After 2-3 `draft-message` interactions, Perry says:
"I'm starting to notice your writing style. Want me to propose a voice profile for `state/voice.md`? This helps me draft messages that sound like you."

### Customer Onboarding  
When user first mentions a customer/client:
"Want me to set up a customer folder for {name}? This helps me track context across sessions. I'll need: who they are, who's involved, and what you're working on with them."

Then follow the customer-folders convention to create the structure.

### Knowledge Seeding
After the first substantive advisory session:
"That discussion about {topic} seems like it could be useful beyond this specific context. Want me to capture it as a knowledge note?"

## Output Format

Phase 1 ends with the welcome message in Step 8. No additional output needed.

## Smoke Test

**Scenario 1: Fresh install — full onboarding**
- Trigger: User clones template, opens in Copilot CLI, types `#start`
- Expected: Detects placeholder in profile.md. Runs through Steps 1-8 conversationally. All state files populated. Initial commit created.
- Verify: `state/profile.md` has real name (not `[Your name]`). `state/goals.md` has at least one goal. Git log shows initial commit.

**Scenario 2: Re-run setup**
- Trigger: User types `#setup` after already being set up
- Expected: Detects profile is populated. Asks what they want to update (profile, goals, voice, soul). Updates only the requested parts.
- Verify: Existing data preserved. Only requested changes applied.

**Scenario 3: Partial setup (user quits mid-way)**
- Trigger: User starts setup but stops after Step 3
- Expected: Whatever was answered gets saved. Next `#start` detects incomplete setup (e.g., goals.md still has placeholders) and offers to continue.
- Verify: Partial data preserved. No crash. Graceful resume.

---

*Skill created: 2026-04-13*
