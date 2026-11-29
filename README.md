# BENCH UI v3 — Roblox Lua Script (Lua 5.1)

Single-file Roblox executor UI (`bench_ui.lua`) with 17 feature expansions, ~32.5k lines of real code, plus an obfuscated build (`bench_ui_obf.lua`, XOR + base64 loader).

## Files

| File | Lines | Description |
|------|-------|-------------|
| `bench_ui.lua` | ~32,575 | Main source. All features, UI tabs, catalogs, renderers. |
| `bench_ui_obf.lua` | generated | Obfuscated build (XOR + base64 loader). |

## Requirements

- **Lua 5.1 only**: no `continue`, no `+=`, no `goto`; at most 200 locals per function.
- Single file deliverable. Validated with `luac -p` and a mock Roblox runtime.

## Tabs

`INFO | COMBAT | RENDER | MUSIC | AURA | COSMETIC | GUI`

- **INFO**: "BENCH v3" header, notes, UNLOAD button.
- **COMBAT**: aimbot (mode, FOV, smooth, prediction, team/wall check, hitbox scale), advanced aim.
- **RENDER**: visual ratio (4:3 aspect FOV crop), ESP, target FX, sky shader, jump/walk/orbit FX, weather system (rain/snow, direction, color, intensity, wet gloss), world fog (Minecraft-style: color, density, start, haze), ground fog, bloom, extra weather (blizzard, sandstorm, cherry blossom, leaves), constellation, rain puddles, weather shader V2 (wet-gloss puddles + snow accumulation), Minecraft fog V2 (animated layered volumetric-style), weather shader V3 (20 wet-gloss puddles + 12 snow patches), Minecraft fog V3 (4 animated layers).
- **MUSIC**: audio/Youtube hub controls (volume, hub position).
- **AURA**: Aura RNG style (52 defs, color override, rainbow, size, spin, particles/beams/rings/glow), ICE/FIRE/LIGHTNING wings, crystal crown, void aura, angel wings/aura, GIANT AURA RNG (36 premium auras: Celestial, Equinox, Solstice, Galaxy, Nebula, Void, Supernova, Blackhole, Eternal, ...), Saturn orb V2 (video style), GIANT AURA RNG V2 (50 premium auras, 93 ring/rune/beam parts), Saturn Orb V3 (8 tilted ring layers), cosmetic/sky/weather/aura preset catalogs.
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
17. **GIANT AURA RNG V2** (50 premium auras, video-accurate concentric rings + umbrella halo + ground runes, 93 parts), **Saturn Orb V3** (tilted multi-layer glowing orb + orbiting sparks), **Weather Shader V3** (20 reflective wet puddles + 12 snow patches + sparkles), **Minecraft Fog V3** (4 animated volumetric-style layers + Lighting fog).

## Validation

```bash
luac -p bench_ui.lua
luajit run_mock5.lua bench_ui.lua        # chunk ok, frames ok, buttons clicked
luajit run_ui_check.lua                  # 26/26 UI sections OK, 7 tabs
luajit run_obf.lua                       # obfuscated build: chunk ok, frames ok
luajit run_tab_sim.lua                   # click all 7 tabs -> AURA 8/8, RENDER 9/9, COSMETIC 3/3 reachable
luajit run_visual_objs.lua               # prove FX instances: GiantAuraRNGV2 (93 parts), SaturnOrbV3, 20 puddles, 4 fog layers
```

All 17 `initExpansionN()` calls return `true` with no errors under the mock runtime.

## Showcase defaults

For immediate visual proof these are **enabled by default** on first load: giant aura RNG V2, Saturn orb V3, rain, weather shader V3 (wet gloss) and Minecraft fog V3. Toggle them off in AURA / RENDER if desired.

## Notes

- All features are visual-only and designed for Roblox executors; real rendering must be verified in-game.
- Obfuscated build regenerated from source with `obf.py` (XOR + base64).
- Lua 5.1 syntax verified: no `continue`, no compound assignment, no function exceeds 200 locals.
