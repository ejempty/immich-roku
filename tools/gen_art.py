#!/usr/bin/env python3
"""Generate placeholder channel art (solid color PNGs) for sideload testing.
No third-party deps. Replace with real branding before store submission."""
import struct, zlib, os

def solid_png(path, w, h, rgb):
    def chunk(typ, data):
        c = typ + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)
    sig = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)  # 8-bit RGB
    row = bytes([0]) + bytes(rgb) * w
    raw = row * h
    idat = zlib.compress(raw, 9)
    png = sig + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
    print("wrote", path, f"{w}x{h}")

here = os.path.join(os.path.dirname(__file__), "..", "images")
os.makedirs(here, exist_ok=True)
ACCENT = (66, 80, 175)   # immich-ish indigo
DARK = (16, 16, 20)
solid_png(os.path.join(here, "icon_focus_hd.png"),  336, 210, ACCENT)
solid_png(os.path.join(here, "icon_focus_fhd.png"), 336, 210, ACCENT)
solid_png(os.path.join(here, "splash_hd.png"),  1280, 720, DARK)
solid_png(os.path.join(here, "splash_fhd.png"), 1920, 1080, DARK)
