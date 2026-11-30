"""Render Biyas Planner brand assets from the app's actual vector logo.

The heart paths below are copied verbatim from
app/src/main/res/drawable/ic_biyas_logo.xml (viewBox 0 0 108 108).
"""
from __future__ import annotations

import math
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
IMG = ROOT / "assets" / "img"
FONTS = ROOT / "assets" / "fonts"

LOGO_SVG = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="512" height="512" role="img" aria-label="Biyas Planner heart logo">
  <rect width="108" height="108" fill="#FFF2F7"/>
  <path fill="#BE3765" d="M54,83C38,69 24,58 24,42C24,31 32,23 43,23C49,23 54,26 58,31C62,26 67,23 73,23C84,23 92,31 92,42C92,58 78,69 62,83L58,86L54,83Z"/>
  <path fill="#FFFFFF" d="M36,42C36,36 40,33 45,33C48,33 51,35 53,38C47,37 42,39 39,44C37,47 36,48 36,42Z"/>
  <path fill="#F6B7CB" d="M55,73C46,65 36,56 35,45C39,55 49,62 58,70C67,62 77,55 81,45C80,56 70,65 61,73L58,76L55,73Z"/>
</svg>"""

PATHS = [
    ("#BE3765", "M54,83C38,69 24,58 24,42C24,31 32,23 43,23C49,23 54,26 58,31C62,26 67,23 73,23C84,23 92,31 92,42C92,58 78,69 62,83L58,86L54,83Z"),
    ("#FFFFFF", "M36,42C36,36 40,33 45,33C48,33 51,35 53,38C47,37 42,39 39,44C37,47 36,48 36,42Z"),
    ("#F6B7CB", "M55,73C46,65 36,56 35,45C39,55 49,62 58,70C67,62 77,55 81,45C80,56 70,65 61,73L58,76L55,73Z"),
]

TOKEN = re.compile(r"[MLCZmlcz]|[-+]?(?:\d*\.\d+|\d+\.?\d*)(?:[eE][-+]?\d+)?")


def points_from_path(d: str, steps: int = 80):
    tokens = TOKEN.findall(d)
    i = 0
    current = (0.0, 0.0)
    start = (0.0, 0.0)
    poly = []
    polys = []

    def take(n):
        nonlocal i
        vals = [float(tokens[i + k]) for k in range(n)]
        i += n
        return vals

    while i < len(tokens):
        cmd = tokens[i]
        i += 1
        if cmd == "M":
            x, y = take(2)
            if poly:
                polys.append(poly)
            current = (x, y)
            start = current
            poly = [current]
        elif cmd == "C":
            x1, y1, x2, y2, x, y = take(6)
            p0 = current
            for s in range(1, steps + 1):
                t = s / steps
                mt = 1 - t
                px = mt**3 * p0[0] + 3 * mt**2 * t * x1 + 3 * mt * t**2 * x2 + t**3 * x
                py = mt**3 * p0[1] + 3 * mt**2 * t * y1 + 3 * mt * t**2 * y2 + t**3 * y
                poly.append((px, py))
            current = (x, y)
        elif cmd == "L":
            x, y = take(2)
            poly.append((x, y))
            current = (x, y)
        elif cmd == "Z":
            if poly:
                poly.append(start)
                polys.append(poly)
                poly = []
            current = start
    if poly:
        polys.append(poly)
    return polys


def render_logo(px: int) -> Image.Image:
    ss = 4
    size = px * ss
    img = Image.new("RGB", (size, size), "#FFF2F7")
    draw = ImageDraw.Draw(img)
    k = size / 108.0
    for color, d in PATHS:
        for poly in points_from_path(d):
            draw.polygon([(x * k, y * k) for x, y in poly], fill=color)
    return img.resize((px, px), Image.LANCZOS)


def font(name: str, size: int, weight: int = 400) -> ImageFont.FreeTypeFont:
    f = ImageFont.truetype(str(FONTS / name), size)
    try:
        f.set_variation_by_axes([weight])
    except Exception:
        pass
    return f


def cover(img: Image.Image, w: int, h: int) -> Image.Image:
    img = img.convert("RGB")
    scale = max(w / img.width, h / img.height)
    nw, nh = int(img.width * scale + 0.5), int(img.height * scale + 0.5)
    img = img.resize((nw, nh), Image.LANCZOS)
    left = (nw - w) // 2
    top = int((nh - h) * 0.38)
    top = max(0, min(nh - h, top))
    return img.crop((left, top, left + w, top + h))


def overlay(size, stops):
    """Linear gradient RGBA from left to right; stops = [(pos, (r,g,b,a)), ...]."""
    w, h = size
    base = Image.new("RGBA", (1, h))
    px = base.load()
    for y in range(h):
        for x in range(1):
            for p, c in stops:
                pass
    # Build horizontally by resizing a small strip
    strip = Image.new("RGBA", (512, 1))
    sp = strip.load()
    for x in range(512):
        t = x / 511
        for idx in range(len(stops) - 1):
            p0, c0 = stops[idx]
            p1, c1 = stops[idx + 1]
            if p0 <= t <= p1:
                f = 0 if p1 == p0 else (t - p0) / (p1 - p0)
                sp[x, 0] = tuple(int(c0[j] + (c1[j] - c0[j]) * f) for j in range(4))
                break
    return strip.resize((w, h), Image.BILINEAR)


def rounded_tile(logo: Image.Image, px: int, radius: int) -> Image.Image:
    mask = Image.new("L", (px, px), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, px - 1, px - 1], radius=radius, fill=255)
    tile = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    tile.paste(logo.convert("RGBA"), (0, 0), mask)
    return tile


def make_social():
    w, h = 1200, 630
    bg = cover(Image.open(IMG / "backgrounds" / "biyas_bg_02_moonlit_garden.webp"), w, h)
    canvas = bg.convert("RGBA")
    canvas.alpha_composite(overlay((w, h), [
        (0.0, (13, 9, 17, 250)),
        (0.45, (13, 9, 17, 225)),
        (0.72, (13, 9, 17, 150)),
        (1.0, (13, 9, 17, 120)),
    ]))
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([760, -180, 1420, 420], fill=(190, 55, 101, 95))
    glow = glow.filter(ImageFilter.GaussianBlur(120))
    canvas.alpha_composite(glow)

    draw = ImageDraw.Draw(canvas)
    tile = rounded_tile(render_logo(86), 86, 22)
    canvas.alpha_composite(tile, (72, 60))
    draw.text((184, 70), "OFFICIAL WEBSITE", font=font("Raleway-Variable.ttf", 15, 600), fill=(243, 207, 218))
    draw.text((182, 94), "Biyas Planner", font=font("Lora-Variable.ttf", 33, 600), fill=(255, 255, 255))

    draw.text((74, 236), "Plan better.", font=font("Lora-Variable.ttf", 78, 600), fill=(255, 246, 249))
    draw.text((74, 322), "Live intentionally.", font=font("Lora-Variable.ttf", 78, 600), fill=(246, 183, 203))
    draw.text((76, 438), "Productivity, personal finance, faith and everyday organization", font=font("Raleway-Variable.ttf", 24, 400), fill=(233, 217, 223))
    draw.text((76, 474), "in one offline-first planner.", font=font("Raleway-Variable.ttf", 24, 400), fill=(233, 217, 223))
    draw.line([(76, 546), (596, 546)], fill=(255, 255, 255, 60), width=1)
    draw.text((76, 564), "abdullahbinzafar329-collab.github.io", font=font("Raleway-Variable.ttf", 18, 500), fill=(240, 207, 218))
    draw.text((916, 566), "PREMIUM GLASS", font=font("Raleway-Variable.ttf", 13, 600), fill=(217, 176, 106))
    canvas.convert("RGB").save(IMG / "og-image.png", optimize=True)


def make_feature():
    w, h = 1024, 500
    bg = cover(Image.open(IMG / "backgrounds" / "biyas_bg_02_moonlit_garden.webp"), w, h)
    canvas = bg.convert("RGBA")
    canvas.alpha_composite(overlay((w, h), [
        (0.0, (13, 9, 17, 252)),
        (0.55, (13, 9, 17, 220)),
        (1.0, (13, 9, 17, 120)),
    ]))
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([700, -160, 1200, 340], fill=(190, 55, 101, 95))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(110)))

    draw = ImageDraw.Draw(canvas)
    tile = rounded_tile(render_logo(64), 64, 16)
    canvas.alpha_composite(tile, (56, 44))
    draw.text((134, 54), "OFFICIAL WEBSITE", font=font("Raleway-Variable.ttf", 12, 600), fill=(240, 207, 218))
    draw.text((132, 72), "Biyas Planner", font=font("Lora-Variable.ttf", 24, 600), fill=(255, 255, 255))
    draw.text((56, 150), "Plan better.", font=font("Lora-Variable.ttf", 62, 600), fill=(255, 246, 249))
    draw.text((56, 216), "Live intentionally.", font=font("Lora-Variable.ttf", 62, 600), fill=(246, 183, 203))
    draw.text((58, 314), "An offline-first personal planner for productivity,", font=font("Raleway-Variable.ttf", 19, 400), fill=(233, 217, 223))
    draw.text((58, 340), "finances, faith and everyday life.", font=font("Raleway-Variable.ttf", 19, 400), fill=(233, 217, 223))
    draw.text((58, 408), "ANDROID   •   ENGLISH & URDU   •   PREMIUM GLASS", font=font("Raleway-Variable.ttf", 12, 600), fill=(217, 176, 106))
    canvas.convert("RGB").save(IMG / "feature-graphic.png", optimize=True)


def main():
    logo = render_logo(1024)
    logo.save(IMG / "logo-1024.png", optimize=True)
    for px, name in [(512, "icon-512.png"), (192, "icon-192.png"), (180, "apple-touch-icon.png"),
                     (120, "oauth-logo-120.png"), (96, "favicon-96.png"), (48, "favicon-48.png"), (32, "favicon-32.png")]:
        logo.resize((px, px), Image.LANCZOS).save(IMG / name, optimize=True)
    make_social()
    make_feature()
    (IMG / "logo.svg").write_text(LOGO_SVG, encoding="utf-8")
    print("rendered assets")


if __name__ == "__main__":
    main()
