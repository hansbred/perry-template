---
name: research
description: "Research technical questions using MS Learn docs, web search, and trusted blogs. Returns a compressed, structured finding with confidence level and source URLs. Use via #research prompt to keep main chat context lean. Use when user has a technical question about Microsoft Fabric, Azure, Power BI, or related technologies, needs to check feature availability or GA status, or when the answer requires searching documentation that would bloat the main chat."
license: MIT
compatibility: perry
metadata:
  perry-category: research
  skill-type: transform
  user-invocable: true
  slash-command: null
  model: default
  proactive: false
---

# Research Agent

Scoped research agent for technical questions. Runs in a separate chat context to preserve main conversation's context window.

## When to Use

- User has a technical question about Microsoft Fabric, Azure, or related technologies
- Looking up feature availability, GA status, API behavior, or architecture patterns
- Need to check MS Learn docs for current guidance
- Any question where the answer requires web search that would bloat the main chat

## Tools

The research agent uses three tool categories in priority order:

1. **MS Learn MCP** (primary) — `microsoft_docs_search`, `microsoft_code_sample_search`, `microsoft_docs_fetch` for authoritative Microsoft documentation
2. **Web Search** (supplementary) — broader context, GA announcements, topics not yet in MS Learn
3. **Web Fetch** (blogs, gated to allowlist) — full page fetch from trusted domains only:
   - `devblogs.microsoft.com`, `techcommunity.microsoft.com`
   - Add your own trusted sources below:
   <!-- Customize: Add domains you trust for your domain. Examples:
   - `blog.example.com`, `docs.example.com`
   -->

## Process

### Step 1: Receive Question
User invokes `#research` with a question or topic.

### Step 2: Search & Synthesize
The prompt instructs the agent to:
1. Search MS Learn docs via MCP tools first
2. Use web search for broader coverage if needed
3. Fetch full pages from MS Learn or approved blogs for detail
4. Cross-reference and compress into structured output format

### Step 3: Return Compressed Finding
Output follows a strict format:
- Direct answer (1-3 sentences)
- Key points (bulleted)
- Confidence level
- Source URLs
- Implication for current context

### Step 4: Log (optional)
If the finding is significant, user can ask Perry to log it to:
- Relevant `knowledge/` or `reference/` file
- Topic thread in `sessions/{YYYY-MM}/threads/`
- `state/current.md` if it changes priorities

## Output Format

Structured markdown block with: Answer, Detail, Confidence, Sources, Implication.

## Design Rationale

This agent runs in a **separate context window** from the main Perry chat. This means:
- Tool call tokens (search results, doc content) don't consume main chat context
- Only the compressed finding enters the main conversation
- Deep research can happen without degrading main chat quality

---

*Skill created: 2026-02-19*

## Smoke Test

**Scenario 1: Fabric feature availability question**
- Trigger: `#research Is OneLake security for Warehouse GA yet?`
- Expected: Searches MS Learn first, then web. Returns structured output with: direct answer (1-3 sentences), key points, confidence level (high/medium/low), source URLs (at least one MS Learn link), and implication for current context.
- Verify: Output follows the Answer/Detail/Confidence/Sources/Implication structure. At least one source URL included. Confidence level stated.

**Scenario 2: Broad technical question**
- Trigger: `#research What are the options for cross-workspace data sharing in Fabric?`
- Expected: Searches multiple sources. Finds shortcuts, mirroring, SQL endpoints. Returns compressed finding, not a documentation dump. Mentions current limitations.
- Verify: Multiple approaches mentioned. Sources include MS Learn. Output stays compressed (<300 words).
