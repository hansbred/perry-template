---
name: pptx
description: "Presentation creation, editing, and analysis. When Perry needs to work with presentations (.pptx files) for: (1) Creating new presentations, (2) Modifying or editing content, (3) Working with layouts, (4) Adding comments or speaker notes, or any other presentation tasks"
license: Proprietary (Anthropic)
metadata:
  skill-type: integration
---

<!-- OPTIONAL: This skill is part of the presentations module. Delete this folder if you don't need slide-building capabilities. -->

# PPTX Creation, Editing, and Analysis

> **⚠️ License Notice**: The full pptx skill (including OOXML tools, html2pptx workflow, scripts, and schemas) is provided by Anthropic under a proprietary license that does not permit redistribution. This placeholder documents what the skill does so you can install it from the official source.

## What This Skill Provides

When fully installed, this skill enables:
- **Reading presentations**: Text extraction via markitdown, raw XML access for comments/notes/layouts
- **Creating new presentations**: HTML-to-PPTX workflow with accurate positioning via html2pptx
- **Editing existing presentations**: OOXML unpack/edit/validate/pack workflow
- **Template-based creation**: Duplicate, rearrange, and replace content in template slides
- **Visual validation**: Thumbnail generation and inspection

## Installation

This skill ships with Claude's built-in capabilities. When using Claude (Anthropic), the pptx skill is automatically available. The skill files include:

- `SKILL.md` — Full workflow documentation
- `ooxml.md` — Office Open XML technical reference
- `html2pptx.md` — HTML-to-PPTX conversion guide
- `LICENSE.txt` — Anthropic license terms
- `ooxml/scripts/` — Pack, unpack, validate tools
- `ooxml/schemas/` — XML schema references
- `scripts/` — html2pptx.js, thumbnail.py, inventory.py, rearrange.py, replace.py

## Usage Without Full Skill

Even without the full skill installed, Perry can still:
1. Use `python -m markitdown file.pptx` for basic text extraction
2. Work with presentations via the `presentations` orchestrator skill
3. Create simple presentations using python-pptx directly

For full OOXML editing and html2pptx workflows, install the complete skill from Anthropic's official distribution.
