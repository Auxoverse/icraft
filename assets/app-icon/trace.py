"""Trace the supplied iCraft artwork into the app icon's master SVG.

The source is white artwork on a black background. It is padded to a square, binarised,
and traced with vtracer into white paths on a black 512 tile; every other icon file is
rendered from the SVG with packaging/icons.sh.
usage: python3 trace.py SOURCE OUT_SVG [WORK_PX]
"""
import re
import sys
import tempfile
from pathlib import Path

import numpy as np
import vtracer
from PIL import Image


def trace_white_on_black(square: Image.Image, work_px: int, d: Path) -> str:
    """One colour layer: vtracer's trace of the white mask, as path elements."""
    gray = square.convert("L").resize((work_px, work_px), Image.LANCZOS)
    mask = Image.fromarray(np.where(np.asarray(gray) > 128, 0, 255).astype(np.uint8))
    png, svg = d / "mask.png", d / "mask.svg"
    mask.save(png)
    if hasattr(vtracer, "convert_image_to_svg_py"):  # older vtracer (see original trace.py)
        vtracer.convert_image_to_svg_py(
            str(png), str(svg), colormode="binary", mode="spline", filter_speckle=4,
            corner_threshold=30, length_threshold=4.0, splice_threshold=45, path_precision=1)
        found = re.findall(r'<path d="([^"]+)"[^>]*transform="translate\(([-\d.]+),([-\d.]+)\)"', svg.read_text())
        return "".join(f'<path transform="translate({x} {y})" d="{p.strip()}"/>' for p, x, y in found)
    cfg = vtracer.Config(
        clustering="binary", mode="spline", filter_speckle=4, corner_threshold=30,
        length_threshold=4.0, splice_threshold=45, path_precision=1)
    vtracer.convert_file(str(png), str(svg), cfg)
    paths = re.findall(r"<path[^>]*/>|<path[^>]*>.*?</path>", svg.read_text(), re.S)
    # The traced shapes are the white mark; force them white on the black tile.
    return "".join(re.sub(r'fill="[^"]*"', 'fill="#ffffff"', p) for p in paths)


def main() -> None:
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    work_px = int(sys.argv[3]) if len(sys.argv) > 3 else 1200
    im = Image.open(src).convert("RGBA")
    side = max(im.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 255))
    square.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
    with tempfile.TemporaryDirectory() as td:
        mark = trace_white_on_black(square, work_px, Path(td))
    out.write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
        '<rect width="512" height="512" fill="#000000"/>'
        f'<g transform="scale({512 / work_px:g})" fill="#ffffff">{mark}</g></svg>\n',
        encoding="utf-8")


if __name__ == "__main__":
    main()
