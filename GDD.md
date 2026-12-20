# Echoes: Still Here — Game Design Document

**Release 1.0** · Godot 4.8 · Apple-only (iPhone + iPad) · English only · US$2.99 paid · offline.

## 1. Premise and design pillars

Mira remembers her day in fragments: the cup, the kettle, the window light. The player helps her lay those fragments out around a circular memory table and tap them back into order, one anchor at a time.

- **Gentle, never failing.** No timer, no lives, no fail screen, no streak to lose. A wrong tap is a *slip* that leaves the thread intact and only affects the star rating.
- **Physical, legible verbs.** *Read → tap → thread.* One finger, one board, no scrolling paragraphs, no camera, no inventory.
- **Warm domestic scale.** Six rooms of an ordinary day; 36 short memories, each playable in under a minute.
- **Visible care.** Ivory paper, sage, dusty rose, soft rounded cards and a rose-and-bead garden that grows with progress.
- **Different from every other Echoes title.** Not a night-sea card narrative (Strangers at Sea), not a viewfinder (Silent Lens), not a timer arcade (Thirty Seconds). Still Here uses a circular tabletop, vertical tapping order and a memory-wreath Garden; its UI is light, low-contrast, pastel, and round.

## 2. Target player and session

- Players who enjoy calm, short logic puzzles and gentle family stories.
- Session length: 20–90 seconds per memory; 3–8 minutes per chapter; 20–35 minutes for the full garden.
- One-handed portrait play; supports mouse/touch through the same tap regions.

## 3. Core loop

1. **Read** the clue card: one short English sentence naming an ordered sequence of 3–5 objects.
2. **Tap** objects around the circular table in that order.
3. Correct tap → bead fills, thread extends, status line confirms ("That one holds. Keep going.").
4. Wrong tap → count as a slip, soft low chime, pink pulse on the tapped object, status "Not that one — try again."; already placed anchors remain. Progress never decreases.
5. Last target tap → **Anchor Held** screen: stars, slip count, rose-and-bead seal, chapter closing line when appropriate.
6. **Next Memory** advances; after the sixth memory of a chapter, a **Chapter Complete** screen opens the next room; after room six, the **Ending**.

The clue text states the order directly in natural language ("First the cup. Then the kettle. Last, the window.", "The kettle comes before the cup. The pills come after the cup."). The challenge is attention and vocabulary, not trick wording.

## 4. Scoring and progression

- **Stars per level:** 0 slips = 3 stars; 1–2 slips = 2 stars; 3+ slips = 1 star. A level never awards 0 stars and is recorded on completion regardless of slips.
- **Best result only:** replaying with fewer stars never downgrades the stored best. Ties with the same stars keep the lower slip count.
- **Unlock rule:** level *n* unlocks when level *n−1* is complete. Chapter *c* unlocks when chapter *c−1* has all six levels complete.
- **Total:** 36 anchors, 108 stars. Chapter complete = 6/6 held.
- **Daily Anchor:** one level selected by a stable weighted hash of the local system date (`YYYY-MM-DD`); does not require prior progression, does not change main best, and records the date locally. Replayable; no streak pressure.
- **Endings:** total ≥ 90 stars → warm ending **A HOUSE THAT REMEMBERS YOU**; otherwise → quiet ending **STILL HERE**. Both are positive and only shown after all 36 memories are held.

## 5. Content map (6 chapters × 6 levels)

