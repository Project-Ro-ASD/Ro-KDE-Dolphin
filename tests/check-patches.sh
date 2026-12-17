#!/usr/bin/env bash
# Smoke test: Ro-ASD patches apply in order to the recorded upstream tag,
# the toolbar override is valid XML and the translation catalog compiles.
#
# Usage: bash tests/check-patches.sh
# Env:   DOLPHIN_URL overrides the upstream URL (e.g. a mirror).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

read -r URL TAG < <(python3 -c '
import json
p = json.load(open(".roasd/upstreams.json"))["projects"]["dolphin"]
print(p["url"], p["base_tag"])
')
URL="${DOLPHIN_URL:-$URL}"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "== upstream: $URL @ $TAG"
git clone --quiet --depth 1 --branch "$TAG" "$URL" "$WORK/dolphin" 2>/dev/null \
  || { echo "cannot clone $URL at $TAG" >&2; exit 2; }

echo "== patches"
count=0
for p in patches/dolphin/*.patch; do
  if ! git -C "$WORK/dolphin" apply --check "$ROOT/$p" 2>"$WORK/err"; then
    echo "FAIL $p" >&2
    cat "$WORK/err" >&2
    exit 1
  fi
  git -C "$WORK/dolphin" apply "$ROOT/$p"
  echo "ok   $p"
  count=$((count + 1))
done
[ "$count" -gt 0 ] || { echo "no patches found" >&2; exit 1; }

echo "== kcfg files still valid XML after patching"
python3 - "$WORK/dolphin/src/settings" <<'PY'
import sys, pathlib, xml.dom.minidom
for f in sorted(pathlib.Path(sys.argv[1]).glob("*.kcfg")):
    xml.dom.minidom.parse(str(f))
print("ok")
PY

echo "== application name (patch 0013)"
python3 - "$WORK/dolphin/src" <<'PY2'
import re, sys, pathlib
import xml.etree.ElementTree as ET
src = pathlib.Path(sys.argv[1])
desktop = (src / "org.kde.dolphin.desktop").read_text(encoding="utf-8")
names = dict(re.findall(r"^(Name(?:\[[^\]]+\])?)=(.*)$", desktop, re.M))
assert names == {"Name": "Files", "Name[tr]": "Dosyalar"}, names
keywords = re.findall(r"^Keywords(?:\[[^\]]+\])?=(.*)$", desktop, re.M)
assert keywords and all("Dolphin" in k.split(";") for k in keywords), "Dolphin missing from Keywords"
assert re.search(r"^Exec=dolphin %u$", desktop, re.M), "Exec changed"
assert re.search(r"^X-DBUS-ServiceName=org.kde.dolphin$", desktop, re.M), "D-Bus name changed"
root = ET.parse(src / "org.kde.dolphin.appdata.xml").getroot()
assert root.findtext("id") == "org.kde.dolphin.desktop", root.findtext("id")
lang = "{http://www.w3.org/XML/1998/namespace}lang"
appnames = {n.get(lang, ""): n.text for n in root.findall("name")}
assert appnames == {"": "Files", "tr": "Dosyalar"}, appnames
main = (src / "main.cpp").read_text(encoding="utf-8")
assert 'i18nd("ro-kde-dolphin", "Files")' in main, "KAboutData display name not patched"
print("ok Files / Dosyalar,", len(keywords), "Keywords lines with Dolphin")
PY2
if command -v desktop-file-validate >/dev/null; then
  desktop-file-validate "$WORK/dolphin/src/org.kde.dolphin.desktop" && echo "ok desktop-file-validate"
fi
if command -v appstreamcli >/dev/null; then
  appstreamcli validate --no-net "$WORK/dolphin/src/org.kde.dolphin.appdata.xml"
fi

echo "== toolbar override"
python3 - <<'PY'
import xml.dom.minidom
d = xml.dom.minidom.parse("overrides/kxmlgui/dolphinui.rc")
names = [a.getAttribute("name") for a in d.getElementsByTagName("ToolBar")[0].getElementsByTagName("Action")]
assert "ro_go_back_forward" in names, "ro_go_back_forward missing from mainToolBar"
print("ok", ", ".join(names))
PY

echo "== translations"
msgfmt --check -o /dev/null overrides/translations/ro-kde-dolphin.po
grep -q '^msgid "Files"$' overrides/translations/ro-kde-dolphin.po || { echo "Files missing from ro-kde-dolphin.po" >&2; exit 1; }
echo "ok"

echo
echo "All checks passed: $count patches apply to $TAG."
