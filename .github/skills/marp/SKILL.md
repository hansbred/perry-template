---
name: marp
description: "Generate slide decks from Markdown using MARP. Write slides as markdown with --- dividers, apply custom CSS themes per topic, export to HTML/PDF/PPTX. Use when building draft decks, customer presentations, or any slide content where markdown authoring speed beats pixel-perfect control."
license: MIT
compatibility: perry
metadata:
  perry-category: content
  skill-type: integration
  user-invocable: true
  slash-command: null
  model: default
  proactive: false
---

<!-- OPTIONAL: This skill is part of the presentations module. Delete this folder if you don't need Marp slide capabilities. -->

# MARP — Markdown Presentations

Generate slide decks from plain Markdown. MARP converts markdown files with `---` slide separators into HTML, PDF, and PPTX.

## When to Use

- **Draft / outline decks** where content structure matters more than pixel-perfect layout
- **Internal or customer decks** that need professional look without heavy PowerPoint work
- **Conference decks** as a content-authoring starting point → export PPTX → polish in PowerPoint (morph, `!!` shapes)
- Anytime Perry needs to **generate a deck from knowledge files** — markdown-in, slides-out

## When NOT to Use

- When the user needs morph transitions, `!!`-named shapes, or tool-chrome layouts → use the `pptx` sub-skill or manual PowerPoint
- When live-presenting with code (hot reload, interactive) → use Deckio

## Prerequisites

```bash
npm install -g @marp-team/marp-cli
```

Verify: `marp --version` → should show `@marp-team/marp-cli v4.x`

## Process

### Step 1: Choose Theme

Themes are CSS files in `themes/`. Match theme to topic:

| Topic | Theme file | Primary color |
|-------|-----------|---------------|
| Fabric / Capacity / Platform | `fabric.css` | `#008575` Fabric Teal |
| Power BI / Developer Tools | `developer.css` | `#225B61` Dark Teal |
| Creative / AI / General | `creative.css` | `#6E5494` Purple |

Custom themes can be created by copying an existing theme and changing the CSS variables.

### Step 2: Write Slide Markdown

Standard markdown with MARP directives:

```markdown
---
marp: true
theme: fabric
paginate: true
_paginate: false
---

<!-- _class: lead -->

# Talk Title
## Subtitle
Speaker Name

---

# Content Slide

- Bullet point
- Another point

> Callout / key insight

---

<!-- _class: divider -->

# Section Title

---

<!-- _class: invert -->

# Dark Background Slide

For emphasis or key takeaways
```

**Slide classes:**
- `lead` — title/closing slides (dark gradient background, centered)
- `divider` — section dividers (accent background)
- `invert` — dark content slides for emphasis
- (no class) — standard content slide with accent bar at top

**Design rules (from slide-design-principles.md):**
- ≤30 words on non-code slides. If more, split or visualize.
- Speaker notes go in HTML comments: `<!-- This is a note -->`
- Slides are visual anchors, not documentation. Notes carry depth.

### Step 3: Generate Output

From the repo root:

```powershell
# HTML (for preview / web hosting)
marp --theme-set .github/skills/marp/themes/ --html true -o output.html input.md

# PPTX (for PowerPoint polishing)
marp --theme-set .github/skills/marp/themes/ --html true --pptx -o output.pptx input.md

# PDF (for sharing)
marp --theme-set .github/skills/marp/themes/ --html true --pdf -o output.pdf input.md
```

**Shorthand** from the skill directory:
```powershell
cd .github/skills/marp
marp --theme-set themes/ --html true --pptx -o ../../outbox/deck.pptx input.md
```

### Step 4: Polish (if needed)

For conference-quality decks, open the PPTX in PowerPoint and:
1. Add morph transitions (50-60% of slides)
2. Name persistent shapes with `!!` prefix
3. Swap emoji/text labels for SVG icons
4. Apply tool-chrome layouts if needed
5. Stage contrast pass (dark backgrounds + light text for projectors)

## Theme Customization

Themes are standard CSS. Key pattern:

```css
/* @theme my-theme */
@import 'default';

:root {
  --primary: #008575;
  --secondary: #243A5E;
}

section { background-color: #FFFDF9; }
section.lead { background: linear-gradient(135deg, ...); }
h1 { color: var(--primary); border-bottom: 3px solid var(--primary); }
```

The `/* @theme name */` comment on line 1 is required — it registers the theme name for use in frontmatter.

## VS Code Integration

Install [Marp for VS Code](https://marketplace.visualstudio.com/items?itemName=marp-team.marp-vscode) for live preview while editing. Add to `.vscode/settings.json`:

```json
{
  "markdown.marp.themes": [
    ".github/skills/marp/themes/fabric.css",
    ".github/skills/marp/themes/developer.css",
    ".github/skills/marp/themes/creative.css"
  ]
}
```

## Relationship to Other Skills

| Need | Tool | Why |
|------|------|-----|
| Content authoring (fast) | **MARP** (this skill) | Markdown-native, trivial for Perry to generate |
| Pixel-perfect PPTX | `pptx` skill (html2pptx) | Full spatial control, `!!` naming |
| Live presenting | Deckio | Hot reload, JSX+CSS |
| Diagrams | Mermaid / Excalidraw | Embed PNGs or inline in MARP via plugins |

**MARP replaces html2pptx for the content-drafting phase.** PowerPoint remains the finishing tool.

## File Structure

```
.github/skills/marp/
├── SKILL.md          # This file
├── .marprc.yml       # Default MARP config
├── themes/
│   ├── fabric.css    # Fabric / Capacity
│   ├── developer.css # Power BI / Dev Tools
│   └── creative.css  # Creative / AI / General
└── examples/
    └── fabric-capacity-demo.md  # Working example
```

## Smoke Test

**Quick verify:**
```powershell
cd .github/skills/marp
marp --theme-set themes/ --html true -o examples/test.html examples/fabric-capacity-demo.md
# Should produce examples/test.html without errors
```

**Full verify:**
```powershell
marp --theme-set themes/ --html true --pptx -o examples/test.pptx examples/fabric-capacity-demo.md
# Should produce 10-slide PPTX at ~2MB
```
