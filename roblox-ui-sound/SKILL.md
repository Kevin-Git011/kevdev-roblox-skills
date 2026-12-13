---
name: roblox-ui-sound
description: The user's Roblox UI/UX + quick sound design kit (made for Mine for Eggs, Update 2, Nov 2026). Use whenever the user asks for UI, UX, HUD, menus, shop, icons, a "UI pass", a restyle, "make it look like <reference game>", or quick sound design / SFX / music / ambience in ANY Roblox game, even if he just says "do the UI" or "add sounds". Has a ready UI kit (Luau), 45 uploaded 2D icons with asset IDs, a sprite-sheet icon pipeline (Figma AI -> slice -> upload), a Roblox-licensed sound library with IDs, and the Blender low-poly mesh kit pipeline.
---

# Roblox UI/UX + quick sound design

Everything here was built and play-tested in Mine for Eggs. The user's taste, learned the hard way:

## The user's UI rules (from their feedback)
- **2D pictures, not 3D viewports** in HUD/menus (potions, fruits, coins, menu buttons). 3D only for the game's real models (eggs, pets/brainrots, tools, crates). Use `UI.picture(parent, image)`.
- **No emojis** in finished UI: replace them with real images (stats headers, upgrade nodes, section titles).
- **Money / gems**: big outlined numbers in a **sharp exaggerated italic** font (`Enum.Font.Bangers`) with a coin/gem picture in front. No dark "pill" backgrounds. Bangers is caps-only (suffixes show as "QID").
- **"+$" popups**: right above the cash number, max **2** on screen, slide in, older glides up, smooth fade. (Start the fade-out on a `task.delay`; a delayed tween on the same property cancels the fade-in.)
- **Boosts**: just the potion/fruit picture (~56px), hover = tooltip (`UI.tip`) with boost + time left, blink last 30 s, bottom-left corner. Show/hide is a **Settings toggle**, not a HUD button.
- Every potion **tier gets its own bottle shape**, never a recolour.
- Badges/timers go in a corner tag on the button, never on top of the picture.
- Long lists **scroll inside the panel** (thick gold scrollbar), nothing spills out.
- Short titles: one shop title ("Tool Shop"), not per-map names that run under buttons.
- Upgrade trees: "techy" (dark circuit board, cyan wires, glowing tile edges, holographic icons).
- Shops: like their reference: green header with jump buttons (Featured / Passes / Cash), yellow `~ Section ~` titles, two-tone picture cards with faint studs, lime price buttons with the Robux icon, `ONLY ONCE! / BEST VALUE / POPULAR` tags, real gamepass icons (`GetProductInfo(...).IconImageAssetId`). Big panel (~1240x720), stays under the top bar.
- Keep the suffixes (K M B T Qa Qi Sx Sp Oc No Dc Ud ... DTg, see `lua/Format.lua`); e-notation only past the last suffix.
- Never change prices, product/gamepass IDs, balance or button functions during a UI pass.
- Test with `user_mouse_input` + `instance_path` (coordinate clicks often miss in Studio play); `require()` from execute_luau gives a NEW module copy, so click real buttons instead.
- Run a **critic agent** (Sonnet, "plays like a 10-year-old simulator fan", reads screenshots, scores /10, top 5 problems) and iterate. the user's bar is 8.5.

## Files in this skill
| Path | What |
|---|---|
| `lua/UI.lua` | The UI kit: `UI.new/label/button/iconButton/panel/picture/tip/sunburst/gloss/studs/viewport`, screen scaling (`fitScale`, `autoScale`, `isCompact`, `isTouch`), one-modal-at-a-time panels, gamepad badges, `floatText`, `rainbow`. Navy body + Ink outline tokens in `UI.Colors`. |
| `lua/UIIcons.lua` | All uploaded icon asset IDs + `UIIcons.upgrade(emoji)` (emoji -> tech icon map). |
| `lua/HudSprites.lua` | Older right-side HUD button sprites (Store, Rebirth, Index, Rewards, Top, Upgrades, Teleport, Settings, Depths). |
| `lua/Sounds.lua` | Sound system: SoundGroups Music / SFX / Ambience, Settings volumes, random pitch (`VARY`), per-zone playlists with fades, ambience beds, faded tracks pause (mobile CPU), `shakePanel` on Error. |
| `lua/Settings.lua` | Per-device settings table + Changed event (Music/Sfx/Ambience volume, Boosts, Auras, ...). |
| `lua/Format.lua` | `short` (suffixes), `comma`, `time`, `pct`, `parse`. |
| `assets/icons/*.png` | 45 transparent 256px icons (preview: `assets/icon_preview.png`). |
| `assets/sheets/*.png` | The raw AI sprite sheets (magenta background). |
| `assets/ui/sunburst.png` | White rays texture for headers/buttons. |
| `scripts/slice_sheets.py` | Cuts 3x3 magenta sprite sheets into icons (chroma key + despill + blob ownership so tall icons keep their tips). |
| `models/build_ice_kit.py` | Blender low-poly kit script (crystal clusters, boulders, drifts, faceted peaks + snow caps, ice cliffs) -> FBX. |

Asset IDs are uploaded under the user's account, so they work in any of **their own** experiences. For a group-owned game, re-upload the PNGs.

