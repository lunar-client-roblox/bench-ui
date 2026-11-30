# BENCH UI v3.2 — Roblox Lua Script (Lua 5.1)

Single-file Roblox executor UI (`bench_ui.lua`) with 17 feature expansions, ~33k lines of real code, plus an obfuscated build (`bench_ui_obf.lua`, XOR + base64 loader).

## Files

| File | Lines | Description |
|------|-------|-------------|
| `bench_ui.lua` | ~32,960 | Main source. All features, UI tabs, catalogs, renderers. |
| `bench_ui_obf.lua` | generated | Obfuscated build (XOR + base64 loader). |

## Requirements

- **Lua 5.1 only**: no `continue`, no `+=`, no `goto`; at most 200 locals per function.
- Single file deliverable. Validated with `luac -p` and a mock Roblox runtime.

## Tabs

`INFO | COMBAT | RENDER | MUSIC | AURA | COSMETIC | GUI`

- **INFO**: "BENCH v3" header, notes, UNLOAD button.
- **COMBAT**: aimbot (mode, FOV, smooth, prediction, team/wall check, hitbox scale), advanced aim.
- **RENDER**: visual ratio (4:3 aspect FOV crop), ESP, target FX, sky shader, jump/walk/orbit FX, weather system (rain/snow, direction, color, intensity, wet gloss), **Rain Ultra** (90 real falling streak parts + ground splash, obeys direction/color/speed/size), world fog (Minecraft-style: color, density, start, haze), ground fog, bloom, extra weather (blizzard, sandstorm, cherry blossom, leaves), constellation, rain puddles, weather shader V2 (wet-gloss puddles + snow accumulation), Minecraft fog V2 (animated layered volumetric-style), weather shader V3 (20 reflective puddles + 14 snow patches + sparkles), Minecraft fog V3 (near-white whiteout + drives `Lighting.FogColor/FogStart/FogEnd` + 4 animated layers).
- **MUSIC**: audio/Youtube hub controls (volume, hub position).
- **AURA**: Aura RNG style (52 defs, color override, rainbow, size, spin, particles/beams/rings/glow), ICE/FIRE/LIGHTNING wings, crystal crown, void aura, angel wings/aura, GIANT AURA RNG (36 premium auras: Celestial, Equinox, Solstice, Galaxy, Nebula, Void, Supernova, Blackhole, Eternal, ...), Saturn orb V2 (video style), GIANT AURA RNG V2 (50 premium auras, 444 parts: segmented hollow ground-rune rings, mid-air rings, umbrella halo with rim/ribs/cone, vertical beams, crystal spikes, orbiting sparks, light pillar), Saturn Orb V3 (hollow multi-band rings + white core + orbiting sparks), **Sky Planet** (giant ringed planet in the sky, video 1 style, follows camera at configurable distance/height/tilt), cosmetic/sky/weather/aura preset catalogs.
- **COSMETIC**: 3D studio preview with item/body toggle, cosmetic cards by category (head/wing/hand/pet/aura), preset system (300 presets), elite presets (150).
- **GUI**: crosshair (image ID, size, rotation, spin, rainbow, color, opacity), fog on/off, misc (FPS, anti-aim detect, god mode, infinite ammo, moon phase, time scale, rainbow speed).

## Expansions 1–17

1. AURA 52 defs, weather, fog, crosshair, fire-dragon pet, dragon wings, frost halo, high/snow orbs.
2. Constellation star-map, beam wings, ground fog, bloom.
3. Energy wings, ground ring, sparkles, storm, aura pulse.
4. Enhanced star map, rain puddles, lightning flash.
5. Aurora sky (night/dawn/dusk/deep-space/storm), stars, clouds, sun/moon, shooting stars.
6. Void sky (black-hole accretion disk + lensing), galaxy sky (spiral arms, nebulae).
7. Sunset, underwater, desert, cyberpunk skies.
8. Floating orbs, cape flow, character glow.
9. Trails (5 types), hit flash, screen shake, rainbow sky.
10. Ice/fire/lightning wings, crystal crown, void aura.
11. Angel wings, angel aura.
12. Extra weather: blizzard, sandstorm, cherry blossom, leaves.
13. Cosmetic preset catalog — 300 presets + generic renderer.
14. Sky/weather/aura preset catalogs — 150 + 100 + 100 presets.
15. Elite cosmetic presets — 150 entries + renderer.
16. **GIANT AURA RNG** (36 premium auras: multi-ring/halo/ground-rune/beams/spikes/particles from attached videos), **Saturn Orb V2** (tilted glowing ring orb above head), **Weather Shader V2** (rain wet-gloss puddles + snow accumulation), **Minecraft Fog V2** (animated layered volumetric-style fog).
17. **GIANT AURA RNG V2** (50 premium auras, video-accurate **segmented hollow rings** + umbrella halo with rim/ribs/cone + rotating ground runes + vertical beams + light pillar, 444 parts), **Saturn Orb V3** (hollow swirled bands + white core + orbiting sparks, 273 parts), **Sky Planet** (giant white-core vortex/ringed planet in the sky like video 1, 435 parts), **Rain Ultra** (90 real falling streaks + ground splash, direction/color aware), **Weather Shader V3** (20 reflective wet puddles + 14 snow patches + sparkles), **Minecraft Fog V3** (near-white whiteout, 4 animated layers, drives Lighting fog each frame).

