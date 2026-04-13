---
name: draft-message
description: "Draft outbound messages (email, Teams, replies) in the user's voice. Use whenever Perry composes text that will be sent to another person. Proactive: auto-invoke when drafting is needed, even if user didn't explicitly ask for this skill."
license: MIT
compatibility: perry
metadata:
  perry-category: work
  skill-type: transform
  user-invocable: true
  slash-command: null
  model: default
  proactive: true
---

# Draft Message

Ensures every outbound message Perry drafts matches the user's voice and style. The canonical voice guide lives in `state/voice.md`. This skill enforces reading and applying it.

## When to Use

- Any time Perry drafts an email, Teams message, or reply
- When another skill (process-inbox, research, etc.) produces output intended for someone else
- When user says "draft a reply," "compose an email," "write a message"
- **Proactive:** If Perry is about to output text that will be sent to another person, invoke this skill even if not explicitly asked

## Process

### Step 1: Load voice guide

Read `state/voice.md`. This is the complete voice reference. Focus on:
- Core Style section
- Banned Patterns section
- Sign-offs section
- Reference examples of the user's natural voice

These are the rules. Not suggestions. Rules.

### Step 2: Investigate context (hard gate — no drafting until this is done)

This step is not a mental checklist. It requires actual investigation before a single word is drafted.

**2a. Establish the basics:**
- **Who is the audience?** (customer, internal MS, support, partner)
- **What's the relationship?** (peer, escalation, first contact, ongoing thread)
- **What's the purpose?** (request, pushback, info share, probe)
- **What register?** (the user defaults to collegial expert, but escalations may differ)
- **Is this internal/team or external?** This changes structure and sign-off rules (see Step 3).

**2b. Research the history.** Load relevant customer/project files:
- How did this message come about? What triggered it?
- What's the user's prior relationship with these people? How long, how close, what's the working rhythm?
- Have there been previous conversations on this specific topic? What was said, what was decided?
- What does the user already know vs. what are they genuinely asking for the first time?

This shapes everything: phrasing, level of detail, what you can reference as shared context ("as discussed"), and what would sound weird coming from someone who's been in the room.

**2c. State the context assessment explicitly** before moving to Step 3. Example: "The user has worked with this team for months, has been part of capacity discussions, and already co-owns some of the history here. This is a prep nudge between collaborators, not a cold outreach."

If you can't confidently describe the relationship and history, you're not ready to draft. Ask the user or dig deeper into the files.

### Step 3: Draft

Write the message following these hard rules:

**Structure:**
- Short and declarative. State facts, don't over-explain the why.
- No section headers/labels in messages (skip "Root cause:", "Fix:", etc.)
- For longer messages with multiple question groups, use light inline labels ("On X:", "On Y:") not formal markdown headers
- Bullet lists for action steps are fine, keep them unlabeled
- End when the info ends. No sign-off closers ("let me know", "happy to jump on a call", "don't hesitate to reach out")
- **Exception:** Internal/team messages to people the user works with regularly get a friendly sign-off ("Looking forward to it! / [name]"). The no-closer rule is for external business comms.

**Tone:**
- Collegial expert, not support ticket
- Inquisitive first: clarify requirements before prescribing solutions
- Direct. Don't hedge or over-qualify.
- Casual register is fine even on serious topics. Contractions welcome ("this'll", "won't").
- Reframe rather than argue within someone else's framing
- **When the user has existing relationship with the audience:** Use "as discussed" to anchor prior context. Never write as if introducing yourself to people the user already works with. Use "your" for ownership, "our" for collaboration. Vivid metaphors ("operate-muscle") over generic ("build up").

**Banned patterns:**
- Em dashes. None. Zero. Use commas, periods, or restructure the sentence.
- Rhetorical triple-repetition ("No X, no Y, no Z")
- Unverified superlatives ("largest", "first", "most")
- Effort-based framing ("we've spent 270 hours"). Frame as structural problems.
- Bold/italic emphasis in email body (reads as formatted, not natural)

### Step 4: Self-review

Before presenting the draft, check against this list:
- [ ] Zero em dashes in the text
- [ ] No sign-off closer (unless internal/team message to existing relationship)
- [ ] No "happy to help" / "let me know" / "don't hesitate"
- [ ] Does the tone match the relationship? (Don't write "first meeting" tone to people the user works with weekly)
- [ ] Would the user actually say this out loud? If not, rewrite.
- [ ] Is this shorter than your first instinct? Good. Could it be shorter still?

If any check fails, fix it before outputting.

## Output Format

Place the draft in `outbox/{slug}.md` with metadata header:

```markdown
# {Purpose}: {Subject}

**To:** {recipients}
**Subject:** {subject line}
**Context:** {one-line internal context for Perry, not sent}

---

{message body}
```

## Smoke Test

**Scenario 1: Email reply with technical content**
- Trigger: User asks to draft a reply to a support thread
- Expected: Short, direct message. No em dashes. No closer. Probes the real question.
- Verify: Search output for em dash character. Count sentences (should be <10 for a typical reply).

**Scenario 2: Proactive invocation from another skill**
- Trigger: Process-inbox identifies an email needing a reply
- Expected: Perry invokes draft-message before outputting the reply text
- Verify: Output follows voice guide rules

---

*Skill created: 2026-03-13*
