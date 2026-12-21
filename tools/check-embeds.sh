#!/bin/bash
# Verifies every Script/Include path in DontDoThat/embeds.xml (recursively) exists.
cd "$(dirname "$0")/.." || exit 1
fail=0
check() {
  local xml="$1" dir; dir=$(dirname "$xml")
  sed "s/<!--.*-->//" "$xml" | grep -o '<\(Script\|Include\) file="[^"]*"' | sed 's/.*file="//; s/"$//' | while read -r p; do
    local f; f="$dir/$(printf '%s' "$p" | tr '\\' '/')"
    if [ -f "$f" ]; then
      echo "ok   $f"
      case "$f" in *.xml) check "$f" || echo "FAIL nested" ;; esac
    else
      echo "MISSING $f"; touch /tmp/.ddt_embed_fail.$$
    fi
  done
}
check DontDoThat/embeds.xml
if [ -f /tmp/.ddt_embed_fail.$$ ]; then rm -f /tmp/.ddt_embed_fail.$$; echo "FAILED"; exit 1; fi
echo "All embed paths exist"

# Check both the source tree and an unpacked release without a sibling checkout.
set -e
cd DontDoThat
python3 - <<'PY'
import re
from hashlib import sha256
from pathlib import Path
from xml.etree import ElementTree
files = [e.attrib["file"].replace(chr(92), "/") for e in ElementTree.parse("embeds.xml").getroot()]
base = "Libs/LibThatThat-1.0/"
expected = ["Libs/LibStub/LibStub.lua", base+"LibThatThat-1.0.lua", base+"Versions.lua"]
assert [p for p in files if "LibStub" in p or p.startswith(base)] == expected
assert files[:3] == expected
for name, digest in {
    "LICENSE": "97c6dbe62f6bdf1e6ef47d2a4a62d23536352e3b8361056fe184a61510d24e36",
    "LibThatThat-1.0.lua": "7325a0f5ad6e7ad6b450542527f7b69aafb9c7e53e99bcd00f0d055a9793ed73",
    "Versions.lua": "47b77f0c69264ce86e61ef2da864a70c25ba12964a5cfafb50901458e223bc33",
}.items():
    assert sha256(Path(base+name).read_bytes()).hexdigest() == digest, name
for toc in Path(".").glob("*.toc"):
    lines = toc.read_text().splitlines()
    assert lines.count("embeds.xml") == 1 and lines.index("embeds.xml") < next(i for i,p in enumerate(lines) if p.endswith(".lua")), toc
# Rendering is provided by the pinned library. Reject an accidental renderer in
# either the ZIP or tree, including one removed from XML but still distributed.
for path in Path("Libs").rglob("*.lua"):
    if any(p.startswith(("AceGUI-", "AceConfigDialog-", "AceDBOptions-", "AceConfigCmd-"))
           for p in path.parts) or path.name == "AceConfig-3.0.lua":
        raise SystemExit(f"unneeded renderer or command module: {path}")
    if path.as_posix().startswith(base) or path.name == "LibStub.lua":
        continue
    assert sha256(path.read_bytes()).hexdigest() in Path(base+"Versions.lua").read_text(), path
for path in Path(".").rglob("*.lua"):
    if path.parts[0]=="Libs":
        continue
    code = re.sub(r"--[^\n]*", "", path.read_text())
    if re.search(r"Ace(?:GUI|ConfigDialog|DBOptions)-3\.0|\.(?:inputs|stack\.rows)\b|:Create(?:FontString|Texture)\s*\(",code):
        raise SystemExit(f"legacy presenter or private widget access: {path}")
print("LibThatThat pin, load order and presentation boundary verified")
PY
