"""
Customer folder auditor — checks structure against .github/conventions/customer-folders.md

Checks per customer folder:
1. All files listed in README.md (must-reads, maps, or unmapped)
2. README has Must-Reads and Maps sections
3. Must-read files exist and total < 5KB
4. Filenames follow YYYY-MM-DD-name.md convention (except README.md)
5. No subfolders (flat structure)
6. Internal links between files in the folder resolve
7. All non-context files appear in at least one map

Usage: python .github/scripts/audit-customer-folders.py [--fix]
"""

import os
import re
import sys
from pathlib import Path

CUSTOMERS_DIR = Path("reference/customers")
TIMESTAMP_RE = re.compile(r"^\d{4}-\d{2}-\d{2}-.+\.md$")
LINK_RE = re.compile(r"\[.*?\]\(([^)]+)\)")
MAX_CONTEXT_KB = 5


def find_section_files(readme_text: str, section_name: str) -> list[str]:
    """Extract filenames referenced in a README section."""
    files = []
    in_section = False
    for line in readme_text.splitlines():
        if line.strip().startswith("## ") or line.strip().startswith("# "):
            in_section = section_name.lower() in line.lower()
            continue
        if in_section:
            links = LINK_RE.findall(line)
            for link in links:
                if not link.startswith("http") and not link.startswith(".."):
                    files.append(link.split("/")[-1])
    return files


def audit_customer(folder: Path) -> list[str]:
    """Audit a single customer folder. Returns list of findings."""
    findings = []
    name = folder.name

    # Check README exists
    readme_path = folder / "README.md"
    if not readme_path.exists():
        findings.append(f"[{name}] CRITICAL: No README.md")
        return findings

    readme_text = readme_path.read_text(encoding="utf-8")

    # Check for subfolders
    subfolders = [d for d in folder.iterdir() if d.is_dir()]
    if subfolders:
        for sf in subfolders:
            findings.append(f"[{name}] STRUCTURE: Subfolder '{sf.name}/' exists — should be flat")

    # Get all .md files (excluding README)
    all_files = [f.name for f in folder.glob("*.md") if f.name != "README.md"]

    # Check timestamp naming
    for fname in all_files:
        if not TIMESTAMP_RE.match(fname):
            findings.append(f"[{name}] NAMING: '{fname}' missing timestamp prefix (YYYY-MM-DD-name.md)")

    # Check README sections
    has_must_reads = bool(re.search(r"##\s+Must-Reads", readme_text, re.IGNORECASE))
    has_maps = bool(re.search(r"##\s+Maps", readme_text, re.IGNORECASE))
    has_unmapped = bool(re.search(r"##\s+Unmapped", readme_text, re.IGNORECASE))

    if not has_must_reads:
        findings.append(f"[{name}] STRUCTURE: README missing '## Must-Reads' section")
    if not has_maps:
        findings.append(f"[{name}] STRUCTURE: README missing '## Maps' section")

    # Check all files appear in README (directly or via maps)
    readme_referenced = set()
    for link in LINK_RE.findall(readme_text):
        if not link.startswith("http") and not link.startswith(".."):
            readme_referenced.add(link.split("/")[-1])

    # Also collect files referenced in maps (transitive coverage)
    map_files_list = find_section_files(readme_text, "Maps")
    map_covered = set()
    for mf in map_files_list:
        mf_path = folder / mf
        if mf_path.exists():
            map_text = mf_path.read_text(encoding="utf-8")
            for link in LINK_RE.findall(map_text):
                if not link.startswith("http") and not link.startswith(".."):
                    map_covered.add(link.split("/")[-1])

    all_covered = readme_referenced | map_covered
    for fname in all_files:
        if fname not in all_covered:
            findings.append(f"[{name}] ORPHAN: '{fname}' not referenced in README.md or any map")

    # Check must-reads total size
    must_read_files = find_section_files(readme_text, "Must-Reads")
    total_kb = 0
    for mf in must_read_files:
        mf_path = folder / mf
        if mf_path.exists():
            total_kb += mf_path.stat().st_size / 1024
        else:
            findings.append(f"[{name}] BROKEN: Must-read '{mf}' listed but doesn't exist")
    if total_kb > MAX_CONTEXT_KB:
        findings.append(f"[{name}] SIZE: Must-reads total {total_kb:.1f}KB (budget: {MAX_CONTEXT_KB}KB)")

    # Check map coverage — every non-must-read, non-map file should appear in at least one map
    unmapped_listed = set(find_section_files(readme_text, "Unmapped"))
    must_read_set = set(must_read_files)
    map_file_set = set(map_files_list)

    for fname in all_files:
        if fname in must_read_set or fname in map_file_set or fname in unmapped_listed:
            continue
        if fname not in map_covered:
            findings.append(f"[{name}] UNMAPPED: '{fname}' not in any map or Unmapped section")

    # Check internal links resolve
    for md_file in folder.glob("*.md"):
        text = md_file.read_text(encoding="utf-8")
        for link in LINK_RE.findall(text):
            if link.startswith("http") or link.startswith("#"):
                continue
            target = (md_file.parent / link).resolve()
            if not target.exists():
                findings.append(f"[{name}] LINK: '{md_file.name}' → '{link}' — target not found")

    return findings


def main():
    if not CUSTOMERS_DIR.exists():
        print(f"ERROR: {CUSTOMERS_DIR} not found. Run from repo root.")
        sys.exit(1)

    all_findings = []
    customer_dirs = sorted([d for d in CUSTOMERS_DIR.iterdir() if d.is_dir()])

    for cdir in customer_dirs:
        findings = audit_customer(cdir)
        all_findings.extend(findings)

    if not all_findings:
        print("✅ All customer folders pass audit.")
    else:
        print(f"Found {len(all_findings)} issue(s):\n")
        current_customer = None
        for f in sorted(all_findings):
            customer = f.split("]")[0].strip("[")
            if customer != current_customer:
                print(f"\n--- {customer} ---")
                current_customer = customer
            print(f"  {f}")

    print(f"\n{'─' * 40}")
    print(f"Audited {len(customer_dirs)} customer folders")
    print(f"Convention: .github/conventions/customer-folders.md")

    return 1 if all_findings else 0


if __name__ == "__main__":
    sys.exit(main())
