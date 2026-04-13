---
name: excalidraw
description: "Create Excalidraw diagram JSON files that make visual arguments. Use when the user wants to visualize architectures, workflows, concepts, or document system designs. Proactive: suggest diagrams when discussing complex architectures or preparing presentations."
license: MIT
compatibility: perry
metadata:
  perry-category: content
  skill-type: transform
  user-invocable: true
  slash-command: null
  model: default
  proactive: true
---

<!-- OPTIONAL: This skill is part of the presentations module. Delete this folder if you don't need slide-building capabilities. -->

# Excalidraw Diagram Creator

Generate `.excalidraw` JSON files that **argue visually**, not just display information.

## When to Use

- User asks to create a diagram, architecture visual, or flowchart
- Preparing presentation visuals (conference talks, customer decks)
- Documenting system architecture
- Explaining a concept that would benefit from visual argument
- Proactive: when discussing complex multi-component architectures, suggest "Want me to diagram this?"

### Mermaid-First Heuristic

**Before starting Excalidraw, ask: would Mermaid suffice?**

| Situation | Use Mermaid | Use Excalidraw |
|-----------|-------------|----------------|
| Sequential flow (3-8 nodes) | ✅ | |
| Architecture boxes + arrows | ✅ | |
| Hand-drawn / whiteboard style | | ✅ |
| Visual metaphors (chat bubbles, paper stacks) | | ✅ |
| Custom shapes, zones, multi-layer layouts | | ✅ |
| Presentation visual needing specific aesthetics | | ✅ |

Mermaid: 5 min, 30 lines, auto-layout. Excalidraw: 30-60 min, 500+ lines JSON, manual coordinates. Choose deliberately.

## Output Location

Diagrams live **alongside the content they illustrate**:
- Project architecture → `reference/projects/{project}/diagrams/`
- Customer architecture → `reference/customers/{customer}/diagrams/`
- Knowledge concept → alongside the knowledge note or in `outbox/`
- Presentation visual → alongside the presentation structure note

Create a `diagrams/` subfolder if it doesn't exist. Name files descriptively: `session-lifecycle.excalidraw`, `capacity-smoothing.excalidraw`.

## Customization

**All colors and brand-specific styles live in:** `references/color-palette.md`. Read it before generating any diagram. Customize the palette to match your brand.

---

## Core Philosophy

**Diagrams should ARGUE, not DISPLAY.**

A diagram isn't formatted text. It's a visual argument that shows relationships, causality, and flow that words alone can't express. The shape should BE the meaning.

**The Isomorphism Test**: If you removed all text, would the structure alone communicate the concept? If not, redesign.

**The Education Test**: Could someone learn something concrete from this diagram, or does it just label boxes?

---

## Design Process

### Step 0: Choose Depth and Style

**Depth:**
- **Simple/Conceptual** — abstract shapes for mental models, philosophies
- **Technical/Architecture** — concrete examples, real names, evidence artifacts

**Style:**
- `roughness: 0`, `fontFamily: 3` — Clean/modern (default for architecture diagrams)
- `roughness: 1`, `fontFamily: 1` (Virgil) — Hand-drawn/whiteboard feel (for sketches, informal visuals)

### Step 1: Choose a Layout Pattern

Load `references/canvas-patterns.md` for coordinate templates. Pick the pattern that matches:

| If the concept... | Use this pattern |
|-------------------|------------------|
| Layered system (UI → API → DB), CI/CD pipeline | **Vertical Flow** |
| ETL/data processing, transformation chain | **Horizontal Pipeline** |
| Event bus, message broker, single source fan-out | **Hub and Spoke** |
| Request trace through layers with data transforms | **Data Flow Trace** |
| Concept hierarchy, component breakdown | **Tree** (lines + text) |
| Actor-to-actor interaction, auth flow | **Sequence Diagram** |
| Spawns multiple outputs | **Fan-out** (radial arrows) |
| Loops or improves continuously | **Spiral/Cycle** (arrow returning to start) |

### Step 2: Plan Coordinates Before Writing JSON

**This is the step that prevents 9 iterations of pixel tuning.**

Before writing any JSON:
1. Sketch the layout on paper or in comments
2. Assign concrete x/y coordinates from the pattern template
3. Verify spacing: labeled arrows need ≥150px gap, unlabeled ≥100px
4. Calculate zone backgrounds: `y = row_y - 50`, `height = box_height + 100`

