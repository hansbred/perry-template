# Inbox

Drop notes, emails, screenshots, documents — anything. Run `#process-inbox` and Perry routes content to the right places.

## How to Use

1. Drop files here (markdown notes, images, PDFs, Office docs, etc.)
2. Run `#process-inbox`
3. Perry reads, categorizes, and routes to knowledge/, reference/, sessions/, or state/
4. Processed files move to `inbox/processed/`

## Optional: Email Integration

You can set up automated email forwarding to this folder:
- **Power Automate:** Create a flow that saves selected emails as JSON files to a synced folder, then add sync logic to `.github/scripts/startup.ps1`
- **Manual:** Forward important emails to yourself, save as .eml or .txt, drop here

## What Goes Here

- Raw meeting notes (voice-to-text dumps welcome)
- Email exports
- Screenshots and images
- PDFs and Office documents
- Any unstructured content you want Perry to process
