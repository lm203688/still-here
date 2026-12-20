# Echoes: Still Here

A gentle memory-anchor puzzle for iPhone and iPad, built with **Godot 4.8** (GL Compatibility). Based on book 27, *《我是谁还在吗》*. All UI copy is English; paid US$2.99; offline; no ads, accounts, subscriptions, or in-app purchases.

## What is in the box

- Six quiet rooms, **36 authored memories**, 108 stars, a daily anchor, two endings, local progress/settings, high-contrast and reduce-motion modes.
- Original procedural vector art (rose, memory wreath, 32 everyday-object icons, five synthesized sound cues).
- Release stills at three sizes: `shots/` (720×1280), `shots-tall/` (1320×2868), `shots-ipad/` (2064×2752) — 22 each.
- App Store frames: `store/iphone-01..06.png` (1320×2868) and `store/ipad-01..06.png` (2064×2752).
- English pages: `index.html`, `privacy.html`, `support.html`.
- Docs: `GDD.md`, `APP_STORE_METADATA.md`, this README, `export_presets.cfg`.
- CI: `.github/workflows/ci.yml` (Godot 4.8 rules + full playthrough + three-size stills + store frames).

## Run

```bash
godot --path . --editor            # optional: open in Godot 4.8
godot --path .                     # desktop play window 720×1280
godot --headless --path . --quit-after 3   # main-scene smoke test
```

## Test

```bash
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
```

Expected:
- `RULES PASS 2676 checks, 0 failures`
- `PLAYTHROUGH PASS 765 checks, 0 failures`

## Regenerate assets, stills and store frames

```bash
python3 tools/gen_assets.py

STILL_HERE_SHOT_DIR="$PWD/shots" \
  xvfb-run -a -s "-screen 0 720x1280x24" \
  godot --path . --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy \
  -s res://scripts/capture_shots.gd -- --capture

# Repeat with 1320x2868 -> shots-tall and 2064x2752 -> shots-ipad.
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

`shots/`, `shots-tall/`, `shots-ipad/`, and `docs/` contain `.gdignore` so Godot does not import them. `tests/`, `tools/`, screenshots, store frames, docs, Markdown and HTML are excluded from the iOS export preset.

## Controls

- Touch or mouse: tap an object around the circle in the order described by the clue card.
- A wrong tap is a slip. The thread stays intact; slips only affect stars (0 = 3★, 1–2 = 2★, 3+ = 1★).
- `CLEAR` appears when a partial thread exists and resets the current attempt.
- Keyboard not required; no hardware permissions requested.

## Save

Local JSON only: `user://still_here_save.json`.
Environment override for tests/captures: `STILL_HERE_SAVE=<path>`.
Stores level ID → best stars/best slips, `daily_done` date string, and settings (`sound`, `high_contrast`, `reduce_motion`). Missing or corrupt files fall back to defaults.

## Structure

```
project.godot            Godot project config (360×640 logical, portrait)
scenes/Studio.tscn       Main scene (one Control + scripts/main.gd)
scripts/data.gd          36 levels, 6 chapters, 32 objects, daily hash, endings
scripts/puzzle_state.gd  Per-level rules state
scripts/meta_state.gd    Local save, progression, settings
scripts/main.gd          Screens, navigation, UI helpers
scripts/memory_board.gd  Circular board, input, vector icons, thread
scripts/theme_art.gd     Title rose + beads illustration
scripts/garden_art.gd    36-bead memory wreath
scripts/rose_seal.gd     Solved-screen rose seal
scripts/star_row.gd      Vector stars
scripts/capture_shots.gd 22-shot deterministic capture driver
tests/                   Rules + full UI playthrough
tools/                   Audio generator + App Store frame compositor
assets/                  Icon, Lato fonts (OFL), generated WAV cues
```

## Release identity

- Bundle ID: `com.lixing.echoes.stillhere`
- SKU: `ECHOESSTILLHERE001`
- Apple Team: `98KA35Y747`
- Version 1.0 (Build 1), minimum iOS 16.0, Xcode 27 / iOS 27 SDK, portrait iPhone + iPad
- Paid US$2.99; all territories except mainland China; English only
- GitHub repo: `https://github.com/lm203688/still-here`
- GitHub Pages: `https://lm203688.github.io/still-here/` (`privacy.html`, `support.html`)
- App Store Connect App Apple ID: `6849969251` (public URL after release: `https://apps.apple.com/app/id6849969251`)

## Status

Content, tests, stills, store frames, pages, docs, CI, GitHub Pages, the Xcode 27 signed archive workflow, ASC metadata/privacy/availability/screenshots, Build 1, and App Review submission are complete. Version 1.0 / Build 1 was submitted on 2026-12-20T21:21:05Z and is **WAITING_FOR_REVIEW**. See `APP_STORE_METADATA.md` section 7 for the recorded IDs and checklist.

## Disclaimer

A gentle work of fiction about memory, family, and ordinary objects. Not medical advice and not a medical tool. All illustrations are original procedural drawings; no real people, brands, or medical institutions are depicted.