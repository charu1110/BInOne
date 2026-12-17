"""Draws the BInOne app icon and writes every Android size.

A white shield with a tick on the brand blue (AppColors.brand) — the same
shield as the login screen. Change the colours or shape here, then run:

    python tool/make_icon.py

It writes the classic icons (mipmap-*/ic_launcher.png) and the adaptive icon
(Android 8+: a foreground layer on the brand colour, so each phone can crop it
to its own shape).
"""

from pathlib import Path

from PIL import Image, ImageDraw

BRAND = (0x1E, 0x4F, 0xA3, 255)
WHITE = (255, 255, 255, 255)
RES = Path(__file__).resolve().parent.parent / 'android' / 'app' / 'src' / 'main' / 'res'

# Classic icon size (px) and adaptive foreground size (px) per density.
DENSITIES = {
    'mdpi': (48, 108),
    'hdpi': (72, 162),
    'xhdpi': (96, 216),
    'xxhdpi': (144, 324),
    'xxxhdpi': (192, 432),
}

BIG = 1024  # drawn large, then scaled down smoothly


def shield(draw: ImageDraw.ImageDraw, cx: float, cy: float, size: float) -> None:
    """A shield with a tick, [size] wide, centred on (cx, cy)."""
    w, h = size, size * 1.15
    top, left = cy - h / 2, cx - w / 2
    outline = [
        (cx, top),
        (left + w, top + h * 0.16),
        (left + w, top + h * 0.48),
        (cx + w * 0.18, top + h * 0.88),
        (cx, top + h),
        (cx - w * 0.18, top + h * 0.88),
        (left, top + h * 0.48),
        (left, top + h * 0.16),
    ]
    draw.polygon(outline, fill=WHITE)
    tick = [
        (cx - w * 0.24, cy + h * 0.02),
        (cx - w * 0.06, cy + h * 0.18),
        (cx + w * 0.26, cy - h * 0.16),
    ]
    draw.line(tick, fill=BRAND, width=int(size * 0.11), joint='curve')


def classic() -> Image.Image:
    img = Image.new('RGBA', (BIG, BIG), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle((0, 0, BIG - 1, BIG - 1), radius=BIG * 0.22, fill=BRAND)
    shield(draw, BIG / 2, BIG / 2, BIG * 0.5)
    return img


def foreground() -> Image.Image:
    # Adaptive icons show only the middle ~66%: keep the shield inside it.
    img = Image.new('RGBA', (BIG, BIG), (0, 0, 0, 0))
    shield(ImageDraw.Draw(img), BIG / 2, BIG / 2, BIG * 0.36)
    return img


def main() -> None:
    icon, fg = classic(), foreground()
    for density, (size, fg_size) in DENSITIES.items():
        folder = RES / f'mipmap-{density}'
        folder.mkdir(parents=True, exist_ok=True)
        icon.resize((size, size), Image.Resampling.LANCZOS).save(folder / 'ic_launcher.png')
        fg.resize((fg_size, fg_size), Image.Resampling.LANCZOS).save(
            folder / 'ic_launcher_foreground.png'
        )
    adaptive = RES / 'mipmap-anydpi-v26'
    adaptive.mkdir(exist_ok=True)
    (adaptive / 'ic_launcher.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n',
        encoding='utf-8',
    )
    (RES / 'values' / 'ic_launcher_background.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<resources>\n'
        '    <!-- Keep in step with BRAND in tool/make_icon.py. -->\n'
        '    <color name="ic_launcher_background">#1E4FA3</color>\n'
        '</resources>\n',
        encoding='utf-8',
    )
    icon.resize((512, 512), Image.Resampling.LANCZOS).save(
        Path(__file__).resolve().parent / 'icon-512.png'
    )
    print('Icons written.')


if __name__ == '__main__':
    main()
