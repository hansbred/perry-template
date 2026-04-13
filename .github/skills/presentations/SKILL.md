---
name: presentations
description: "Create and improve slide decks, diagrams, and visual content for presentations. Use when building conference talks, customer decks, or any visual storytelling. Orchestrates pptx, excalidraw, and icon workflows. Proactive: when discussing presentation content, load the design principles reference."
license: MIT
compatibility: perry
metadata:
  perry-category: content
  skill-type: workflow
  user-invocable: true
  slash-command: null
  model: default
  proactive: true
---

# Presentations

Umbrella skill for visual content creation: slide decks, diagrams, and icons. Orchestrates sub-skills and provides design principles as reference material.

## When to Use

- Building or revising a slide deck (conference, internal, customer)
- Designing visual flow for a presentation narrative
- Creating icons or visual assets for slides
- Advising on slide structure, text density, or morph animation design
- Proactive: when a conversation shifts to presentation topics, load `references/slide-design-principles.md`

## Sub-Skills

| Need | Skill | When |
|------|-------|------|
| PowerPoint files | [`pptx`](../pptx/SKILL.md) | Creating/editing .pptx, reading slide content, XML manipulation |
| Diagrams | [`excalidraw`](../excalidraw/SKILL.md) | Architecture visuals, flowcharts, visual arguments (check Mermaid-first) |
| Icons | FabricTools repo + SVG creation | Fabric product icons: [github.com/FabricTools](https://github.com/FabricTools) |

## Process

### Step 1: Load Design Context

Before any presentation work, read:
1. `references/slide-design-principles.md` — design patterns (customize to your style)
2. `references/color-palettes.md` — topic-specific color guidance (customize to your brand)

If a structure note exists for this presentation in `reference/projects/`, load that too.

### Step 2: Determine Scope

Clarify what the user needs:
- **New deck:** Define narrative arc → slide outline → content per slide → generate
- **Revise existing:** Read current deck (via pptx skill) → identify changes → apply
- **Visual assets only:** Determine if Excalidraw, icons, or custom shapes needed

### Step 3: Apply Design Principles

Use the principles from the reference files. Key rules to always check:
- **Text density:** ≤30 words on non-code slides. If more, split or visualize.
- **Morph-ready:** Design slides as if they'll morph — one concept per slide, consistent element positions, `!!` naming on persistent shapes.
- **Colors are topic-dependent:** Don't default to Fabric teal. Check `color-palettes.md` for the right palette.
- **Icons > text labels:** Look for opportunities to replace text with visual elements.

### Step 4: Generate or Revise

For new decks via pptxgenjs:
- Use the pptx skill's html2pptx or generate.js workflow
- Apply correct font stack: Segoe Sans Display family (Semilight body, Semibold emphasis)
- Code slides: Consolas + VS Code Light+ syntax colors
- Design for manual morph addition in PowerPoint (I can't generate morph transitions)

For revisions:
- Read deck via `markitdown` or XML unpacking
- Suggest structural changes as a slide-by-slide outline
- User applies morph transitions and final polish in PowerPoint

### Step 5: Review

Check against principles:
- [ ] Text density within target?
- [ ] Color palette matches topic?
- [ ] Progressive reveal opportunities identified?
- [ ] Speaker notes carry depth (not the slides)?
- [ ] Icon opportunities flagged?

## References

| File | Content |
|------|---------|
| [`references/slide-design-principles.md`](references/slide-design-principles.md) | Universal patterns: morph, density, typography, icons, layouts |
| [`references/color-palettes.md`](references/color-palettes.md) | Per-topic color palettes |

## Smoke Test

**Scenario 1: New presentation request**
- Trigger: "Help me build a deck about X"
- Expected: Load design principles + color palette, ask about narrative structure, propose slide outline with ≤30 words/slide
- Verify: Outline follows design principles, correct palette selected

**Scenario 2: Existing deck revision**
- Trigger: "This deck needs work" + file path
- Expected: Read deck via pptx skill, analyze against principles, suggest improvements
- Verify: Suggestions reference specific principles (text density, morph opportunities, icons)

---

*Skill created: 2026-04-01.*

## Optional Skill

This skill is included in the Perry template but is optional. If you don't create presentations, you can safely remove the `presentations/`, `pptx/`, `excalidraw/`, and `marp/` skill folders.
