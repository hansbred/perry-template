---
name: process-inbox
description: "Process ANY file from inbox/ folder — notes, emails, images, PDFs, Office docs, anything. Routes to correct locations (session logs, knowledge/, reference/customers/, state/), updates indices, and cleans up processed files. Use when user types #process-inbox or when unprocessed files are detected in inbox/ at session start. Excludes calendar.json (handled by startup script)."
license: MIT
compatibility: perry
metadata:
  perry-category: session
  skill-type: integration
  user-invocable: true
  slash-command: /process-inbox
  model: default
  proactive: false
---

# Process Inbox Skill

Process ANY file dropped in `inbox/` and route content to the correct Perry locations. The inbox is a universal drop zone — markdown notes, emails, screenshots, PDFs, Office docs, whatever. Perry handles it.

## When to Use

- When user types `/process-inbox` or `#process-inbox`
- At session start if unprocessed files exist in `inbox/`
- When user says "process my notes" or similar

## Process

### Step 0: Check for External Sync (Optional)

If you've configured an external sync source in `.github/scripts/startup.ps1`, files will already be synced to inbox/ at session start. If not, ensure files are manually placed in `inbox/` before processing.

### Step 1: Scan Inbox

```
List ALL files in inbox/ excluding README.md and calendar.json (handled by startup script).
```

Supported file types — handle anything, categorize by how to read it:

| Category | Extensions | How to read |
|----------|-----------|-------------|
| Text notes | `.md`, `.txt` | Direct read |
| Email exports | `email-*.json` | Parse JSON (PA format — see below) |
| Raw email | `.eml` | Parse headers + decode body |
| Images | `.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, `.bmp` | Use `view` tool (returns image for visual inspection) |
| Office docs | `.docx`, `.xlsx`, `.pptx` | PowerShell extraction (see below) |
| PDF | `.pdf` | PowerShell text extraction (see below) |
| Other | anything else | Log metadata, flag for manual review |

If no files found → "Inbox is empty. Nothing to process."

### Step 2: Read All Unprocessed Files

Read each file using the appropriate method for its type. Build a mental model of what's in there:
- Meeting notes (who, what, when, decisions, actions)
- Observations / reflections
- Ideas or research notes
- Action items or reminders
- Customer-specific content
- Personal/career content
- Visual references (screenshots, diagrams, photos)

#### Text notes (`.md`, `.txt`)
Direct read. Parse generously — raw voice-to-text dumps are expected.

#### Email files (`email-*.json`)
Raw JSON from Power Automate. PA flattens the structure — fields are simple strings:
- `from` — sender email address
- `toRecipients` / `ccRecipients` — semicolon-separated emails
- `subject`, `receivedDateTime`, `body` (HTML), `bodyPreview` (plain text)
- `importance`, `hasAttachments`, `conversationId`

Parse to extract routing hints: sender domain → customer, subject → topic context.

#### EML files (`.eml`)
Raw email files dropped manually. Parse with PowerShell:
- `Get-Content -LiteralPath` (brackets in filenames need escaping)
- Headers: From, To, Cc, Subject, Date
- Body: typically base64-encoded, find `Content-Type: text/plain` block

#### Images (`.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, `.bmp`)
Use the `view` tool — it returns image data for visual inspection. Then:
1. **Describe what you see** — screenshot, architecture diagram, whiteboard photo, error message, chat excerpt, etc.
2. **Extract routing hints** — customer logos, product names, attendee names, dates, error codes
3. **Transcribe any visible text** — especially from screenshots of emails, chats, or errors
4. If clear customer/topic context → route description + image reference to the relevant file
5. If unclear → log description in session log, keep image in `inbox/processed/`

