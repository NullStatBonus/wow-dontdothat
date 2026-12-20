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
    "LibThatThat-1.0.lua": "d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43",
    "Versions.lua": "a8eba74d668dcfb8259c06330a530048e98cea2544a4839794a86ebefbb56b94",
}.items():
    assert sha256(Path(base+name).read_bytes()).hexdigest() == digest, name
for toc in Path(".").glob("*.toc"):
    lines = toc.read_text().splitlines()
    assert lines.count("embeds.xml") == 1 and lines.index("embeds.xml") < next(i for i,p in enumerate(lines) if p.endswith(".lua")), toc
print("LibThatThat pin and load order verified")
PY
