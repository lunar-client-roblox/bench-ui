# BENCH UI v3 — Roblox Lua Script (Lua 5.1)

Single-file Roblox executor UI (`bench_ui.lua`) with 16 feature expansions, ~31k lines of real code, plus an obfuscated build (`bench_ui_obf.lua`, XOR + base64 loader).

## Files

| File | Lines | Description |
|------|-------|-------------|
| `bench_ui.lua` | ~31,155 | Main source. All features, UI tabs, catalogs, renderers. |
| `bench_ui_obf.lua` | generated | Obfuscated build (XOR + base64 loader). |

## Requirements

- **Lua 5.1 only**: no `continue`, no `+=`, no `goto`; at most 200 locals per function.
- Single file deliverable. Validated with `luac -p` and a mock Roblox runtime.

## Tabs

`INFO | COMBAT | RENDER | MUSIC | AURA | COSMETIC | GUI`

- **INFO**: "BENCH v3" header, notes, UNLOAD button.
- **COMBAT**: aimbot (mode, FOV, smooth, prediction, team/wall check, hitbox scale), advanced aim.
- **RENDER**: visual ratio (4:3 aspect FOV crop), ESP, target FX, sky shader, jump/walk/orbit FX, weather system (rain/snow, direction, color, intensity, wet gloss), world fog (Minecraft-style: color, density, start, haze), ground fog, bloom, extra weather (blizzard, sandstorm, cherry blossom, leaves), constellation, rain puddles, weather shader V2 (wet-gloss puddles + snow accumulation), Minecraft fog V2 (animated layered volumetric-style).
- **MUSIC**: audio/Youtube hub controls (volume, hub position).
- **AURA**: Aura RNG style (52 defs, color override, rainbow, size, spin, particles/beams/rings/glow), ICE/FIRE/LIGHTNING wings, crystal crown, void aura, angel wings/aura, GIANT AURA RNG (36 premium auras: Celestial, Equinox, Solstice, Galaxy, Nebula, Void, Supernova, Blackhole, Eternal, ...), Saturn orb V2 (video style), cosmetic/sky/weather/aura preset catalogs.
- **COSMETIC**: 3D studio preview with item/body toggle, cosmetic cards by category (head/wing/hand/pet/aura), preset system (300 presets), elite presets (150).
- **GUI**: crosshair (image ID, size, rotation, spin, rainbow, color, opacity), fog on/off, misc (FPS, anti-aim detect, god mode, infinite ammo, moon phase, time scale, rainbow speed).

## Expansions 1–16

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

## Validation

```bash
luac -p bench_ui.lua
luajit run_mock5.lua bench_ui.lua        # chunk ok, frames ok, buttons clicked
luajit run_ui_check.lua                  # 26/26 UI sections OK, 7 tabs
luajit run_obf.lua                       # obfuscated build: chunk ok, frames ok
```

All 16 `initExpansionN()` calls return `true` with no errors under the mock runtime.

## Notes

- All features are visual-only and designed for Roblox executors; real rendering must be verified in-game.
- Obfuscated build regenerated from source with `obf.py` (XOR + base64).
- Lua 5.1 syntax verified: no `continue`, no compound assignment, no function exceeds 200 locals.
