---
name: template-skill
description: "What this skill does AND when to use it. Be specific about trigger conditions. Err toward over-triggering — missing a useful skill is worse than checking one that doesn't apply."
license: MIT
compatibility: perry
metadata:
  perry-category: session | work | content | research | meta
  skill-type: workflow | transform | integration | meta
  user-invocable: false
  slash-command: null
  model: default
  proactive: false
---

<!-- Skill types:
  workflow    — Sequential process steps, session lifecycle (start, end, commit, checkpoint)
  transform   — Takes input, produces structured output (think, synthesize, research)
  integration — External system interaction (process-inbox, pptx, secretary)
  meta        — Skills about skills or the system itself (skill-creator, prompt-files)

  Progressive disclosure:
  - Keep SKILL.md under 500 lines
  - Use references/ for large reference material, scripts/ for code
  - SKILL.md should tell the model what to do; references/ tells it the details
-->

# Skill Name

Brief description — what this skill enables and why it exists.

## When to Use

- Trigger condition 1
- Trigger condition 2
- Trigger condition 3

## Process

### Step 1: First Step
What to do and *why* — explain reasoning, not just mechanics.

### Step 2: Second Step
Description of the second step.

### Step 3: Third Step
Description of the third step.

## Output Format

Describe the expected output format.

## Smoke Test

Scenarios to verify this skill works correctly. Run periodically or after changes.

**Scenario 1: {Typical use case}**
- Trigger: {What the user says or does}
- Expected: {What should happen — be specific}
- Verify: {How to check it worked}

**Scenario 2: {Edge case}**
- Trigger: {What the user says or does}
- Expected: {What should happen}
- Verify: {How to check it worked}

---

*Skill created: YYYY-MM-DD*
