#!/usr/bin/env python3
"""Cuts the pictures of everything you can build out of the model gallery. Build the app for the simulator first.

    python3 Scripts/build_pictures.py <simulator id> <path to Stoke.app>

Each page of the gallery is photographed on black and on white, which gives exact transparency. The app writes the
names on each page to /tmp/stoke-gallery.json. Run it again after changing a building.
"""
import json, pathlib, subprocess, sys, time
import numpy as np
from PIL import Image

sim, app = sys.argv[1:3]
bundle = "com.hirschengineering.stoke"
names_file = pathlib.Path("/tmp/stoke-gallery.json")
out = pathlib.Path(__file__).parent.parent / "Stoke/Assets.xcassets/Builds"
out.mkdir(exist_ok=True)
info = {"author": "xcode", "version": 1}
(out / "Contents.json").write_text(json.dumps({"info": info}))
run = lambda *a: subprocess.run(["xcrun", "simctl", *a], check=False, capture_output=True)
run("install", sim, app)

def shot(page, *extra):
    names_file.unlink(missing_ok=True)
    run("terminate", sim, bundle)
    run("launch", sim, bundle, "-stokeDemo", "-demoGallery", f"builds{page}", "-demoSeason", "summer", *extra)
    # The first launch after an install is slow.
    for _ in range(40):
        if names_file.exists(): break
        time.sleep(1)
    time.sleep(4)
    run("io", sim, "screenshot", "/tmp/builds.png")
    return np.asarray(Image.open("/tmp/builds.png").convert("RGB")).astype(float) / 255

page, made = 0, 0
while True:
    dark = shot(page)
    names = json.loads(names_file.read_text())
    if not names: break
    light = shot(page, "-demoWhite")
    alpha = np.clip(1 - (light - dark).mean(axis=2), 0, 1)
    alpha[alpha < 0.03] = 0
    color = np.where(alpha[..., None] > 0, dark / np.maximum(alpha[..., None], 0.03), 0)
    picture = Image.fromarray((np.clip(np.dstack([color, alpha]), 0, 1) * 255).astype("uint8"))
    w, h = picture.size
    cell = w / 4
    for k, name in enumerate(names):
        x, y = k % 4 * cell, h / 2 + (k // 4 - 3) * cell
        tile = picture.crop((round(x), round(y), round(x + cell), round(y + cell)))
        assert tile.getbbox(), f"{name} is empty"
        tile = tile.crop(tile.getbbox())
        side = int(max(tile.size) * 1.04)
        square = Image.new("RGBA", (side, side))
        square.paste(tile, ((side - tile.width) // 2, side - tile.height))
        folder = out / f"{name}.imageset"
        folder.mkdir(exist_ok=True)
        square.resize((216, 216), Image.LANCZOS).quantize(160, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(folder / "picture.png", optimize=True)
        (folder / "Contents.json").write_text(json.dumps({"images": [{"filename": "picture.png", "idiom": "universal"}], "info": info}))
        made += 1
    page += 1
print(made, "pictures")