| Ch | Room | Pool of everyday objects | Levels (title — target order) |
| --- | --- | --- | --- |
| 01 | Morning Table | cup, kettle, spoon, pills, napkin, window | 01 The First Cup — cup→kettle→window; 02 Kettle Song — kettle→spoon→pills; 03 Open Window — window→cup→napkin; 04 Two Pills — kettle→cup→pills; 05 Four Small Steps — napkin→spoon→cup→window; 06 Whole Morning — kettle→pills→spoon→napkin→window |
| 02 | Hallway Light | shoes, coat, key, umbrella, mirror, lamp | 07 Shoes by the Door — shoes→coat→mirror; 08 A Grey Umbrella — umbrella→shoes→key; 09 Coat and Key — coat→key→lamp; 10 Mirror, Then Rain — mirror→coat→umbrella→shoes; 11 The Hall Lamp — key→lamp→mirror→coat; 12 Six Steps Out — shoes→umbrella→coat→key→lamp |
| 03 | Kitchen Hands | bowl, chopsticks, teapot, towel, jar, timer | 13 Bowl and Chopsticks — bowl→chopsticks→towel; 14 Tea Before Rice — teapot→bowl→timer; 15 The Jar Lid — jar→teapot→towel; 16 Steam and Timer — chopsticks→bowl→teapot→timer; 17 Drying Hands — towel→jar→bowl→chopsticks; 18 The Kitchen Clock — teapot→timer→bowl→chopsticks→towel |
| 04 | Front Door | slippers, bag, letter, stamp, bell, mat | 19 Slippers and Mat — slippers→mat→bell; 20 Stamp the Letter — letter→stamp→bag; 21 Doorbell — mat→slippers→letter; 22 Pack the Letter — letter→stamp→bag→bell; 23 Slippers and Bag — bag→letter→slippers→bell; 24 At the Threshold — letter→stamp→bag→slippers→mat |
| 05 | Evening Room | radio, shawl, photo, clock, rose, curtain | 25 Draw the Curtain — curtain→clock→radio; 26 Shawl and Photograph — shawl→photo→clock; 27 One Red Rose — rose→radio→shawl; 28 The Radio Hour — photo→curtain→clock→rose; 29 Lamplight — clock→radio→photo→shawl; 30 Evening Closes — curtain→rose→radio→shawl→photo |
| 06 | Still Here | candle, book, cup, key, photo, rose, clock (7 objects) | 31 A Candle and a Cup — cup→candle→book; 32 Key to the Garden — key→photo→rose; 33 A Book of Afternoons — book→cup→clock; 34 Four Bright Anchors — candle→photo→key→rose; 35 The Whole Day — cup→book→photo→candle→rose; 36 Still Here — rose→key→cup→book→photo |

Each level's board contains the full chapter pool (6 objects; 7 in chapter 6), deterministically arranged around the circle with a coprime-step permutation seeded by chapter and local index. All non-target pool objects act as distractors. A clue always mentions every target object, and no target repeats.

Chapter epigraphs/closings:
- 01 "The day begins with small things. A cup. A kettle. Light on the sill." / "The morning holds together now, one small thing after another."
- 02 "She stops in the hallway, certain she came this way for something." / "The hallway remembers her footsteps. The light stays on."
- 03 "Her hands remember what her mind lets go. They reach for the bowl." / "The kitchen is warm. Her hands knew the way all along."
- 04 "A letter waits by the mat. It has been waiting all morning." / "The letter is in her bag now. She remembers writing it."
- 05 "The room grows blue. One by one, the objects come back." / "The lamp is on. The rose is open. Evening has a shape again."
- 06 "She lays the day around her like a garden. Nothing is lost; it is only resting." / "She is here. The garden is small, and it is hers."

## 6. Interface and navigation

- **Title:** vector rose, thread, three beads; `STILL HERE`; Start/Continue; Daily Anchor; Garden; How to Play; Settings. Start opens the next uncompleted chapter card (or the Ending if all 36 are held).
- **Garden:** 36-bead memory wreath around a rose; six chapter cards in a 2×3 grid showing held count and stars; locked cards are disabled. `SEE WHAT STAYS · ENDING` appears once all 36 are held.
- **Chapter card:** chapter number/title/epigraph; held and stars summary; six memory rows with title, status, stars; the next uncompleted memory is highlighted; locked rows are disabled.
- **Level:** top bar (Back, chapter/daily label, 01/06); clue card ("SHE REMEMBERS", title, clue, progress); circular MemoryBoard; bottom status line, slips counter, CLEAR button when a partial thread exists.
- **Solved:** anchor title and clue, 3-star row, result panel, rose-and-three-bead seal, chapter closing line on memory 6, Next/Read Again/Back.
- **Chapter Complete:** star row, "THE ROOM HOLDS", chapter closing quote, garden art, continue.
- **Ending:** full wreath, warm/quiet title and body, totals, Read the Garden.
- **How to Play:** four numbered cards (Read, Tap, Slips, Rooms) plus fiction/medical disclaimer.
- **Settings:** Sound, High Contrast, Reduce Motion toggles; local data summary; Back; Reset All Progress with confirmation overlay.

## 7. Art and audio direction

