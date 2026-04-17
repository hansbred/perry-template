---
description: Start/switch time tracking — #clock {customer/category}
agent: agent
model: Claude Opus 4.6 (copilot)
---

# Clock — Time Tracking

Read and follow the skill definition: `.github/skills/clock/SKILL.md`

The user wants to start or switch a time tracker. The argument after `#clock` is either:
- A customer name (e.g., `#clock Allego`)
- A non-customer category (e.g., `#clock meeting`, `#clock study`, `#clock admin`)
- `stop` to stop the current timer
- `resume` to resume the last stopped timer with same customer + description

Follow the process steps in the skill file.
