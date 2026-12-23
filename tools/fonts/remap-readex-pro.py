"""Remap Readex Pro's weight axis so that Arabic sits well beside Inter.

Flutter applies one set of font variations to a whole text style,
including its fallback fonts, so the Arabic font can't be given its own
weight there.  Instead, give the font file an axis where asking for
500 gives the 400 design, 600 gives 500, and 700 gives 600.

Usage: remap-readex-pro.py SOURCE.ttf DEST.ttf
"""

import sys

from fontTools.ttLib import TTFont
from fontTools.varLib.models import piecewiseLinearMap

DESIGN_WEIGHT_FOR = {400: 400, 500: 400, 600: 500, 700: 600, 800: 700}


def main() -> None:
    source, dest = sys.argv[1:]
    font = TTFont(source)
    [axis] = [a for a in font["fvar"].axes if a.axisTag == "wght"]
    old_max = axis.maxValue
    assert (axis.defaultValue, old_max) == (400, 700)
    axis.maxValue = max(DESIGN_WEIGHT_FOR)

    avar = font["avar"].segments
    old_map = avar["wght"]
    new_map = {k: v for k, v in old_map.items() if k < 0}
    for weight, design in DESIGN_WEIGHT_FOR.items():
        position = (weight - 400) / (axis.maxValue - 400)
        new_map[position] = piecewiseLinearMap((design - 400) / (old_max - 400), old_map)
    avar["wght"] = new_map

    # The style attributes table repeats the axis ranges; Flutter doesn't use it.
    if "STAT" in font:
        del font["STAT"]
    font.save(dest)


if __name__ == "__main__":
    main()
