"""Regenerate the tray PNGs and Windows taskbar ICOs with Python and Pillow."""

from pathlib import Path

from PIL import Image, ImageDraw


ASSETS = Path(__file__).resolve().parents[1] / "assets"
OUTPUT = ASSETS / "quota"
LOGO = Image.open(ASSETS / "app.png").convert("RGBA")
SILHOUETTE = LOGO.getchannel("A")
PROMPT = LOGO.getchannel("R").point(lambda red: 255 if red == 255 else 0)
SIZES = [(size, size) for size in (16, 20, 24, 32, 40, 48, 64, 128)]


def render(level, color, rim):
    icon = Image.new("RGBA", LOGO.size, rim)
    interior = Image.new("L", LOGO.size)
    draw = ImageDraw.Draw(interior)
    draw.rounded_rectangle((30, 30, 482, 482), radius=98, fill=255)
    fill = Image.new("RGBA", LOGO.size, "#172335")
    if level:
        top = 483 - round(453 * level / 100)
        ImageDraw.Draw(fill).rectangle((30, top, 482, 482), fill=color)
    icon.paste(fill, mask=interior)
    icon.paste("white", mask=PROMPT)
    icon.putalpha(SILHOUETTE)
    return icon


def save(name, icon):
    icon.resize((64, 64), Image.Resampling.LANCZOS).save(OUTPUT / f"{name}.png")
    icon.save(OUTPUT / f"{name}.ico", sizes=SIZES)


if __name__ == "__main__":
    OUTPUT.mkdir(exist_ok=True)
    save("empty", render(0, None, "#ff4a5c"))
    # Adjacent colors share a fill level at the 10%, 20% and 25% boundaries.
    for level in range(25, 101, 5):
        save(f"healthy-{level}", render(level, "#0bb581", "#64dabc"))
    for level in (20, 25):
        save(f"warning-{level}", render(level, "#ffda18", "#ffe34c"))
    for level in range(10, 21, 5):
        save(f"low-{level}", render(level, "#ff781c", "#ff973f"))
    for level in (5, 10):
        save(f"critical-{level}", render(level, "#f4314a", "#ff4a5c"))