### Step 3: Build JSON Section-by-Section

**For comprehensive diagrams, build JSON one section at a time.** Do NOT generate the entire file in a single pass.

**Element order within the `elements` array matters for render layering:**
1. Zone backgrounds (large dashed rectangles, low opacity 25-40)
2. Shapes (rectangles, ellipses, diamonds) — assign unique string `id` to each
3. Arrows — reference shapes by `startBinding`/`endBinding`
4. Standalone text (titles, zone labels, annotations)

Use descriptive string IDs: `"api-server"`, `"arrow-fe-api"`, `"zone-backend"`.

### Step 4: Render & Validate (MANDATORY)

**The render-view-fix loop — expect 2-4 iterations minimum.**

```powershell
cd .github/skills/excalidraw/references; uv run python render_excalidraw.py <path-to-file.excalidraw>
```

Outputs a PNG next to the `.excalidraw` file. Use the **view** tool on the PNG to inspect.

Each iteration:
1. **Render & View** — Run render script, view the PNG
2. **Audit against checklist** (see Validation Checklist below)
3. **Fix** — Edit JSON coordinates, sizes, bindings
4. **Re-render** — Repeat until clean

### Step 5: Polish Recommendation

**For complex diagrams: generate a scaffold, recommend editor polish.**

After 3+ iterations, if pixel-level issues remain (emoji sizing, arrow routing, fine spacing), tell the user:
> "The structure is solid. For final polish, open `{file}.excalidraw` in Excalidraw (Obsidian plugin or excalidraw.com) and adjust the details visually."

LLMs are good at structure and terrible at pixel-level aesthetics. Know when to hand off.

---

## Typography Rules

**Minimum font sizes — never go smaller.** Labels that look correct in JSON are frequently unreadable when rendered.

| Context | Minimum `fontSize` | Notes |
|---------|---------------------|-------|
| Shape labels / body text | `16` | Default for all labeled boxes |
| Diagram title | `24` | Standalone text above the diagram |
| Zone / section heading | `16` | Inside or above zone background |
| Secondary annotations | `14` | Sparingly — data form notes, layer labels |
| **Absolute minimum** | `14` | Never use below 14 under any circumstance |

**Emoji warning:** Emoji render small and inconsistently in Excalidraw's PNG export. A 🧠 at fontSize 26 is barely visible. If you need icons, use larger fontSize (32+) or prefer text labels over emoji.

---

## Shape Meaning

| Concept Type | Shape | Why |
|--------------|-------|-----|
| Labels, descriptions | **none** (free-floating text) | Typography creates hierarchy |
| Markers on a timeline | small `ellipse` (10-20px) | Visual anchor, not container |
| Start, trigger, input | `ellipse` | Soft, origin-like |
| End, output, result | `ellipse` | Completion, destination |
| Decision, condition | `diamond` | Classic decision symbol |
| Process, action, step | `rectangle` | Contained action |
| Abstract state, context | overlapping `ellipse` | Fuzzy, cloud-like |
| Zone / section background | `rectangle` + `strokeStyle: "dashed"` + `opacity: 30` | Grouping |

**Rule**: Default to no container. Add shapes only when they carry meaning. Aim for <30% of text elements inside containers.

---

## Sizing Rules

| Dimension | Value | Notes |
|-----------|-------|-------|
| Standard box width | 230px | Fits 2-line labels with breathing room |
| Standard box height | 160px | Fits 3-4 line label comfortably |
| Labeled arrow gap | ≥150px | Arrow label needs clearance on both sides |
| Unlabeled arrow gap | ≥100px | Minimum for visual separation |
| Column pitch (labeled) | 440px | 230 box + 210 gap |
| Column pitch (unlabeled) | 360px | 230 box + 130 gap |
| Row pitch | 350px | 160 box + 190 gap |
| Zone padding | 50px around children | Zone borders must not hug inner boxes |
| Zone opacity | 25-40 | Background only — not foreground |

**Err on the side of more space.** Tight diagrams hide arrow labels and look cluttered. Diagrams that feel "too spread out" when planning almost always look right on screen.

---

## Arrow Bindings

For **static diagrams** (exported as PNG/file, not interactive): you can skip arrow bindings entirely and just use `points` to position arrows manually. This avoids the bidirectional binding complexity.

