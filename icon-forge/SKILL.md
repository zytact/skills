---
name: icon-forge
description: Design an SVG logo/icon + maskable variant and output PNG/ICO export commands, manifest.json, and framework registration. Use when creating a web or PWA icon set from scratch.
version: 1.1.0
---

# Icon Forge

Produce a complete web/PWA icon set: canonical `icon.svg`, `icon-maskable.svg`, rasterization commands, `manifest.json` icons, and framework wiring.

## Phase 1: Brief

Silently detect project layout first and confirm in one line (ask if ambiguous):
- **Next.js App Router** (`next.config.*` or `"next"` in `package.json` + `app/`): `ICONS_DIR=public/icons`, `FAVICON_DIR=app`.
- **Next.js Pages / Vite / CRA / other `package.json`**: `ICONS_DIR=public/icons`, `FAVICON_DIR=public`.
- **No `package.json`**: `ICONS_DIR=.`, `FAVICON_DIR=.`.

Infer what you can from `manifest.json` or brand styles, then ask in one message (use question tool if available):
1. Brand/project name
2. Style (minimal, bold, geometric, organic, illustrative, mascot, lettermark)
3. Color palette (hex values or mood)
4. Scope (favicon only, full PWA set, or both)

## Phase 2: SVG design

Invoke `frontend-design` with the brief and these non-negotiable constraints:
- Single `<svg viewBox="0 0 512 512" xmlns="http://www.w3.org/2000/svg">`
- No external URLs, `<image>`, `@import`, Google Fonts (convert text to `<path>`), or JS
- Must read clearly at 16x16; output as separate labeled `svg` code blocks:
  - **`icon.svg`:** full canvas (transparent or solid background).
  - **`icon-maskable.svg`:** full-bleed solid `<rect width="512" height="512" fill="<brand-bg-color>"/>` (no transparency) with artwork scaled to ~80% and centered inside the Android safe zone.

## Phase 3: PNG and ICO export

Output only the matching directory setup (`mkdir -p $ICONS_DIR $FAVICON_DIR` when non-`.`) plus copy-paste commands for all three toolchains so the user can pick what is installed.

Generate 11 PNGs (`favicon-{16,32,48}.png`, `apple-touch-icon.png` at 180, `icon-{64,128,192,256,512}.png` from `icon.svg`; `icon-{192,512}-maskable.png` from `icon-maskable.svg`) plus combined `$FAVICON_DIR/favicon.ico`:

```bash
# Pick one render_svg function:
# A) rsvg-convert (recommended): render_svg() { rsvg-convert -w "$1" -h "$1" "$2" -o "$3"; }
# B) Inkscape:                   render_svg() { inkscape --export-filename="$3" -w "$1" -h "$1" "$2"; }
# C) ImageMagick (less accurate): render_svg() { convert -background none -resize "${1}x${1}" "$2" "$3"; }

for s in 16 32 48 64 128 180 192 256 512; do
  out="$ICONS_DIR/icon-${s}.png"
  [[ $s == 180 ]] && out="$ICONS_DIR/apple-touch-icon.png"
  [[ $s == 16 || $s == 32 || $s == 48 ]] && out="$ICONS_DIR/favicon-${s}.png"
  render_svg "$s" icon.svg "$out"
done
render_svg 192 icon-maskable.svg "$ICONS_DIR/icon-192-maskable.png"
render_svg 512 icon-maskable.svg "$ICONS_DIR/icon-512-maskable.png"
convert "$ICONS_DIR"/favicon-{16,32,48}.png "$FAVICON_DIR/favicon.ico"
```

Optional Next.js App Router auto-discovery: `cp $ICONS_DIR/icon-512.png app/icon.png && cp $ICONS_DIR/apple-touch-icon.png app/apple-icon.png`.

## Phase 4: manifest.json and wiring

Output `manifest.json` `icons` with separate `"any"` and `"maskable"` entries (never deprecated `"any maskable"`), using `/icons/` paths:

```json
"icons": [
  { "src": "/icons/icon-192.png", "sizes": "192x192", "type": "image/png", "purpose": "any" },
  { "src": "/icons/icon-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any" },
  { "src": "/icons/icon-192-maskable.png", "sizes": "192x192", "type": "image/png", "purpose": "maskable" },
  { "src": "/icons/icon-512-maskable.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
]
```

**Next.js App Router** (`app/layout.tsx`, omit `icons` if using `app/icon.png` + `app/apple-icon.png`):
```ts
export const metadata: Metadata = {
  icons: {
    icon: [
      { url: '/icons/favicon-16.png', sizes: '16x16', type: 'image/png' },
      { url: '/icons/favicon-32.png', sizes: '32x32', type: 'image/png' },
    ],
    apple: '/icons/apple-touch-icon.png',
  },
}
```

**Other frameworks:**
```html
<link rel="icon" type="image/png" sizes="16x16" href="/icons/favicon-16.png">
<link rel="icon" type="image/png" sizes="32x32" href="/icons/favicon-32.png">
<link rel="icon" type="image/x-icon" href="/favicon.ico">
<link rel="apple-touch-icon" sizes="180x180" href="/icons/apple-touch-icon.png">
```

Deliver all five items before finishing: `icon.svg`, `icon-maskable.svg`, export commands, `manifest.json` icons, and framework wiring.
