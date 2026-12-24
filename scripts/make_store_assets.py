#!/usr/bin/env python3
"""Materiale per la scheda del Play Store.

1. Converte gli screenshot di `store/screenshots/` (generati da
   `test/store_screenshots_test.dart`) in PNG senza canale alpha, come chiede
   il Play Store.
2. Disegna la feature graphic 1024 x 500 in `store/feature_graphic.png` con i
   colori dell'identità "Scheda" (grafite, carta, ocra) e l'icona dell'app.

Uso (serve Pillow):
    flutter test --update-goldens --dart-define=STORE_SHOTS=true \\
        test/store_screenshots_test.dart
    python scripts/make_store_assets.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
STORE = ROOT / "store"
SHOTS = STORE / "screenshots"
ICON = ROOT / "assets" / "icon" / "play_store_512.png"
FONTS = ROOT / "assets" / "fonts"

# Stessi colori di scripts/make_icons.py e lib/theme/app_theme.dart.
GRAPHITE = "#33353A"
PAPER = "#F6F1E6"
OCHRE = "#B08A2E"
PAPER_MUTED = "#D3C9B4"


def flatten_screenshots() -> None:
    for png in sorted(SHOTS.glob("*.png")):
        im = Image.open(png)
        if im.mode != "RGB":
            bg = Image.new("RGB", im.size, PAPER)
            bg.paste(im, mask=im.getchannel("A") if "A" in im.mode else None)
            bg.save(png, optimize=True)
        print(f"{png.relative_to(ROOT)}: {im.size[0]}x{im.size[1]} RGB")


def feature_graphic() -> None:
    w, h = 1024, 500
    im = Image.new("RGB", (w, h), GRAPHITE)
    d = ImageDraw.Draw(im)

    icon = Image.open(ICON).convert("RGBA").resize((300, 300), Image.LANCZOS)
    im.paste(icon, (72, (h - 300) // 2), icon)

    title = ImageFont.truetype(str(FONTS / "Bitter-Bold.ttf"), 84)
    sub = ImageFont.truetype(str(FONTS / "Bitter-Regular.ttf"), 34)
    x = 420
    d.text((x, 150), "Voto Tracker", font=title, fill=PAPER)
    d.line((x, 262, x + 120, 262), fill=OCHRE, width=6)
    d.text((x, 290), "Conta le schede", font=sub, fill=PAPER)
    d.text((x, 334), "senza errori", font=sub, fill=PAPER_MUTED)

    out = STORE / "feature_graphic.png"
    im.save(out, optimize=True)
    print(f"{out.relative_to(ROOT)}: {w}x{h} RGB")


if __name__ == "__main__":
    flatten_screenshots()
    feature_graphic()
