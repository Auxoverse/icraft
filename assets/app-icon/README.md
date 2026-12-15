# iCraft app icon

The mark: a white hammer striking a stylized "i" (impact ticks included), white on a black
square tile. It was supplied by the project owner as the iCraft logo and app icon; the
original supplied PNG is kept here as `icraft-source.png` (1276x1170). See `LICENSE.txt`.

This replaces the previous raven icon, which was ArtCraft-team artwork. Per
`docs/brand/LICENSE-brand.txt`, forks and modified versions must replace the ArtCraft marks
with their own icon, which is what this directory now does. The interface colour tokens in
`crates/ui-egui/src/theme.rs` are unchanged by this rebrand.

## Geometry

The source is padded to a square (black, centred) and rendered at 1024 px: the full-bleed
black tile with the white mark. The macOS icons pad that tile onto Apple's 824/1024 icon
grid with a transparent margin; every other render uses the full tile.

## Files

File names are unchanged (machine names `craft-anything-*` and the bundle id
`ai.storyteller.craft-anything` stay as they were; only the artwork and the display name
changed):

- `icraft-source.png`: the supplied source artwork (1276x1170).
- `craft-anything.svg`: the master SVG, traced from the source (also the hicolor scalable icon).
- `craft-anything-1024.png`: 1024 px render of the tile.
- `craft-anything.icns`: macOS bundle icon.
- `craft-anything.ico`: Windows icon (16, 20, 24, 32, 48, 64, 128, 256).
- `hicolor/<size>/apps/ai.storyteller.craft-anything.png` (16-512) and
  `hicolor/scalable/apps/ai.storyteller.craft-anything.svg`: Linux icon theme.
- `trace.py`: traces the source PNG into the SVG master.
- `packaging/icons.sh`: regenerates every other file above from the SVG. The app draws the
  SVG itself at the exact pixel size (title bar, welcome screen); the window icon is the
  256 px PNG.

## Regenerate

```sh
# From the supplied source artwork (needs Pillow, NumPy and vtracer):
python3 trace.py icraft-source.png craft-anything.svg 1200
# Every render (needs resvg on PATH; the .icns needs macOS's iconutil):
packaging/icons.sh
```

The currently committed renders were produced from the same SVG master with Pillow,
ImageMagick and `iconutil` where `resvg` was unavailable; `packaging/icons.sh` remains the
canonical regeneration path.
