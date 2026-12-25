"""Turn <text> in the logo SVGs into outlines. Godot's SVG importer ignores text, which left both plates blank.

Usage: python tools/outline_logo_text.py assets/art/dead_block_logo.svg ...   (needs fonttools)
"""
import html, re, sys
from pathlib import Path
from fontTools.misc.transform import Transform
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

FONTS = Path(__file__).parent.parent / "assets/fonts"
HEAD, NOTE = (TTFont(FONTS / f) for f in ("BebasNeue-Regular.ttf", "SpecialElite-Regular.ttf"))


def outline(match):
    attrs = dict(re.findall(r'([\w-]+)="([^"]*)"', match[1]))
    text = " ".join(html.unescape(match[2]).split())
    big = "Arial Black" in attrs["font-family"]
    font = HEAD if big else NOTE
    size = float(attrs["font-size"]) * (1.32 if big else 1.1)  # Bebas Neue is narrower than Arial Black
    gap = float(attrs.get("letter-spacing", 0)) * (1 if big else 0.6)
    glyphs, cmap, k = font.getGlyphSet(), font.getBestCmap(), size / font["head"].unitsPerEm
    names = [cmap.get(ord(c), "space") for c in text]
    width = sum(glyphs[n].width * k + gap for n in names) - gap
    x = float(attrs["x"]) - width * {"middle": 0.5, "end": 1}.get(attrs.get("text-anchor"), 0)
    y, pen = float(attrs["y"]) + (4 if big else 0), SVGPathPen(glyphs, lambda v: f"{v:.2f}".rstrip("0").rstrip("."))
    for n in names:
        glyphs[n].draw(TransformPen(pen, Transform(k, 0, 0, -k, x, y)))
        x += glyphs[n].width * k + gap
    keep = "".join(f' {a}="{attrs[a]}"' for a in ("fill", "stroke", "stroke-width") if a in attrs)
    return f'<path aria-label="{html.escape(text)}"{keep} d="{pen.getCommands()}"/>'


for name in sys.argv[1:]:
    path = Path(name)
    path.write_text(re.sub(r"<text ([^>]*)>(.*?)</text>", outline, path.read_text("utf8"), flags=re.S), "utf8", newline="\n")
