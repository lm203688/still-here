# Echoes: Still Here — App Store Release Metadata (1.0, Build 1)

Draft copy deck for App Store Connect. All user-facing copy is English (U.S.) only.
Release identity: **Apple-only**, iPhone + iPad, portrait, iOS 16.0+, Xcode 27 / iOS 27 SDK.
Bundle ID `com.lixing.echoes.stillhere` · SKU `ECHOESSTILLHERE001` · Apple Team `98KA35Y747`.

---

## 1. Store listing

- **App Name (30):** `Echoes: Still Here` (18)
- **Subtitle (30):** `A Gentle Memory Anchor Puzzle` (29)
- **Promotional Text (170):**
  `Read a small clue. Tap the next everyday object. Thread the day back together in a calm, fully offline puzzle with no timer and no fail.` (136)
- **Keywords (100):** `memory,puzzle,relaxing,gentle,story,rose,calm,offline,no ads,cozy,family,anchor` (79)
- **Primary Category:** Games > Puzzle
- **Secondary Category:** Games > Casual
- **Age Rating target:** 4+ (final rating comes from the App Store Connect questionnaire; answer all content items None/false — no violence, profanity, horror, gambling, contests, user-generated content, advertising, or unrestricted web access).
- **Price:** US$2.99 (paid download, no in-app purchases, no subscriptions, no ads).
- **Availability:** All App Store territories except mainland China. Keep Hong Kong, Macau, Taiwan, and all other overseas territories selected.
- **Languages:** English (U.S.) only.
- **Copyright:** `2026 Lixing`
- **Support URL:** `https://lm203688.github.io/still-here/support.html`
- **Privacy Policy URL:** `https://lm203688.github.io/still-here/privacy.html`
- **Marketing URL:** `https://lm203688.github.io/still-here/`
- **Support email:** `lm203688@gmail.com`

### Description

```
Some things stay. Find what remains.

Echoes: Still Here is a quiet memory-anchor puzzle about Mira, who remembers her day in small pieces: a cup, a kettle, a key, a rose by the window. Each clue holds the order of a few ordinary things. Read it, tap the objects around the circle in that order, and watch a gentle thread gather the day back together.

No timer. No fail screen. No rush.

HOW IT PLAYS
• Read the small clue on the soft card at the top.
• Tap the memory objects around the circular board in the order the clue describes.
• Every correct tap adds a bead to the thread and brightens the path.
• A wrong tap is only a slip: the thread stays in place, and you can try again.
• Zero slips earns 3 stars, one or two slips earns 2, more earns 1. Every completed memory stays completed.

SIX QUIET ROOMS
• Morning Table — a cup, a kettle, light on the sill.
• Hallway Light — shoes, coat, key, umbrella.
• Kitchen Hands — teapot, bowl, chopsticks, timer.
• Front Door — a letter, a stamp, slippers by the mat.
• Evening Room — curtain, radio, photograph, one red rose.
• Still Here — the whole day gathered like a garden.

THIRTY-SIX SMALL MEMORIES
Six rooms, six memory anchors in each, 108 stars to earn. Hold all six memories in a room to open the next room. Replay any memory whenever you like.

A DAILY ANCHOR
One single memory is selected for each date. Finish it in a quiet minute and come back tomorrow for another.

DESIGNED TO BE GENTLE
• Fully offline and fully playable with one finger.
• No ads, no accounts, no subscriptions, no in-app purchases, no notifications.
• Soft sounds and optional high-contrast and reduce-motion settings.
• Progress, stars, and settings are saved only on this device.
• All artwork is original procedural illustration; no camera, microphone, contacts, photos, or health data are requested.

A NOTE ON THE STORY
Echoes: Still Here is a work of fiction about memory, family, and ordinary objects. It is not a medical tool and does not offer diagnosis, treatment, or medical advice.

Some things stay. Start with the next small one.
```

### What's New (version 1.0)

```
First release. Thirty-six small memories, six quiet rooms, one daily anchor, and a garden that stays on your device.
```

---

## 2. App Privacy

**Privacy label:** Data Not Collected.

