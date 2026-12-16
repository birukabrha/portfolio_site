# Biruk Abrha: BA monogram

A one-line monogram: a single continuous stroke draws the **B**, runs along a
shared baseline and climbs into a Λ-shaped **A**. A lime dot stands in for
the A's crossbar.

## Files

| File | Use |
| --- | --- |
| `ba-logo-mark.svg` | Primary mark: brand gradient on a transparent background. Best on dark backgrounds. |
| `ba-logo-tile.svg` | Mark on a dark rounded tile: app icons, favicons, avatars |
| `ba-logo-maskable.svg` | Full-bleed square, mark inside the 80% safe zone: Android adaptive / PWA maskable icons |
| `ba-logo-mono-white.svg` | Single colour, white: photos, dark print |
| `ba-logo-mono-black.svg` | Single colour, near-black (`#07080D`): light backgrounds, print |
| `png/…-{size}.png` | Raster exports (transparent where applicable): mark 256/512/1024, tile 32/64/180/192/512/1024, maskable 192/512, mono 512 |

## Spec

- **Grid:** 512 × 512 viewBox, stroke width 44, round caps and joins.
- **Path:** `M135 250 A57 57 0 0 0 135 136 H78 V376 H290 L362 136 L434 376 M78 250 H145 A63 63 0 0 1 145 376`
- **Dot:** centre (362, 302), radius 17.
- **Gradient:** linear, (56,114) → (456,398): `#C8F65A` → `#3DD9F5` → `#8B6CFF`.
- **Tile background:** `#07080D` with a `#1A1F2E` radial highlight, corner radius 120.
- **Clear space:** at least the dot's diameter × 2 on every side.
- **Minimum size:** 16 px (tile) / 20 px (mark).

The Flutter portfolio paints the same geometry natively in `lib/widgets/ba_logo.dart`
(`BaLogo` widget, with a `progress` parameter for draw-on animations).
The draw order runs left to right, so a stroke animation "writes" BA.

## Using it in another Flutter project

Copy the SVGs/PNGs, or copy `ba_logo.dart` for a dependency-free, animatable widget.
For SVGs, add `flutter_svg` and use `SvgPicture.asset('assets/brand/ba-logo-mark.svg')`.
For launcher icons, point `flutter_launcher_icons` at
`png/ba-logo-tile-1024.png` (and `png/ba-logo-maskable-512.png` for the adaptive foreground).