- Palette: ivory `#F7F3E9`, paper `#FFFDF8`, ink `#3A3335`, muted `#7D6F6C`, dusty rose `#C9858D`, sage `#7E9A7C`, ochre `#D5A24F`, warm line `#DDD0C2`.
- High contrast: black background, white ink, yellow `#FFE14D`, mint `#8FF2BD`.
- Rose is built from layered circles/arcs; thread is a polyline; beads are circles with highlights; chapter colors: rose, sage, ochre, slate, mauve, sage.
- MemoryBoard: circular table, 36–48 px cards, icon + lowercase label below; placed objects get an accent ring and check bead; thread runs from the central hub through placed nodes. All 32 object icons are original procedural vector drawings (no bitmap assets, no real brands or persons).
- Motion: gentle floating petals on Title (disabled by Reduce Motion); tap pulses and slip wobble (reduced or disabled under Reduce Motion). Board itself is otherwise still.
- Audio: five original synthesized sine cues generated by `tools/gen_assets.py` — `tap`, `slip`, `hold`, `complete`, `chapter` (soft, low amplitude; optional via Sound).

## 8. Save data and privacy

- Path: `user://still_here_save.json` (override for tests/capture: env `STILL_HERE_SAVE`).
- Schema: `{"version":1,"levels":{"1_1":{"stars":3,"best_mistakes":0},...},"daily_done":"YYYY-MM-DD","settings":{"sound":true,"high_contrast":false,"reduce_motion":false}}`.
- Corrupt/missing JSON falls back to empty defaults without crashing; writes are local only.
- No network code, no permission requests, no ads/analytics/IAP/subscriptions, no accounts.
- Content disclaimer on How to Play, Support page, store description, and review notes: gentle fiction, not medical advice or a medical tool.

## 9. Accessibility and device support

- Portrait iPhone + iPad; layouts scale from 360×640 logical to 1032×1376 logical and from 720×1280 to 2064×2752 physical.
- Tap targets: object nodes are at least ~44 pt wide on phone, with a 12 px enlarged hit radius; primary buttons ≥44 pt tall; secondary controls ≥30 pt.
- High contrast and Reduce Motion settings; large text in clue card (15 pt logical / 30 px @2x) and buttons; color is never the only information channel (check marks, labels, status text, star shapes).
- No orientation support, no dark mode requirement (light ivory is the default brand; high contrast provides a dark alternative).

## 10. Technical structure

- `scripts/data.gd` — 32 objects, 6 chapters, 36 levels, deterministic board arrangement, star mapping, daily hash, ending tiers.
- `scripts/puzzle_state.gd` — per-level state machine (`idle → playing → solved`), slip rules, clear/restart.
- `scripts/meta_state.gd` — local save, best-result merge, chapter/level unlock, settings, reset.
- `scripts/main.gd` — all screens, navigation, sound playback, high contrast palette.
- `scripts/memory_board.gd` — circular board drawing, touch hit-testing, vector icons, thread, feedback.
- `scripts/theme_art.gd`, `scripts/garden_art.gd`, `scripts/rose_seal.gd`, `scripts/star_row.gd` — deterministic vector art.
- `scripts/capture_shots.gd` — 22-shot capture driver (720×1280 / 1320×2868 / 2064×2752).
- `tests/test_rules.gd` — data, clue consistency, stars, all-36 puzzle paths, save persistence/corruption.
- `tests/test_playthrough.gd` — full 36-level UI playthrough, chapter unlocks, warm ending, replay, clear, daily, settings, reset.

## 11. Verification summary

- Rules: **2676 checks, 0 failures**.
- Playthrough: **765 checks, 0 failures**.
- Startup smoke: `--headless --path . --quit-after 3` — no errors; `run/main_scene="res://scenes/Studio.tscn"` confirmed.
- Screenshots: 22 × 3 sizes (720×1280, 1320×2868, 2064×2752); contact sheets reviewed.
- Store frames: 6 iPhone (1320×2868) + 6 iPad (2064×2752), composed only from real captures.

## 12. Known boundaries / future (not in 1.0)

- No audio narration, no localization beyond English, no iCloud sync, no Mac Catalyst build, no Game Center achievements.
- No timed modes, hint currency, or paid extras; the game is complete as a single purchase.
- No medical claims, diagnosis, or therapeutic outcome is stated anywhere. If a future version touches health topics more directly, revisit ASC health-related questionnaire answers and privacy disclosures.