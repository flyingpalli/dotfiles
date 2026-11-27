#!/usr/bin/env python3
"""Generate a minimal TrueType font with subtle rounded-rectangle endcaps for Polybar.

U+E0B6 = left rounded-rectangle cap
U+E0B4 = right rounded-rectangle cap

Vertical span is exactly 1.0 * em (from -200 to +800 on UPM=1000), so pixelsize=H
renders at exact height H pixels with a ~22% corner radius instead of a 50% oval.
"""

from pathlib import Path
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen


UPM = 1000
ASCENT = 800
DESCENT = -162
Y_TOP = 800
Y_BOT = -145
WIDTH = 380
RADIUS = 200
# Quadratic Bezier approximation factor for a quarter circle (tan(pi/8) ~= 0.4142)
K = round(RADIUS * 0.41421356)


def make_left_cap():
    """Left rounded-rectangle cap: rounded top-left and bottom-left, flat right edge."""
    pen = TTGlyphPen(None)
    # Draw clockwise outer contour in TrueType coordinates
    # Right edge (flat) at x = WIDTH, left edge at x = 0
    # Slight +10 overlap on right seam prevents subpixel hairline gaps next to %{B}
    r_edge = WIDTH + 12
    y_bot = Y_BOT
    y_top = Y_TOP
    r = RADIUS

    pen.moveTo((r_edge, y_top))
    pen.lineTo((r_edge, y_bot))
    pen.lineTo((r, y_bot))
    # Bottom-left quarter circle from (r, y_bot) to (0, y_bot + r)
    pen.qCurveTo((r - K, y_bot), (0, y_bot + r - K), (0, y_bot + r))
    pen.lineTo((0, y_top - r))
    # Top-left quarter circle from (0, y_top - r) to (r, y_top)
    pen.qCurveTo((0, y_top - r + K), (r - K, y_top), (r, y_top))
    pen.closePath()
    return pen.glyph()


def make_right_cap():
    """Right rounded-rectangle cap: flat left edge, rounded top-right and bottom-right."""
    pen = TTGlyphPen(None)
    # Slight -12 overlap on left seam prevents subpixel hairline gaps next to %{B}
    l_edge = -12
    y_bot = Y_BOT
    y_top = Y_TOP
    r = RADIUS
    w = WIDTH

    pen.moveTo((l_edge, y_top))
    pen.lineTo((w - r, y_top))
    # Top-right quarter circle from (w - r, y_top) to (w, y_top - r)
    pen.qCurveTo((w - r + K, y_top), (w, y_top - r + K), (w, y_top - r))
    pen.lineTo((w, y_bot + r))
    # Bottom-right quarter circle from (w, y_bot + r) to (w - r, y_bot)
    pen.qCurveTo((w, y_bot + r - K), (w - r + K, y_bot), (w - r, y_bot))
    pen.lineTo((l_edge, y_bot))
    pen.closePath()
    return pen.glyph()


def make_notdef():
    pen = TTGlyphPen(None)
    return pen.glyph()


def main() -> None:
    out_path = Path("/home/paskal/dotfiles/.local/share/fonts/PolybarCaps.ttf")
    out_path.parent.mkdir(parents=True, exist_ok=True)

    fb = FontBuilder(UPM, isTTF=True)
    fb.setupGlyphOrder([".notdef", "leftcap", "rightcap"])
    fb.setupCharacterMap({0xE0B6: "leftcap", 0xE0B4: "rightcap"})

    fb.setupGlyf({
        ".notdef": make_notdef(),
        "leftcap": make_left_cap(),
        "rightcap": make_right_cap(),
    })

    fb.setupHorizontalMetrics({
        ".notdef": (WIDTH, 0),
        "leftcap": (WIDTH, 0),
        "rightcap": (WIDTH, -12),
    })

    fb.setupHorizontalHeader(ascent=ASCENT, descent=DESCENT)
    fb.setupNameTable({
        "familyName": "PolybarCaps",
        "styleName": "Regular",
    })
    fb.setupOS2(
        sTypoAscender=ASCENT,
        sTypoDescender=DESCENT,
        usWinAscent=ASCENT,
        usWinDescent=-DESCENT,
    )
    fb.setupPost()
    fb.save(str(out_path))
    print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()