## Icon library (asset IDs in `lua/UIIcons.lua`)
- Potions: CoinsPotion1/2, LuckPotion1/2, StrengthPotion1/2, BreakPotion1/2, HatchBoost
- Fruits: Raspberry, Orange, Lemon, Apple, GoldFruit, RainbowFruit
- Currency: Coin, Gem, Cash
- Menu: Eggs, Brainrots (banana creature), Stats, Items (backpack), Gift, Trophy, Book, Tools (pickaxe+shovel), Rebirth
- Tech/upgrade (holographic cyan): UpgPower, UpgSpeed, UpgLuck, UpgCoins, UpgGems, UpgHatch, UpgEgg, UpgWalk, UpgJump, UpgOffline, UpgRebirth, UpgCrit, UpgStorage, UpgLoot, UpgFinder, UpgNature, UpgOcean, UpgSpecial
- UI texture: sunburst `rbxassetid://88368745825835`
- Robux icon (built in): `rbxasset://textures/ui/common/robux.png`

## Making new icons (the pipeline)
1. Make or open a Figma file and call `create_session` first.
2. `generate_image` 1536x1536 with this prompt shape (it works first try):
   > Game UI icon sprite sheet: 9 separate icons arranged in a clean 3x3 grid with lots of empty space between them, every icon centered in its cell and not touching the others. Flat solid pure magenta background (#FF00FF) everywhere, no shadows on the background, no text, no labels. Style: glossy cartoon mobile-game icons like Roblox simulator gamepass art, thick dark navy outline, bright saturated colors, shiny highlights. Row 1: (1) ... (2) ... (3) ... Row 2: ... Row 3: ...
   For the tech look swap the style sentence for: "sci-fi upgrade tree icons, glowing neon cyan and electric blue line-art with bright white core highlights and a soft outer glow, slightly 3D glossy, thick dark navy outline".
3. `curl` the returned `image.url` into `<project>/sheets/<name>.png`, add the 9 names to `NAMES` in a copy of `scripts/slice_sheets.py` (it reads `sheets/`, writes `icons/` next to itself), run `py -3.13 slice_sheets.py`, check `icons/_preview.png`.
4. Upload: `upload_image` refuses figma.com URLs ("not trusted"). Serve the folder: `py -3.13 -m http.server 8765 --bind 127.0.0.1` (run_in_background), then `upload_image` with `http://localhost:8765/<file>.png`, **5-6 per call** (27 at once timed out). Stop the server after.
5. Add the IDs to the game's `UIIcons` module.

## Sound design (quick pass)
Licence rule: only Roblox-licensed audio (Creator Store by **APMOfficial / ProSoundEffects / DistrokidOfficial**) or CC0 files the user uploads himself. Find with `search_asset` (Audio, creator_store); verify the creator with `MarketplaceService:GetProductInfo(id).Creator`. Always give the user a sound list with sources at the end.

Proven IDs (all PSE/APM):
- UI: Click 9119717523 (pitch 1.15), Hover 9120300134 (pitch 1.35, region 0-0.18), Pop 9112872058, Error = Click at pitch 0.55 + shake the panel, Sparkle 9113649171 (pitch 1.6), Coin 9113849583, Cash register 9113728042, Whoosh 9120713942, Jackpot/Reward sting 1840076509, Reveal 9045808811 / RevealRare 9045119921, Drumroll 9042819052.
- Dig/break: dirt 9114083746, metal on stone 9116651688, rock crack 9119050772, heavy 9118587493, egg crack 9113959343, snow stick-in 9119317907, snow powder 9125964822, icy snow 9126274134, glass shatter 9116938119, creak (pitch 0.5 = ice groan) 9125405388.
- Ambience beds: mine rumble 9112795463, surf 9126201576, seagull 9118858259, splash 9125703162, mountain birds 9112832297, forest birds 9113444532, arctic wind 9118747853 / 9118747525, underwater 9114795437.
- Music (APM): surface 1836692809, 1838941715, 1840383905, 1843256844; caves 1837500963; mountain 9043591725; winter 9046740461, 1838091800; aurora 1841460294.
Pattern: SoundGroups Music/SFX/Ambience + Settings sliders, random pitch ±4-8% on anything repeated, music per zone with ~1.5 s crossfades, pause tracks at volume 0, rarer = bigger sound, max a few simultaneous sounds on mobile.

## Models: only the new pipeline
Style target (the user, 2026-11-19): **"high end of low poly"** = like stud-style Roblox games without the studs. Chunky,
readable silhouettes, bevelled/chamfered edges, enough segments that round things look round (8-16 sides), flat colours
per part, slight variation between copies. Not blocky part-builds, not realistic.
**Textures: avoid Roblox's built-in materials/textures** (Sand, Grass, Slate, WoodPlanks...). Use SmoothPlastic + vertex/
part colour, or your own textures; only make an exception when the theme really needs it (e.g. Glass for ice, Neon for
small glowing bits). Prefer colour variety (2-3 shades per material) over a texture.
Don't build props out of Roblox parts; you may also replace other ugly models you spot.
Big remodels: batch models into kits and plan for a manual Import 3D. Use Blender (`blender --background --python script.py`), low-poly flat-shaded, one object per MeshPart, export FBX (template: `models/build_ice_kit.py`, with a preview render). the user imports it himself with **Home > Import 3D** (the Open Cloud upload kept refusing the folder); the import is 100x too big, so scale by 0.01. Keep the kit in `ServerStorage.MeshKit` and place copies from code (raycast to the ground, `GetPartBoundsInBox` so nothing overlaps).

## Before you finish
- No overlapping UI on PC; phone/tablet check by hand (the device simulator isn't scriptable).
- Don't touch DataStores; use the game's test switch (Mine for Eggs: `workspace:SetAttribute("DevNoSave", true)`, remove after).
- Never publish or save to Roblox; the user does File > Save to Roblox.
- Update the game's notes with what you built.
