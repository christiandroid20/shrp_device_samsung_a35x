#!/usr/bin/env python3
"""Collect the SHRP/A35x recovery resources tracked in this repository.

This is an inventory/export tool only. It does not modify recovery images,
change fstab entries, or claim that encryption works on hardware.
"""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
from pathlib import Path

ROOT = Path.cwd()
OUT = ROOT / "out" / "recovery-resource-audit"
EXPORT = OUT / "export"
MAX_FILE_SIZE = 25 * 1024 * 1024

KEY_NAMES = {
    "boardconfig.mk", "device.mk", "androidproducts.mk", "vendorsetup.sh",
    "recovery.fstab", "fstab", "init.recovery.teegris.rc",
}
KEY_SUFFIXES = (".fstab", ".rc", ".prop", ".mk", ".ko", ".conf", ".xml")
RESOURCE_DIR_NAMES = {"resource", "resources", "prebuilt", "recovery"}

def git(*args: str) -> str:
    return subprocess.check_output(["git", *args], text=True).strip()

def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()

def selected(rel: str) -> bool:
    p = Path(rel)
    low = rel.lower()
    names = {part.lower() for part in p.parts}
    return (
        bool(names & RESOURCE_DIR_NAMES)
        or p.name.lower() in KEY_NAMES
        or p.name.lower().endswith(KEY_SUFFIXES)
        or "fingerprint" in low
        or "crypto" in low
        or "teegris" in low
        or "keymaster" in low
        or "keymint" in low
    )

def main() -> None:
    if OUT.exists():
        shutil.rmtree(OUT)
    EXPORT.mkdir(parents=True, exist_ok=True)

    branch = git("branch", "--show-current")
    commit = git("rev-parse", "HEAD")
    tracked = git("ls-files", "-z").split("\0")
    entries = []
    copied = []
    skipped_large = []

    for rel in sorted(x for x in tracked if x):
        src = ROOT / rel
        if not src.is_file():
            continue
        size = src.stat().st_size
        item = {
            "path": rel,
            "size": size,
            "sha256": sha256(src),
            "selected_for_export": selected(rel),
        }
        entries.append(item)
        if not item["selected_for_export"]:
            continue
        if size > MAX_FILE_SIZE:
            skipped_large.append({"path": rel, "size": size, "reason": "over 25 MiB"})
            continue
        dst = EXPORT / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        copied.append(rel)

    fstab_files = [x for x in copied if Path(x).name.lower().endswith("fstab")]
    fstab_summary = []
    for rel in fstab_files:
        p = EXPORT / rel
        try:
            lines = [line.strip() for line in p.read_text(errors="replace").splitlines()
                     if line.strip() and not line.lstrip().startswith("#")]
            fstab_summary.append({"path": rel, "active_entry_count": len(lines),
                                  "entries": lines})
        except OSError as exc:
            fstab_summary.append({"path": rel, "error": str(exc)})

    report = {
        "repository": git("config", "--get", "remote.origin.url"),
        "branch": branch,
        "commit": commit,
        "tracked_file_count": len(entries),
        "exported_file_count": len(copied),
        "skipped_large_files": skipped_large,
        "files": entries,
        "fstab_summary": fstab_summary,
        "limitations": [
            "Inventory covers files tracked by Git at this commit only.",
            "It does not read private phone partitions or extract files from an image.",
            "Presence of TEEGRIS/KeyMint files does not prove FBE/ODE decryption.",
            "No recovery image was flashed or boot-tested by this workflow."
        ]
    }
    (OUT / "inventory.json").write_text(json.dumps(report, indent=2) + "\n")

    md = [
        "# SHRP A35x resource inventory",
        "",
        f"- Branch: `{branch}`",
        f"- Commit: `{commit}`",
        f"- Tracked files: {len(entries)}",
        f"- Exported files: {len(copied)}",
        "",
        "## Exported files",
        *[f"- `{x}`" for x in copied],
        "",
        "## Large files not copied",
        *([f"- `{x['path']}` ({x['size']} bytes): {x['reason']}" for x in skipped_large]
          or ["- None"]),
        "",
        "## Fstab entries",
    ]
    for item in fstab_summary:
        md += [f"### `{item['path']}`"]
        md += [f"- `{line}`" for line in item.get("entries", [])]
    md += ["", "## Limitations", *[f"- {x}" for x in report["limitations"]], ""]
    (OUT / "REPORT.md").write_text("\n".join(md))

    print(f"Inventory complete: {len(entries)} tracked, {len(copied)} exported.")
    print(f"Report: {OUT / 'REPORT.md'}")

if __name__ == "__main__":
    main()
