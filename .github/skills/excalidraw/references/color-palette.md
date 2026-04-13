# Color Palette

**Single source of truth for all colors.** Edit this file to change the visual brand of all diagrams.

Customize the colors below to match your brand identity.

---

## Shape Colors (Semantic)

Colors encode meaning, not decoration. Each semantic purpose has a fill/stroke pair.

| Semantic Purpose | Fill | Stroke |
|------------------|------|--------|
| Primary/Neutral | `#4A90D9` | `#1B3A5C` |
| Secondary | `#6BB5E0` | `#1B3A5C` |
| Tertiary | `#A8D5F2` | `#1B3A5C` |
| Start/Trigger | `#C8E6C9` | `#2E7D32` |
| End/Success | `#A5D6A7` | `#1B5E20` |
| Warning/Reset | `#FFCDD2` | `#C62828` |
| Decision | `#FFF9C4` | `#F57F17` |
| AI/LLM | `#D1C4E9` | `#4527A0` |
| Inactive/Disabled | `#E8EAF6` | `#283593` (use dashed stroke) |
| Error | `#FFCDD2` | `#B71C1C` |

**Rule**: Always pair a darker stroke with a lighter fill for contrast.

---

## Text Colors (Hierarchy)

Use color on free-floating text to create visual hierarchy without containers.

| Level | Color | Use For |
|-------|-------|---------|
| Title | `#1565C0` | Section headings, major labels |
| Subtitle | `#1976D2` | Subheadings, secondary labels |
| Body/Detail | `#546E7A` | Descriptions, annotations, metadata |
| On light fills | `#263238` | Text inside light-colored shapes |
| On dark fills | `#FFFFFF` | Text inside dark-colored shapes |

---

## Evidence Artifact Colors

Used for code snippets, data examples, and other concrete evidence inside technical diagrams.

| Artifact | Background | Text Color |
|----------|-----------|------------|
| Code snippet | `#1E293B` | Syntax-colored (language-appropriate) |
| JSON/data example | `#1E293B` | `#4CAF50` (green) |

---

## Default Stroke & Line Colors

| Element | Color |
|---------|-------|
| Arrows | Use the stroke color of the source element's semantic purpose |
| Structural lines (dividers, trees, timelines) | Primary stroke (`#1B3A5C`) or Slate (`#546E7A`) |
| Marker dots (fill + stroke) | Primary fill (`#4A90D9`) |

---

## Background

| Property | Value |
|----------|-------|
| Canvas background | `#FFFFFF` |