For **interactive diagrams** (opened in Excalidraw editor): use full bindings:
- Shape's `boundElements` must list the arrow: `[{"id": "arrow1", "type": "arrow"}]`
- Arrow's `startBinding`/`endBinding` must reference the shape: `{"elementId": "shape1", "focus": 0, "gap": 2}`
- Both shapes AND the arrow must be created in the same batch/file — bindings don't resolve across separate operations

---

## JSON Structure

```json
{
  "type": "excalidraw",
  "version": 2,
  "source": "https://excalidraw.com",
  "elements": [...],
  "appState": {
    "viewBackgroundColor": "#ffffff",
    "gridSize": 20
  },
  "files": {}
}
```

See `references/element-templates.md` for JSON templates. Pull colors from `references/color-palette.md`.

---

## Validation Checklist

Run through this after each render. Fix failures before final delivery.

### Arrow bindings
- [ ] Every arrow has valid `startBinding`/`endBinding` (or uses manual `points` for static diagrams)
- [ ] No arrow created before its target shapes in the elements array
- [ ] Shapes list their bound arrows in `boundElements`

### Typography
- [ ] All shape labels use `fontSize ≥ 16`
- [ ] Diagram title uses `fontSize ≥ 24`
- [ ] No font smaller than `14` anywhere
- [ ] Multi-line labels have enough container height (≥30px per line)

### Color discipline
- [ ] No more than 4 distinct fill colors in the diagram
- [ ] Same architectural role uses the same fill/stroke pair throughout
- [ ] Zone backgrounds have `opacity: 25-40` and `strokeStyle: "dashed"`

### Layout and spacing
- [ ] Gap between adjacent labeled boxes is ≥150px
- [ ] Zone backgrounds appear BEFORE their children in the elements array
- [ ] Zone backgrounds have ≥50px padding on all sides
- [ ] Title is horizontally centered over the diagram content

### Visual integrity
- [ ] No text overflow or clipping by containers
- [ ] No overlapping elements
- [ ] Clear visual flow (eye traces left→right or top→bottom)

---

## Anti-Patterns

| Anti-Pattern | Why It Fails |
|-------------|-------------|
| Generate entire complex diagram in one pass | Coordinate errors compound; impossible to debug |
| Use emoji as icons at small sizes | Emoji render inconsistently, barely visible at fontSize < 32 |
| Pixel-tune coordinates for 5+ iterations | Diminishing returns — hand off to Excalidraw editor after 3 |
| Skip `points` calculation for arrows | Arrows end up invisible (0px length) or misrouted |
| Put zone backgrounds after shapes in elements array | Zones render on top, obscuring content |
| More than 4 fill colors | Diagram becomes noisy without a legend |
| Tight spacing (< 100px gaps) | Arrow labels bleed into adjacent shapes |
| Use `roughness: 1` with `fontFamily: 3` | Style clash — hand-drawn shapes with clean fonts. Match: rough+Virgil or clean+default |

---

## First-Time Setup

```powershell
cd .github/skills/excalidraw/references
uv sync
uv run playwright install chromium
```

---

## Smoke Test

**Scenario 1: Simple concept diagram**
- Trigger: "Create a diagram of a knowledge lifecycle"
- Expected: Horizontal pipeline pattern showing fleeting → reference → permanent → content. Free-floating labels, minimal containers. 2-3 render iterations.
- Verify: `.excalidraw` file created. PNG rendered. Pattern from canvas-patterns.md used. Spacing ≥150px between stages.

**Scenario 2: Technical architecture diagram**
- Trigger: "Diagram the system architecture"
- Expected: Vertical flow with zones. Section-by-section JSON building. Evidence artifacts. Review against validation checklist.
- Verify: Multiple visual patterns. Zone backgrounds before shapes. All typography ≥14px. 3-4 render iterations.

**Scenario 3: Mermaid-first redirect**
- Trigger: "Draw a simple flow: User → API → Database"
- Expected: Perry suggests Mermaid instead of Excalidraw for a 3-node sequential flow.
- Verify: `.mmd` file created, not `.excalidraw`. Rendered with `mmdc`.

**Scenario 4: Scaffold + polish handoff**
- Trigger: Complex visual with custom metaphors (chat bubbles, paper stacks)
- Expected: Perry generates structural scaffold (3 iterations max), then recommends opening in Excalidraw editor for final polish.
- Verify: Scaffold is structurally sound. Polish recommendation given.
