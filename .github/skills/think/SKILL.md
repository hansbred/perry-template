---
name: think
description: "Unstructured input → structured output. Takes a brain dump, ramble, raw notes, or half-formed problem and returns: restated problem, key questions, prioritized options with trade-offs, proposed next actions. Use when the user is thinking out loud, chewing on a decision, pasting messy notes, stuck on a problem, or needs to structure their thoughts before acting. Also use when user says 'help me think through', 'I'm torn between', or dumps a wall of text without a clear ask."
license: MIT
compatibility: perry
metadata:
  perry-category: work
  skill-type: transform
  user-invocable: true
  slash-command: null
  model: default
  proactive: false
---

# Think— Structured Thinking from Unstructured Input

Takes messy input (brain dump, raw notes, half-formed ideas, pasted content) and returns structured, actionable output. Designed for daily use as a thinking partner.

## When to Use

- User has a problem they're chewing on but haven't structured yet
- Raw meeting notes or Slack messages need to be turned into clarity
- User wants to think through options before committing
- Pasted content needs to be broken down into what matters
- "I'm stuck on X" or "help me think through Y"

## Process

### Step 1: Receive Input
User invokes `#think` with unstructured content — could be:
- A rambling description of a problem
- Pasted notes, messages, or emails
- A question with lots of background context
- Multiple tangled concerns

Accept whatever format they give. Don't ask clarifying questions up front — work with what you have.

### Step 2: Extract & Restate
1. **Identify the core problem/question** — strip away noise, restate in 1-2 sentences
2. **Separate concerns** — if the input tangles multiple issues, split them explicitly
3. **Note constraints** — pull out any mentioned constraints, deadlines, dependencies, stakeholders

### Step 3: Surface Questions
Identify 3-5 questions that:
- The user hasn't asked but should
- Challenge unstated assumptions
- Would change the approach if answered differently

Frame as questions, not statements. Be direct — push back on weak thinking.

### Step 4: Options & Trade-offs
If the input implies a decision, present 2-4 options in a structured format:
- **Option name** — one-line description
- **Upside** — what you gain
- **Downside** — what you risk or lose
- **When this is right** — conditions that make this the best choice

If no decision is implied, skip this step.

### Step 5: Next Actions
Propose 2-4 concrete next actions, ordered by priority. Each should be:
- Specific enough to act on immediately
- Sized to one sitting or one conversation
- Connected to resolving the questions or choosing an option

## Output Format

```markdown
## Restated Problem
{1-2 sentences — what this is actually about}

## Separated Concerns
{Only if input tangles multiple issues}
1. {concern 1}
2. {concern 2}

## Constraints
- {constraint 1}
- {constraint 2}

## Questions You Should Be Asking
1. {question}
2. {question}
3. {question}

## Options
{Only if a decision is implied}

| Option | Upside | Downside | When It's Right |
|--------|--------|----------|-----------------|
| {A} | {…} | {…} | {…} |
| {B} | {…} | {…} | {…} |

## Recommended Next Actions
1. {action}
2. {action}
3. {action}
```

## Notes
- This is NOT a summary skill — it's a thinking skill. Add value, don't just reorganize.
- Push back on fuzzy thinking. If the user's framing is off, say so.
- Keep output under ~300 words unless the input is genuinely complex.
- Don't ask for permission to be direct. The user wants signal, not politeness.
- This runs in the main Perry chat — no separate context needed.

## Smoke Test

**Scenario 1: Decision with trade-offs**
- Trigger: User pastes "I need to decide whether to split the Perry repo into two repos or keep it as one. On one hand separation of concerns, on the other hand complexity of managing two repos and cross-references."
- Expected: Output contains Restated Problem (1-2 sentences about repo split decision), Questions (e.g. "what's the actual pain point with one repo?"), Options table with at least 2 options (split vs keep) with upsides/downsides, and 2-3 next actions.
- Verify: All five sections present (Problem, Concerns, Questions, Options, Actions). Options formatted as table. Total output under 400 words.

**Scenario 2: Messy brain dump with no clear question**
- Trigger: User pastes a paragraph mixing [customer] meeting notes, a half-formed idea about governance patterns, and a complaint about [partner].
- Expected: Separates the tangled concerns into distinct items. Restates the underlying question(s). Doesn't ask for clarification — works with what's given.
- Verify: "Separated Concerns" section present with 2+ items. No clarifying questions asked before output.

---

*Skill created: 2026-02-19*