- No data is collected, transmitted, sold, or shared.
- No third-party SDKs, no analytics, no advertising networks, no account system, and no network calls.
- The app writes one local JSON save at `user://still_here_save.json` containing: completed level IDs, best stars/slips, optional daily-anchor date string, and three local settings (sound, high contrast, reduce motion). It never leaves the device.
- Tracking: **No** (`NSPrivacyTracking = false`); no tracking domains; no collected data types.
- The app requests **no** privacy-sensitive permissions: no camera, photo library, microphone, contacts, location, health data, tracking, local network, or notifications.

Privacy policy page: `privacy.html` (published at `https://lm203688.github.io/still-here/privacy.html`).

---

## 3. Age Rating questionnaire — expected answers

| Section | Answer |
| --- | --- |
| Cartoon or Fantasy Violence | None |
| Realistic Violence | None |
| Prolonged Graphic or Sadistic Realistic Violence | None |
| Profanity or Crude Humor | None |
| Mature/Suggestive Themes | None |
| Horror/Fear Themes | None |
| Medical/Treatment Information | None |
| Alcohol, Tobacco, or Drug Use | None |
| Gambling or Contests | None |
| Sexual Content or Nudity | None |
| Simulated Gambling | None |
| User-Generated Content | No |
| Advertising | No |
| In-App Purchases | No |
| Unrestricted Web Access | No |
| Age Assurance / Social Media / Health Topics | No / None (answer the boolean questions as false; follow the live ASC form wording) |

Expected result: **4+**.

---

## 4. App Review notes

```
Echoes: Still Here is a fully offline, paid (US$2.99) single-player puzzle game. No sign-in, account, subscription, ad, or in-app purchase is required or offered.

How to play: a clue card names a short sequence of everyday objects (for example: "First the cup. Then the kettle. Last, the window."). Tap the matching objects around the circular board in that order. Each tap completes the next anchor; tapping an object out of order counts as a gentle slip, never a failure and never a loss of progress. Zero slips earns 3 stars, 1–2 slips earns 2 stars, 3+ slips earns 1 star. Every level can be completed and replayed. Six rooms of six memories are available; a room opens after the previous room's six memories are held.

No permissions are requested. There are no network requests. The game is a gentle fictional story about memory and family, not a medical or health app; this is stated on the How to Play and Support pages. All artwork (rose, beads, everyday objects) is original procedural vector drawing generated in-app.

Review device: any iPhone or iPad on iOS 16.0 or later. Landscape is not used; orientation is portrait only.
```

---

## 5. Screenshot mapping (6 iPhone + 6 iPad)

ASC upload slots verified in earlier releases:
- iPhone 6.7" portrait: `APP_IPHONE_67` — **1320 × 2868**
- iPad Pro 12.9" portrait: `APP_IPAD_PRO_3GEN_129` — **2064 × 2752**

| # | Source screenshot | Store caption | iPhone file | iPad file |
| --- | --- | --- | --- | --- |
| 1 | `04_level1_start.png` | She keeps losing the end of the day. | `store/iphone-01.png` | `store/ipad-01.png` |
| 2 | `06_level1_two_anchors.png` | Anchor one small thing at a time. | `store/iphone-02.png` | `store/ipad-02.png` |
| 3 | `11_level6_four_anchors.png` | Read the clue. Thread the order. | `store/iphone-03.png` | `store/ipad-03.png` |
| 4 | `08_level2_wrong_tap.png` | No timer. No fail. Only gentle slips. | `store/iphone-04.png` | `store/ipad-04.png` |
| 5 | `13_garden_progress.png` | Thirty-six memories. One thread. | `store/iphone-05.png` | `store/ipad-05.png` |
| 6 | `21_ending_warm.png` | Tie the day back to the person you were. | `store/iphone-06.png` | `store/ipad-06.png` |

All six store frames for each family are composed from real in-game captures at 1320 × 2868 and 2064 × 2752. Do not upload raw `shots/` files to App Store Connect.

---

## 6. Version / build identity

- Version: `1.0`
- Build: `1`
- Minimum iOS: `16.0`
- Devices: iPhone + iPad, portrait only (`targeted_device_family = 0`)
- Engine: Godot 4.8 stable (GL Compatibility)
- iOS toolchain: Xcode 27 / iOS 27 SDK (do not use Xcode 26 / iOS 26.2 channel for new submissions)
- Export preset: `export_presets.cfg` (`iOS`, `application/export_project_only=true`, Team `98KA35Y747`)
- Main scene smoke test: `run/main_scene="res://scenes/Studio.tscn"` — verified; earlier apps were rejected for a missing main scene, so keep this check before upload.
- No third-party analytics, ads, or payment SDKs.

