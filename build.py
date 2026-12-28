"""Rebuild the standalone installer and the manual runtime archive with Python 3.10+."""
import base64
import hashlib
import io
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "dist"
FILES = (
    "00_ChestMotion/CMTrace.ini",
    "00_ChestMotion/Control.ini",
    "00_ChestMotion/Graph.hlsl",
    "00_ChestMotion/Graph12.png",
    "00_ChestMotion/History06.hlsl",
    "00_ChestMotion/Motion07.hlsl",
    "00_ChestMotion/Slider11.hlsl",
    "00_ChestMotion/Type12.png",
    "BoneGrab/BoneLock09.hlsl",
    "BoneGrab/BoneMap.buf",
    "BoneGrab/BonePick07.hlsl",
    "BoneGrab/BonePose14.hlsl",
    "BoneGrab/BoneCamera14.hlsl",
    "BoneGrab/Bones.ini",
    "BoneGrab/Chains13.buf",
    "BoneGrab/Hint09.hlsl",
    "BoneGrab/Hint13.png",
    "PullAndGrab/Hint.hlsl",
    "PullAndGrab/Hint.png",
    "PullAndGrab/PullAndGrab.ini",
    "PullAndGrab/Surface.ini",
)


def archive(files):
    stream = io.BytesIO()
    with zipfile.ZipFile(stream, "w") as bundle:
        for name, data in sorted(files.items()):
            entry = zipfile.ZipInfo(name, (2020, 1, 1, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            bundle.writestr(entry, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    return stream.getvalue()


def build():
    if len(sys.argv) > 2 or sys.argv[1:] not in ([], ["--refresh"]):
        raise SystemExit("Usage: python build.py [--refresh]")
    files = {path: (ROOT / "mod" / path).read_bytes() for path in FILES}
    # Refuse to publish a table generated from someone's installed skins.
    blank = bytes(8192 * 4)
    if files["BoneGrab/Chains13.buf"] != blank + hashlib.sha256(blank).digest():
        raise ValueError("Restore the empty public chain table before building.")
    if files["BoneGrab/BoneMap.buf"] != bytes(4096):
        raise ValueError("Restore the empty public pick cache before building.")
    payload = archive({p.replace("00_ChestMotion/", "ChestMotion/"): b for p,b in files.items()})
    embedded = 'BUNDLE_HASH="' + hashlib.sha256(payload).hexdigest() + '"\nPAYLOAD=b"""\n'
    embedded += base64.encodebytes(payload).decode("ascii") + '"""\n'
    src = ROOT / "WWMI_Setup.py"
    source = src.read_text(encoding="utf-8")
    first = source.index("# BEGIN GENERATED RUNTIME\n") + len("# BEGIN GENERATED RUNTIME\n")
    last = source.index("# END GENERATED RUNTIME", first)
    source = source[:first] + embedded + source[last:]
    compile(source, src.name, "exec")
    if "--refresh" in sys.argv:
        src.write_bytes(source.encode())
    OUT.mkdir(exist_ok=True)
    outputs = {"WWMI_Setup.py": source.encode(), "WWMI-BoneGrab-v0.14.0.zip": archive(files)}
    for name, data in outputs.items():
        (OUT / name).write_bytes(data)
    checks = "".join(f"{hashlib.sha256(data).hexdigest()}  {name}\n" for name, data in outputs.items())
    (OUT / "SHA256SUMS.txt").write_bytes(checks.encode())
    print(checks, end="")


if __name__ == "__main__":
    build()