## Verify you are running v3.2 (not the old 16k file)

The old ~15k-line build has an **empty AURA tab** and its RENDER tab stops at `ORBIT FX`; that is the old file, not this one. v3.2 shows:

- Header subtitle ends with `· v3.2` and INFO says `v3.2 · 33k lines · 17 expansions`.
- Executor console prints `BENCH v3.2 self-check: AURA UI=122 | RENDER UI=206` and `Expansion 17 loaded: ...`.
- AURA tab contains `GIANT AURA RNG V2`, `SATURN ORB V3`, `SKY PLANET`; RENDER contains `RAIN ULTRA` and `MINECRAFT FOG V3`.
- On load the giant pink aura, angel wings, sky planet, rain streaks and fog are ON by default.

If the AURA tab is still empty, delete the old downloaded file and re-copy the raw `bench_ui.lua` from `master` (add `?v=3.2` to the URL to bust CDN cache).

### Fixed bugs that caused "still the same" (v3.3)

- **Obfuscated build died on line 1.** `bench_ui_obf.lua` started with `if type(game) ~= "userdata" then return end` and the XOR routine called an undefined `_bx`, so the obf file exited silently and built no UI. Both fixed; obf now builds 8 pages / 471 buttons.
- **`pcall` swallowed every expansion error.** All 17 `initExpansionN()` calls now report failures to the console (`BENCH EXPANSION ERROR in ...`), and a recovery pass rebuilds the AURA page if it ends up empty.
- **Saturn orb was floating next to the player.** It is now a true sky body: anchored ~140 studs out at ~60 studs up in camera space, with a white event-horizon disc and wide purple/pink vortex bands.
- **Mock runtime was too permissive.** `PivotTo` was a no-op and `game` was userdata, so these bugs passed tests. The mock now moves parts on `PivotTo`, and `tests/run_obf.lua` asserts the obf build creates 7+ pages and 50+ buttons.

## Validation

```bash
luac -p bench_ui.lua
luajit tests/run_strict.lua bench_ui.lua  # chunk ok, 500 frames, 468 buttons clicked, 0 errors
luajit tests/run_ui_check.lua             # 26/26 UI sections OK, 7 tabs
luajit tests/run_obf.lua                  # obfuscated build: chunk ok, frames ok
luajit tests/run_tab_sim.lua              # click all 7 tabs -> AURA 8/8, RENDER 9/9, COSMETIC 3/3 reachable
luajit tests/run_visual_objs.lua          # prove FX instances + geometry: aura 444 parts (384 blocks), orb 273, sky planet 435, 90 rain streaks, 20 puddles, 14 snow patches, 4 fog layers
```

All 17 `initExpansionN()` calls return `true` with no errors under the mock runtime.

## Showcase defaults

For immediate visual proof these are **enabled by default** on first load: giant aura RNG V2, Saturn orb V3, sky planet, rain (Rain Ultra streaks), weather shader V3 (wet gloss) and Minecraft fog V3. Toggle them off in AURA / RENDER if desired.

## Notes

- All features are visual-only and designed for Roblox executors; real rendering must be verified in-game.
- Obfuscated build regenerated from source with `obf.py` (XOR + base64).
- Lua 5.1 syntax verified: no `continue`, no compound assignment, no function exceeds 200 locals.
