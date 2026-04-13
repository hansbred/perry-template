# Canvas Layout Patterns

Load during Step 1 (Choose a Layout Pattern) when you need coordinate templates.
Each pattern uses standard box size `230×160` with validated starting coordinates.

---

## Pattern Selection

| Situation | Use |
|-----------|-----|
| Layered system (UI → API → DB), CI/CD pipeline | Vertical Flow |
| ETL/data processing, transformation chain | Horizontal Pipeline |
| Event bus, message broker, single source fan-out | Hub and Spoke |
| Request trace through layers with data transforms | Data Flow Trace |
| Concept hierarchy, system component breakdown | Tree (lines + text) |
| Actor-to-actor interaction, auth flow | Sequence Diagram |

---

## 1. Vertical Flow

**Best for:** Layered architectures, multi-tier systems, data moving top-to-bottom.

```
Title (y = -50, standalone text)

[Zone 1 background: x=0, y=0, height=260]
  [Box A: x=40, y=50]    [Box B: x=480, y=50]    [Box C: x=920, y=50]

[Zone 2 background: x=0, y=350, height=260]
  [Box D: x=40, y=400]   [Box E: x=480, y=400]

[Zone 3 background: x=0, y=700, height=260]
  [Box F: x=240, y=750]
```

**Spacing rules:**
- Column pitch (labeled arrows): **440px** — box 230 + gap 210
- Column pitch (unlabeled arrows): **360px** — box 230 + gap 130
- Row pitch: **350px** — box 160 + gap 190
- Starting columns: x = 40, 480, 920
- Zone background: y = row_y − 50, height = box_height + 100
- Zone width: covers all columns + 60px right padding

---

## 2. Horizontal Pipeline

**Best for:** ETL flows, transformation chains, streaming pipelines.

```
[Source: x=40] ──► [Transform 1: x=480] ──► [Transform 2: x=920] ──► [Output: x=1360]
All boxes at same y=200
```

**Spacing rules:**
- Column pitch: 440px (labeled) or 360px (unlabeled)
- All boxes at the same `y`
- Annotations: place at y ± 200 (above or below the pipeline)
- Stage labels: standalone text at y = main_y + box_height + 30

---

## 3. Hub and Spoke

**Best for:** Event buses, API gateways, anything with one central component connecting to many peers.

```
                    [Consumer A: x=540, y=40]
                            ▲
[Producer: x=40, y=300] ──► [Hub: x=380, y=300] ──► [Consumer B: x=720, y=300]
                            ▼
                    [Consumer C: x=540, y=560]
```

**Coordinates:**
- Hub centre: x=380, y=300
- Top consumer: x = hub_x + (hub_width/2) − 115, y = hub_y − 260
- Bottom consumer: same x, y = hub_y + 260
- Right consumer: x = hub_x + hub_width + 80, same y
- Left producer: x = hub_x − producer_width − 80, same y

---

## 4. Data Flow Trace

**Best for:** Tracing a single parameter/request through architectural layers.

Three-column structure:

```
x ≤ -50        x: 60–360            x: 570+
Layer labels   Centre flow column   Data form annotations
(gray, sm)     (colored boxes)      (orange, sm)
```

**Coordinates:**

| Element | x | y per row | width | height |
|---------|---|-----------|-------|--------|
| Centre flow box | 60 | base + (row × 150) | 300 | 65 |
| Layer label (text) | −200 | aligned to box y | — | fontSize 14 |
| Data form annotation | 570 | aligned to box y | — | fontSize 14 |

---

## 5. Tree (Hierarchy)

**Best for:** File structures, org charts, concept taxonomies.

```
Root label (center top)
    │
    ├── Branch A label
    │       ├── Leaf A1 label
    │       └── Leaf A2 label
    └── Branch B label
            └── Leaf B1 label
```

**Implementation:**
- Use `type: "line"` elements for trunk and branch connectors
- Place `type: "text"` elements (no container) beside each node
- Do NOT use rectangles — the tree reads cleaner without boxes
- Font size: 16px for branches, 14px for leaves

---

## 6. Sequence Diagram

**Best for:** Actor-to-actor interactions, API call chains, auth flows.

```
  Actor A          Actor B          Actor C
  x=100            x=400            x=700
    │                │                │
    │──── req ──────►│                │      y=180
    │                │──── fwd ──────►│      y=260
    │                │◄─── resp ──────│      y=340
    │◄─── resp ──────│                │      y=420
```

**Spacing rules:**
- Column pitch: 300px (narrower than architecture diagrams)
- Message row pitch: 80px
- Lifeline start y: 120 (bottom of actor box + 20px)
- Lifeline end y: last_message_y + 100
- Actor columns: x = 100, 400, 700, 1000 …

**Actor box colours** — use standard component color for the actor's role:
- Human/browser: yellow fill
- Service/API: purple fill
- Database: green fill
- External system: red fill

---

## General Sizing Rules

| Dimension | Value | Notes |
|-----------|-------|-------|
| Standard box width | 230px | Fits 2-line labels |
| Standard box height | 160px | Fits 3-4 lines comfortably |
| Labeled arrow gap | ≥150px | Arrow label needs clearance |
| Unlabeled arrow gap | ≥100px | Minimum visual separation |
| Column pitch (labeled) | 440px | 230 + 210 |
| Column pitch (unlabeled) | 360px | 230 + 130 |
| Row pitch | 350px | 160 + 190 |
| Zone padding | 50px around children | Zones must not hug inner boxes |
| Zone opacity | 25-40 | Background only |

**Err on the side of more space.** Tight diagrams hide arrow labels and look cluttered.
