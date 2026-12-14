# Tools

Headless CLIs, one photo per call. Windows paths (not on PATH):
- `C:\Program Files\LightCraft\lightcraft-cli.exe`
- `C:\Program Files\ArtCraft\PhotoCraft\photocraft-cli.exe`

Check current features via `lightcraft-cli controls` and `photocraft-cli commands --json --filter <text>`. Write 1400 px previews to temp; view every render before describing it.

## LightCraft

```
lightcraft-cli render <in> -o <out> --size 1400 --set light.exposure=-0.15 --set mixer.green.hue=-50
```

- Reads HEIC, JPEG, raw (viewer cannot open HEIC, so render with no `--set` to see originals).
- Format follows extension; write `.png` before PhotoCraft to avoid double JPEG compression. Omit `--size` for full size.
- `wb.temp`: absolute Kelvin (6500 neutral; higher = warmer).
- Profiles: `--settings f.json` with `{"profile":{"id":"lc.mono","amount":100}}` (`lightcraft-cli run --demo profiles.list`).
- Groups: `light`, `wb`, `color`, `mixer.<colour>.hue|sat|lum`, `grading.shadows|midtones|highlights.hue|sat`, `curve`, `effects`, `grain`, `vignette`, `bw`, `calibration`, `lensBlur`.
- Key grade sliders: negative `mixer.green.hue`/`lum` (olive/deep foliage); `mixer.blue.sat` ~-90 + `mixer.blue.lum` up (cream sky); `mixer.orange.sat`/`red.sat` down 10 to 30 on warm grades (skin); `grading.highlights` (warmth), `grading.shadows` (warm/teal); negative `effects.texture`/`clarity` (remove sharp phone look).

## PhotoCraft

```
photocraft-cli run <in> --cmd <id> --params '<json>' --cmd <id> --params '<json>' --out <out> --quality 92
```

Sequential `--cmd`/`--params` pairs, one `--out` per call. `.pcraft` keeps layers (`photocraft-cli info <file>`). `layer.duplicate` selects the copy. Blend modes are camelCase (`screen`, `softLight`). Omit blend step to debug a layer alone.

### Glow (opacity `0.3`-`0.45`; `softLight` boosts sat/contrast, `screen` washes blacks/skin)

```
--cmd layer.duplicate --params '{"name":"glow"}'
--cmd filter.blur.gaussianBlur --params '{"radius":16}'
--cmd layer.setProps --params '{"blend":"softLight","opacity":0.4}'
--cmd layer.flattenImage
```

### Halation

```
--cmd layer.duplicate --params '{"name":"halation"}'
--cmd image.adjustments.levels --params '{"inBlack":225,"inWhite":255}'
--cmd filter.blur.gaussianBlur --params '{"radius":18}'
--cmd image.adjustments.levels --params '{"inBlack":0,"inWhite":28,"gamma":1.2,"red":{"outWhite":255},"green":{"outWhite":95},"blue":{"outWhite":45}}'
--cmd layer.setProps --params '{"blend":"screen","opacity":0.8}'
--cmd layer.flattenImage
```

Tune first `inBlack` per photo (view layer alone: lights in, sky out). Second levels step is mandatory (blur spreads light thin); use per-channel `outWhite` (`colorize` dims it).

## Scaling

Radii above assume 1400 px long edge. For full-size export, multiply radii by `long edge / 1400` (4032 px -> glow 46, halation 52); keep opacities/levels unchanged.
