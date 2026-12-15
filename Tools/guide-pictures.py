#!/usr/bin/env python3
"""Build 406: turns the raw screen pictures of GuidePictures406 into the guide's pictures.

    python3 Tools/guide-pictures.py Work/round-406/raw

For each <name>-day.png / <name>-night.png (+ .json) in the folder: the whole screen, 2 pixels
a point, JPEG 80, into Docs/Pictures/<name>-day.jpg / -night.jpg. The circles come from the DAY
json (the night picture has the same layout) and go into Docs/Pictures/guide-marks.json as
parts of the picture (0..1), next to the circles of pictures not taken this time.
"""
import json, sys, pathlib
from PIL import Image

raw = pathlib.Path(sys.argv[1])
root = pathlib.Path(__file__).resolve().parent.parent
out = root / "Docs" / "Pictures"
marks_file = out / "guide-marks.json"
marks = json.loads(marks_file.read_text()) if marks_file.exists() else {}
# Optional: raw/fixes.json {name: {"top": pt, "bottom": pt, "drop": [n], "remap": {"old": new},
#   "marks": [{n,x,y} in points]}} (applied in that order):
# a cut-out (the keyboard's tip page, an empty foot) and circles placed or moved by hand.
fixes_file = raw / "fixes.json"
fixes = json.loads(fixes_file.read_text()) if fixes_file.exists() else {}

for day in sorted(raw.glob("*-day.png")):
    name = day.name[: -len("-day.png")]
    info = json.loads((raw / f"{name}-day.json").read_text())
    w_pt, h_pt = info["width"], info["height"]
    fix = fixes.get(name, {})
    top, bottom = fix.get("top", 0), fix.get("bottom", h_pt)
    placed = {int(m["n"]): m for m in info["marks"]}
    for n in fix.get("drop", []):
        placed.pop(n, None)
    remap = {int(k): v for k, v in fix.get("remap", {}).items()}
    placed = {remap.get(n, n): m for n, m in placed.items()}
    for m in fix.get("marks", []):
        placed[int(m["n"])] = m
    for look in ("day", "night"):
        src = raw / f"{name}-{look}.png"
        if not src.exists():
            print(f"MISSING {src.name}")
            continue
        img = Image.open(src).convert("RGB")
        px = img.width / w_pt
        img = img.crop((0, int(top * px), img.width, int(bottom * px)))
        img = img.resize((int(w_pt * 2), int((bottom - top) * 2)), Image.LANCZOS)
        img.save(out / f"{name}-{look}.jpg", "JPEG", quality=80, optimize=True)
        old = out / f"{name}-{look}.png"
        if old.exists():
            old.unlink()
    marks[name] = [{"n": n, "x": round(m["x"] / w_pt, 4), "y": round((m["y"] - top) / (bottom - top), 4)}
                   for n, m in sorted(placed.items())]
    print(f"{name}: {len(marks[name])} circles")

marks_file.write_text(json.dumps(dict(sorted(marks.items())), indent=1) + "\n")