#### Office documents (`.docx`, `.xlsx`, `.pptx`)
Extract text using PowerShell (they're ZIP files with XML inside):
- **DOCX**: read `word/document.xml`, extract `w:t` nodes
- **PPTX**: read `ppt/slides/slide*.xml`, extract text nodes (or use the PPTX skill)
- **XLSX**: read `xl/sharedStrings.xml` for a quick content scan

#### PDF files (`.pdf`)
Attempt text extraction. If text is sparse (scanned PDF), note it as image-based and flag for manual review.

#### Unknown file types
Log file metadata (name, size, date modified) in the session log:
```markdown
- unknown file in inbox: `{filename}` ({size}) — needs manual review
```

### Step 3: Confirm Understanding

Present a summary to the user with confidence indicators:

```
Found {N} inbox file(s). Here's what I'm seeing:

1. **{date}**: Meeting notes for {customer/topic} — {brief description} [✅ high confidence]
2. **{date}**: Email from {sender} about {subject} — may relate to {customer} [⚠️ medium — routing to session log only]
3. **{date}**: Observation about {topic} [✅ high confidence]

Routing plan:
- Meeting notes → session log + customer files
- Email → session log (flagged for review)
- Actions → state/todos.md
- Insights → knowledge/ (if reusable) or reference/ (if specific)

Anything I'm misreading?
```

Wait for confirmation before proceeding. If the user says "just do it" or similar, proceed without further confirmation.

### Step 4: Route Content

For each piece of content, apply the standard Perry conventions:

#### Meeting Notes
1. Append to `sessions/{YYYY-MM}/{date}.md` using standard session log format (Topics, Decisions, Actions, Files Changed)
2. Update relevant customer/project files (e.g., topic logs, stakeholder lists, context files)
3. Update `state/todos.md` with any action items

#### Decisions
1. Add to relevant customer `decisions.md` or project file
2. Cross-reference in session log

#### Observations / Insights
- If reusable across customers → `knowledge/{topic}.md`
- If customer-specific → `reference/customers/{customer}/{topic}.md`
- If personal/career → `reference/projects/career/`

#### Action Items
1. Add to `state/todos.md` in the appropriate section (Today, This Week, Customer-Parked)
2. Include enough context that the item can be acted on without going back to the original note

#### Email Imports (`email-*.json`)

Route based on content analysis, applying the **confidence threshold** (see below):
1. **Identify customer** — match sender domain, recipient names, or content keywords to known customers (check `reference/customers/README.md`)
2. **Extract actions** — any requests, follow-ups, or commitments → `state/todos.md`
3. **Extract decisions** — confirmed decisions or agreements → customer decisions file
4. **Meeting context** — if email relates to an upcoming/past meeting, cross-reference with session logs
5. **FYI/informational** — summarize key points in session log entry
6. Always note the original email metadata (from, date, subject) when routing to other files for traceability

### Routing Confidence Model

Not all content maps cleanly to a customer or topic. Apply a confidence threshold before routing:

**High confidence (≥85%) — route directly:**
- Sender domain matches a known customer (e.g., `@example-customer.com` → that customer)
- Email explicitly names a customer engagement or project
- Content directly continues a known topic thread
- Meeting notes name attendees from a known customer

**Medium confidence (50-85%) — route to session log, flag for review:**
- Content mentions a customer name but sender is Microsoft-internal
- Mixed signals (multiple customers mentioned, unclear which is primary)
- Generic topic that *might* relate to a customer engagement

For medium-confidence items: log the email summary in `sessions/{YYYY-MM}/{date}.md` with a note:
```markdown
- 📧 Email from {sender}: "{subject}" — content may relate to {customer}, parked for review
```
Don't route to customer files. Don't add to customer tracking. Just log it where it's visible and move on.

**Low confidence (<50%) — session log only:**
- Internal Microsoft emails with no clear customer link
- Newsletter-style content, broad announcements
- Personal/career content

Route to session log as informational. No customer file touch.

**Key principle:** Misrouting is worse than under-routing. A summary in the session log is always visible at next session start. Content routed to the wrong customer folder is silently wrong and compounds over time.

**Known customer signals:** Check `reference/customers/README.md` for your current customer list. Build this table as you onboard customers — mapping sender domains and contact names to customer folders improves routing accuracy over time.

### Step 5: Update Indices

For every file created or modified:
- Update the parent folder's `README.md`
- Add/update Related sections with bidirectional links
- Update `state/current.md` if priorities changed

### Step 6: Clean Up Processed Files

All processed files move to `inbox/processed/` — this keeps the inbox clean while preserving originals for reference.

```
Move each processed file to inbox/processed/
```

**Exceptions — never touch:**
- `README.md`
- `calendar.json` (handled by startup script)

### Step 7: Commit

Group changes logically:
- One commit per customer/topic area if multiple topics
- Or one combined commit if it's a single day's notes

Use conventional commit format: `docs: process inbox notes from {date}`

### Step 8: Report

After processing, ALWAYS present a summary report. This is **not optional** — the user needs to see what was in the inbox and what needs action.

The report has two parts:

#### Part 1: What was processed

For each file, give a **one-paragraph summary** of what was in it and where it went. Don't just list filenames — explain the content so the user can decide if they need to dig deeper.

```markdown
## Inbox Report

### 1. {Source description} ({file type}, {date})
{What's in it — 2-3 sentences summarizing the actual content, not just metadata.}
→ Routed to: `{target file(s)}`

### 2. {Source description} ({file type}, {date})
...
```

#### Part 2: Actions & To-Dos

Surface every actionable item. Be action-oriented — **what does this need from the user?** Not just "email about X" but "needs reply", "decision required", "FYI only — no action".

```markdown
### Actions Surfaced

| # | Action | Source | Priority |
|---|--------|--------|----------|
| 1 | {What specifically needs doing} | {Which inbox item} | 🔴 Urgent / 🟡 Normal / ⚪ FYI |
| 2 | ... | ... | ... |

**No action needed:** {list items that are purely informational — ticket closures, FYIs, etc.}
```

If no actions: explicitly say "No actions surfaced — all items were informational."

#### Part 3: Files changed

```markdown
### Files Changed
- `{path1}` — {what changed}
- `{path2}` — {what changed}
```

**Key principle:** The report is the user's decision point. They scan it, decide what goes to their Bullet Journal, and move on. Make it scannable and action-oriented.

## Edge Cases

- **Ambiguous customer reference**: Don't guess. Route to session log with flag: "may relate to {customer A} or {customer B}" — ask at next opportunity.
- **No date on file**: Use the file's name (expected `YYYY-MM-DD.md`) or last modified date
- **Mixed dates in one file**: Split into separate session log entries per date
- **Already-processed content**: If a file in `inbox/` duplicates something already in session logs, delete it and note the skip
- **Very long notes**: Process in chunks, confirming routing after each major section
- **Email with no clear customer**: Route to session log as informational. Don't ask unless there are clear action items that need a home.
- **Email thread (RE:/FW:)**: Focus on the most recent message; note it's part of a thread
- **Calendar file in inbox**: Skip `calendar.json` — handled by startup script
- **Microsoft-internal emails about a customer**: Medium confidence — sender domain is Microsoft, so domain matching doesn't help. Look at content and attendee names. If still unsure, session log only.
- **Screenshots of emails/chats**: Transcribe the visible text, then route based on content — treat like a text note after transcription.
- **Architecture diagrams / whiteboards**: Describe the diagram, note key entities/relationships. Route description to relevant customer/topic file. Keep image in `inbox/processed/` and reference it.
- **Scanned PDFs (no extractable text)**: Log filename + any visible metadata. Flag for manual review — don't guess at content.
- **Office docs**: Extract text and route like a note. If extraction fails, log and flag.
- **Binary/unknown files**: Log metadata in session log, move to `inbox/processed/`, flag for review. Never silently discard.

## Notes

- The inbox is the user's scratch space — never judge the formatting or structure
- Raw voice-to-text dumps are expected — parse generously
- When in doubt about routing, ask. Don't silently drop content.
- At session start (`/start`), check inbox automatically and mention if files are waiting

---

*Skill created: 2026-03-05*

## Smoke Test

**Scenario 1: Process a markdown brain dump**
- Trigger: `#process-inbox` with `inbox/2026-03-10.md` containing mixed customer notes and a half-formed idea.
- Expected: Reads file, identifies customer references with confidence indicators. High-confidence items route to `reference/customers/`. Medium/low route to session log only. Updates README indices. Moves to `inbox/processed/`.
- Verify: Original in `inbox/processed/`. High-confidence content in correct customer dir. Ambiguous content in session log with flag.

**Scenario 2: Email with clear customer domain**
- Trigger: `#process-inbox` with `inbox/email-2026-03-10-customer-update.json` from `contact@example-customer.com`.
- Expected: High confidence (sender @example-customer.com + known name). Routes to customer files. Moves to `inbox/processed/`.
- Verify: Content in `reference/customers/[customer]/`. JSON in `inbox/processed/`. Session log cross-references.

**Scenario 3: Internal Microsoft email about ambiguous customer**
- Trigger: `#process-inbox` with an email from a Microsoft colleague mentioning "the Fabric migration" without naming a specific customer.
- Expected: Medium confidence. Routes to session log only with flag "may relate to [customer A] or [customer B]". Does NOT route to any customer folder.
- Verify: Content only in session log. No customer files touched. Flag visible.

**Scenario 4: Screenshot image**
- Trigger: `#process-inbox` with `inbox/screenshot.png` showing a Teams chat or architecture diagram.
- Expected: Views image, describes content, transcribes visible text. Routes description to relevant customer/topic file if identifiable. Moves PNG to `inbox/processed/`.
- Verify: Description logged. Image preserved in `inbox/processed/`. No content silently dropped.

**Scenario 5: Unknown binary file**
- Trigger: `#process-inbox` with `inbox/export.zip` or similar.
- Expected: Logs file metadata (name, size, date) in session log. Flags for manual review. Moves to `inbox/processed/`.
- Verify: Session log has metadata entry. File in `inbox/processed/`. No crash or silent discard.

## Customization

### Adding Email Integration

To automatically route emails to your inbox:

1. **Power Automate (Microsoft 365):** Create a flow that saves selected emails as JSON to a synced folder. Add sync logic to `.github/scripts/startup.ps1`.
2. **Manual forwarding:** Save emails as .eml or plain text, drop in inbox/.
3. **IMAP/API:** Build a script in `.github/scripts/` to pull from your email provider.

### Building Your Customer Signals Table

As you work with customers, add their signal patterns to the "Known customer signals" section above. Include:
- Email domain patterns (e.g., `@company.com`)
- Key contact names
- Project/engagement names

This improves routing confidence for future inbox processing.
