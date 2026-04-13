# Skills

Skill definitions for Perry. Each skill has a `SKILL.md` with YAML frontmatter and process steps. When a task matches a skill, read its `SKILL.md` and follow the process.

Template for new skills: [`_template/SKILL.md`](_template/SKILL.md)

## Skill Index

| Skill | Trigger | Category | Proactive? |
|-------|---------|----------|------------|
| [`setup`](setup/SKILL.md) | Fresh install, `#setup` | session | Yes (auto-detect) |
| [`start`](start/SKILL.md) | Session start (`#start`) | session | No |
| [`dev`](dev/SKILL.md) | `#dev` — Perry development session | session | No |
| [`end`](end/SKILL.md) | `#end` — end session | session | No |
| [`checkpoint`](checkpoint/SKILL.md) | `#checkpoint` — mid-session save | session | No |
| [`commit`](commit/SKILL.md) | `#commit` — git commit | session | No |
| [`daily-briefing`](daily-briefing/SKILL.md) | Internal — supports session start | session | No |
| [`draft-message`](draft-message/SKILL.md) | Drafting outbound messages | work | Yes |
| [`process-inbox`](process-inbox/SKILL.md) | `#process-inbox` — route raw notes | work | No |
| [`content-shipped`](content-shipped/SKILL.md) | User mentions shipping content | work | Yes |
| [`reflect`](reflect/SKILL.md) | At `#end`, `#checkpoint`, or `#reflect` — post-interaction reflection | research | Yes |
| [`research`](research/SKILL.md) | `#research` — technical question | research | No |
| [`think`](think/SKILL.md) | `#think` — structure unstructured input | research | No |
| [`synthesize`](synthesize/SKILL.md) | `#synthesize` — compress to permanent file | content | No |
| [`provoke`](provoke/SKILL.md) | `#provoke` — enrich articles with provocations | content | No |
| [`pptx`](pptx/SKILL.md) | PowerPoint creation/editing | content | No |
| [`excalidraw`](excalidraw/SKILL.md) | Excalidraw diagram creation | content | Yes |
| [`presentations`](presentations/SKILL.md) | Slide decks, diagrams, icons — umbrella for pptx + excalidraw | content | Yes |
| [`prompt-files`](prompt-files/SKILL.md) | Creating/fixing `.prompt.md` files | meta | Yes |
| [`skill-creator`](skill-creator/SKILL.md) | "Give yourself the ability to…" | meta | No |
| [`audit`](audit/SKILL.md) | `#audit` — structure/link integrity checks | meta | Yes (startup) |
