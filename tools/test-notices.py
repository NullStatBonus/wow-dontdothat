"""Optional CheckThat regression with two independently installed sibling addons."""
import argparse
import itertools
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ct", default="ct")
parser.add_argument("keepthat", type=Path)
parser.add_argument("closestvendor", type=Path)
args = parser.parse_args()
hosts = {"KeepThat": args.keepthat, "ClosestVendor": args.closestvendor, "DontDoThat": Path("DontDoThat")}
clients = {"Vanilla": 11509, "Camelot": 16001}


def exercise(root, order):
    print(" + ".join(order), flush=True)
    for name in order:
        folder = root / name
        shutil.copytree(hosts[name], folder)
        (folder / "Observe.lua").write_text(
            "local name,ns=...\nNoticeHosts=NoticeHosts or {}\n"
            "NoticeHosts[name]=ns\ntable.insert(NoticeHosts,name)\n")
        for toc in folder.glob("*.toc"):
            with toc.open("a") as f:
                f.write("\nObserve.lua\n")
    runner = root / "NoticeTest"
    runner.mkdir()
    for client, version in clients.items():
        (runner / f"NoticeTest_{client}.toc").write_text(
            f"## Interface: {version}\n## Dependencies: {', '.join(order)}\nOrder.lua\n")
    (runner / "Order.lua").write_text(
        "local _,ns=...\nns.order={" + ",".join(map(json.dumps, order)) + "}\n"
        "assert(table.concat(ns.order,',')==table.concat(NoticeHosts,','))\n"
        "local highest=0\nfor _,name in ipairs(ns.order) do\n"
        " highest=math.max(highest,NoticeHosts[name].LibThatThatPins[1].minor)\nend\n"
        "assert(select(2,LibStub:GetLibrary('LibThatThat-1.0'))==highest)\n")
    subprocess.run([args.ct, "test", runner, "--no-optional-deps", "--client", "both",
                    "--tests", "tests/notices"], check=True)


for size in (3, 2, 1):
    for group in itertools.combinations(hosts, size):
        for order in ([group, group[::-1]] if size>1 else [group]):
            with tempfile.TemporaryDirectory() as tmp:
                exercise(Path(tmp), order)
