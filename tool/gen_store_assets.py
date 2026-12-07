#!/usr/bin/env python3
"""Feature graphic (1024x500) and a 512x512 icon export for the Play Store.
Screenshots are produced by `flutter test test/store_screenshots_test.dart --update-goldens`.
Run from the repo root: python3 tool/gen_store_assets.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

root = Path(__file__).resolve().parent.parent
out = root / "store"
out.mkdir(exist_ok=True)

# Icon 512
icon = Image.open(root / "assets/icon/icon.png").convert("RGBA").resize((512, 512), Image.LANCZOS)
icon.save(out / "icon_512.png")

# Feature graphic
W, H = 1024, 500
img = Image.new("RGBA", (W, H))
px = img.load()
for y in range(H):
    t = y / (H - 1)
    for x in range(W):
        u = x / (W - 1)
        r = int(20 + 25 * u); g = int(80 + 40 * (1 - t)); b = int(55 + 20 * u)
        px[x, y] = (r, g, b, 255)
glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
gd.ellipse([-100, 150, 500, 650], fill=(63, 166, 107, 110))
gd.ellipse([650, -150, 1150, 350], fill=(255, 200, 87, 70))
img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(60)))
art = Image.open(root / "assets/icon/icon_foreground.png").convert("RGBA").resize((440, 440), Image.LANCZOS)
img.alpha_composite(art, (40, 30))
d = ImageDraw.Draw(img)
def font(size, bold=True):
    for cand in [root / "assets/google_fonts/Fredoka-Bold.ttf", root / "assets/google_fonts/Fredoka-SemiBold.ttf"]:
        if cand.exists():
            return ImageFont.truetype(str(cand), size)
    return ImageFont.load_default()
title = "SNAKES & LADDERS"
f = font(86)
x, y = 500, 120
for dx, dy in [(-3, 0), (3, 0), (0, -3), (0, 3), (-2, -2), (2, 2), (-2, 2), (2, -2)]:
    d.text((x + dx, y + dy), title, font=f, fill=(11, 42, 30, 255))
d.text((x, y), title, font=f, fill=(255, 200, 87, 255))
d.text((500, 215), "Jungle Edition", font=font(44), fill=(191, 230, 175, 255))
sub = font(30, bold=False)
for i, line in enumerate(["5 living worlds · animated snakes", "duels · mystery cells · online rooms", "English · हिन्दी · తెలుగు · தமிழ்"]):
    d.text((500, 290 + i * 44), line, font=sub, fill=(244, 233, 200, 255))
img.convert("RGB").save(out / "feature_graphic.png")
print("wrote store/feature_graphic.png and store/icon_512.png")
