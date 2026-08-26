#!/usr/bin/env python3
"""Zip the channel into dist/immich-roku.zip with manifest at the archive root."""
import os, zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
DIST = os.path.join(ROOT, "dist")
OUT = os.path.join(DIST, "immich-roku.zip")
INCLUDE = ["manifest", "source", "components", "images"]

os.makedirs(DIST, exist_ok=True)
if os.path.exists(OUT):
    os.remove(OUT)

with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
    for item in INCLUDE:
        p = os.path.join(ROOT, item)
        if os.path.isfile(p):
            z.write(p, item)
        else:
            for dirpath, _dirs, files in os.walk(p):
                for f in files:
                    full = os.path.join(dirpath, f)
                    rel = os.path.relpath(full, ROOT).replace(os.sep, "/")
                    z.write(full, rel)

print("built", OUT, f"({os.path.getsize(OUT)} bytes)")