---

## 7. Publication checklist

- [x] 36 authored levels, full rules, local save, daily anchor, settings, ending logic.
- [x] Rules test: `RULES PASS 2676 checks, 0 failures`.
- [x] Full UI playthrough: `PLAYTHROUGH PASS 765 checks, 0 failures`.
- [x] Startup smoke test (`--headless --path . --quit-after 3`) — no errors.
- [x] 22 real screenshots at 720 × 1280, 1320 × 2868, and 2064 × 2752.
- [x] 6 iPhone + 6 iPad App Store frames in `store/`.
- [x] English landing, privacy, support pages and local docs.
- [x] iOS-only export preset.
- [x] Godot test + three-size screenshot + store-frame CI workflow (`.github/workflows/ci.yml`), locally mirrored check.
- [x] Create GitHub repo `lm203688/still-here`, push, enable GitHub Pages, verify 3 URLs return 200.
  - Repo: `https://github.com/lm203688/still-here` (release commit `95a8cdf`, docs `cf0ae65`); Pages: `https://lm203688.github.io/still-here/`, `/privacy.html`, `/support.html` — all HTTP 200.
  - GitHub CI run `50678299640` success (rules, playthrough, three-size stills, store frames); Pages run `50678306531` success.
- [x] Add Xcode 27 / iOS 27 SDK archive-and-upload workflow (followdeck-ios pattern).
  - `lm203688/followdeck-ios/.github/workflows/stillhere-ios-archive.yml`; dry run `50680188532` success; signed upload run `50680845333` success (Xcode 27 / iOS 27 SDK, Godot 4.8).
- [x] Create ASC App record (web-only): bundle `com.lixing.echoes.stillhere`, SKU `ECHOESSTILLHERE001`, name `Echoes: Still Here`.
  - App Apple ID `6849969251`; bundle resource `CS96G44A3D`; version 1.0 ID `1a498f77-7272-4736-a3be-0cace5c5e03b`.
- [x] Fill metadata, price $2.99, availability (exclude mainland China), App Privacy (Data Not Collected), age questionnaire, screenshots.
  - VLOC `1d3e780d-50cb-483b-b3dd-d0fa7b0610f8`; appInfo `6965a736-d1d3-499d-8893-ef830efebf70`; appInfo localization `fca2c1b8-7f38-412b-aa69-304d3972405e`; review detail `7ece6219-b915-48f5-97e7-1666a7055e93`.
  - Price point `eyJzIjoiNjg0OTk2OTI1MSIsInQiOiJVU0EiLCJwIjoiMTAwMzYifQ` → readback US$2.99; primary category `GAMES`; age questionnaire all None/false.
  - Privacy published in ASC web ("Data Not Collected"); availability 175 territories total, 174 available, mainland China `CHN` off.
  - Screenshot sets: iPhone `b24da235-0d18-4463-8c10-f75b88383ab9` (6 × `APP_IPHONE_67`), iPad `be4f864d-24f8-4bb3-ad6d-3471314511d4` (6 × `APP_IPAD_PRO_3GEN_129`) — all 12 `COMPLETE`.
- [x] Archive/upload Build 1 and wait for processing.
  - Build ID `6985e5a8-2470-416c-998f-b3f63cf87d76`, version 1, processingState `VALID`, minOsVersion `16.0`, `usesNonExemptEncryption=false`.
- [x] Create `appStoreReviewDetail`, attach build to version 1.0, submit with `reviewSubmissions`.
  - Submission `f00c1c19-026d-4204-8799-20f6e7136627`, `submittedDate` `2026-12-20T21:21:05.618Z`; version and submission both `WAITING_FOR_REVIEW`.
- [ ] Verify `READY_FOR_SALE` and public App Store URL. (Pending Apple review; public URL after approval: `https://apps.apple.com/app/id6849969251`.)

> Notes: App record creation, App Privacy, availability, and internal testers are web-only (ASC API POST /v1/apps returns 403). Keywords must be ≤100 characters or the PATCH fails. `whatsNew` can return 409 while the version is PREPARE_FOR_SUBMISSION. Always create `appStoreReviewDetail` before adding the version to a `reviewSubmission`.