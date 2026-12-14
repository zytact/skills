---
name: compress-videos
description: Compress phone videos without visible quality loss while keeping metadata, or find duplicate videos. Use when asked to compress, shrink, or deduplicate videos.
---

# Compress videos

Re-encodes to HEVC via `hevc_nvenc` (sample SSIM >= 0.98) into `<dir>/compressed/`, leaving originals untouched. Scripts live in `scripts/` beside this file; run Python with `python3 -I`.

## Steps

1. **Setup.** Default folder: `/mnt/c/Users/<user>/Downloads`. Require `ffmpeg`, `ffprobe`, `exiftool`, `python3`; if missing, give the user `sudo apt install -y ffmpeg libimage-exiftool-perl` and wait.
2. **Duplicates.** Run `scripts/dupes.py <dir>` (`IDENTICAL` = byte match, `SHARED` = shared footage). Show pairs; user decides deletions.
3. **Compress.** Run `scripts/compress-dir.sh <dir>` in the background (serial: WSL has ~2 GB RAM). Outputs: `OK` (sizes, CQ, avg/min SSIM), `SKIP` (<15% smaller or quality missed), `FAIL` (not written; report reason), `EXISTS`.
4. **Report.** Table of before/after sizes, total saved, and `SKIP`/`FAIL` lines. Tell the user to check outputs before deleting originals.

## Caveats

`compress.sh` verifies key metadata (dates, GPS, camera/lens/Samsung/Android tags, rotation, size), identical timestamps, full-length SSIM >= 0.97, and 10-bit HDR (HLG/PQ). `udta.py` copies Samsung's private `udta` atoms as raw bytes (requires `moov` last). For iPhone videos, warn that per-frame tracks (face boxes, Live Photo sync, scene brightness), Dolby Vision (plays as HLG HDR), and two internal Apple maker-note tags do not survive.
