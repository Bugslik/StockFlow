"""Draws the app icon and saves it in every size Android, iOS and the web need.

Usage, from the project folder (needs Pillow: pip install pillow):
    python scripts/make_icons.py
"""
import glob
import os

from PIL import Image, ImageDraw

GREEN = (30, 107, 92, 255)  # brandColor in lib/theme.dart
WHITE = (255, 255, 255, 255)
MINT = (143, 227, 203, 255)
SIZE = 2048  # drawn big, then scaled down: smooth edges

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))


def arrow(draw, cx, top, bottom, up, color, k):
    """A thick arrow with rounded corners."""
    head_w, head_h, shaft_w = 660 * k, 520 * k, 340 * k
    r = 48 * k
    tip, base = (top, bottom) if up else (bottom, top)
    s = 1 if up else -1
    neck = tip + s * head_h
    head = [(cx, tip + s * r), (cx + head_w / 2 - r, neck - s * r),
            (cx - head_w / 2 + r, neck - s * r)]
    draw.polygon(head, fill=color)
    # Round the corners of the head.
    draw.line(head + head[:2], fill=color, width=int(2 * r), joint="curve")
    for x, y in head:
        draw.ellipse([x - r, y - r, x + r, y + r], fill=color)
    y0, y1 = sorted((neck - s * r, base))
    draw.rounded_rectangle([cx - shaft_w / 2, y0, cx + shaft_w / 2, y1],
                           radius=r, fill=color)


def mark(k):
    """Two arrows, in and out, on a transparent square; k is their scale."""
    img = Image.new("RGBA", (SIZE, SIZE))
    draw = ImageDraw.Draw(img)
    c = SIZE / 2
    arrow(draw, c - 285 * k, c - 660 * k, c + 500 * k, True, WHITE, k)
    arrow(draw, c + 285 * k, c - 500 * k, c + 660 * k, False, MINT, k)
    return img


def square(k):
    img = Image.new("RGBA", (SIZE, SIZE), GREEN)
    img.alpha_composite(mark(k))
    return img


def rounded(k):
    mask = Image.new("L", (SIZE, SIZE))
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, SIZE - 1, SIZE - 1], radius=SIZE * 0.22, fill=255)
    img = square(k)
    img.putalpha(mask)
    return img


def save(img, path, size, opaque=False):
    out = img.resize((size, size), Image.LANCZOS)
    if opaque:
        out = out.convert("RGB")
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    out.save(path, optimize=True)


# Web
save(rounded(1.15), "web/favicon.png", 32)
for size in (192, 512):
    save(rounded(1), f"web/icons/Icon-{size}.png", size)
    # Maskable: the system cuts its own shape, so the arrows are smaller.
    save(square(0.82), f"web/icons/Icon-maskable-{size}.png", size, True)

# Android: plain icons for old versions, layers for Android 8 and newer.
RES = "android/app/src/main/res"
for dpi, scale in (("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3),
                   ("xxxhdpi", 4)):
    save(rounded(1), f"{RES}/mipmap-{dpi}/ic_launcher.png", int(48 * scale))
    save(mark(0.66), f"{RES}/mipmap-{dpi}/ic_launcher_foreground.png",
         int(108 * scale))

# iOS: same files, sizes are taken from them. No transparency allowed there.
for path in glob.glob("ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png"):
    with Image.open(path) as old:
        size = old.width
    save(square(1), path, size, True)

print("Icons are ready.")
