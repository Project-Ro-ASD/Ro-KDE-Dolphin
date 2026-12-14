#!/usr/bin/env python3
"""Compare Fedora 44's Dolphin and Qt with what this repository is built on.

Run inside a Fedora 44 system or container (needs dnf). Prints one line per
finding as "<title>\t<details>"; no output means nothing to do.

- Fedora ships a newer Dolphin than packaging/fedora/baseline.json: rebase.
  Ro-ASD repositories mask Fedora's Dolphin (DNF priority), so Fedora's
  fixes and dolphin-plugins updates reach users only through our rebuild.
- Fedora's Qt offers a different Qt_6.N_PRIVATE_API than the one recorded in
  baseline.json: rebuild before that Qt reaches users, or it cannot update.

updates-testing is checked too, to get days of warning before a stable push.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PRIVATE = re.compile(r"libQt6Gui\.so\.6\(Qt_(6\.\d+)_PRIVATE_API\)\(64bit\)")


def repoquery(repo, *args):
    cmd = ["dnf", "-q", "repoquery", "--disablerepo=*", f"--enablerepo={repo}", "--arch=x86_64", *args]
    return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout.split()


def vercmp(a, b):
    import rpm  # python3-rpm, present on Fedora
    split = lambda evr: ("0", *evr.split("-", 1))
    return rpm.labelCompare(split(a), split(b))


def main():
    base = json.loads((ROOT / "packaging/fedora/baseline.json").read_text())
    base_evr = base["fedora_nevr"].removeprefix("dolphin-").removesuffix(".fc44")
    base_qt = base["qt_private_api"]
    findings = []
    for repo in ("updates", "updates-testing"):
        evrs = [e.removesuffix(".fc44") for e in repoquery(repo, "--latest-limit=1", "--qf=%{evr}\n", "dolphin")]
        for evr in evrs:
            if vercmp(evr, base_evr) > 0:
                findings.append((f"Fedora dolphin {evr}",
                                 f"Fedora 44 {repo} has dolphin-{evr}.fc44; baseline is {base['fedora_nevr']}. "
                                 "Rebase: packaging/fedora/README.md, 'Rebase onto a new Fedora Dolphin'."))
        provides = repoquery(repo, "--latest-limit=1", "--provides", "qt6-qtbase-gui")
        for qt in sorted({m.group(1) for p in provides if (m := PRIVATE.fullmatch(p))}):
            if qt != base_qt:
                findings.append((f"Fedora Qt {qt} private API",
                                 f"Fedora 44 {repo} qt6-qtbase-gui provides Qt_{qt}_PRIVATE_API; our dolphin "
                                 f"requires Qt_{base_qt}_PRIVATE_API and blocks that Qt update until rebuilt. "
                                 "Rebuild: build against the new Qt, bump RELEASE_TAG in apply-ro-asd-spec.py, "
                                 "set qt_private_api in baseline.json, release."))
    seen = set()
    for title, details in findings:
        if title in seen:
            continue
        seen.add(title)
        print(f"{title}\t{details}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
