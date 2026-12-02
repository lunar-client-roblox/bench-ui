# BENCH UI v3.7 — Roblox Lua Script (Lua 5.1)

Single-file Roblox executor UI (`bench_ui.lua`) with 17 feature expansions, ~33k lines of real code, plus an obfuscated build (`bench_ui_obf.lua`, XOR + base64 loader).

## Files

| File | Lines | Description |
|------|-------|-------------|
| `bench_ui.lua` | ~33,250 | Main source. All features, UI tabs, catalogs, renderers. |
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

## Verify you are running v3.7 (not an old build)

The old ~15k-line build has an **empty AURA tab** and its RENDER tab stops at `ORBIT FX`; that is the old file, not this one. v3.7 shows:

- Header subtitle ends with `· v3.7` and INFO says `v3.7 · 33k lines · 17 expansions`.
- Executor console prints `BENCH v3.7 self-check: AURA UI=125 | RENDER UI=206` and `Expansion 17 loaded: ...`.
- AURA tab contains `GIANT AURA RNG V2`, `SATURN ORB V3`, `SKY PLANET`; RENDER contains `RAIN ULTRA` and `MINECRAFT FOG V3`.
- On load the giant pink aura, angel wings, sky planet, rain streaks and fog are ON by default.

If the AURA tab is still empty, delete the old downloaded file and re-copy the raw `bench_ui.lua` from `master` (add `?v=38` to the URL to bust CDN cache).

### v3.7 — the layout diagnostic can finally see the canvas

v3.6 proved the build was clean but its own diagnostic still printed
`canvasY=0`, which reads like an empty scroll area. With `AutomaticCanvasSize`
the computed extent lives in `AbsoluteCanvasSize` and `CanvasSize` stays 0x0,
so the line now reports both.

It also re-runs when you tap AURA. The build-time numbers are taken while the
tab is still hidden, and a hidden `ScrollingFrame` has not laid out yet, so they
could never distinguish "the tab is empty" from "nothing measured it". The
`layout[tap]` line is measured with the tab open.

Console output is the only evidence available from a phone, so a diagnostic
that lies is worse than none.

### v3.6 — the crash that only happened in the real engine

v3.5 made the chunk survive its own initialiser. It still went blank in game,
and the reason is much nastier: **the script was writing to Instance members
that do not exist.**

```lua
frame.Stroke = UDim.new(0, 1)   -- there is no Frame.Stroke
emitter._part  = torso           -- there is no ParticleEmitter._part
```

Local mocks accept anything, so every test passed. Real Roblox raises
`Stroke is not a valid member of Frame` and **kills the chunk on the spot**.
The offending line was in `createEsp`, which runs *after* the panel and tabs are
built and *before* `benchRunExpansions()`. That is precisely the reported
symptom: panel fine, tabs fine, AURA empty, no rain, no aura, nothing.

Two separate crash sites, both fatal:

| line | write | why it killed the chunk |
|---|---|---|
| `createEsp` | `line.Stroke = ...` | `Frame` has no `Stroke` |
| layout diagnostic | `firstKid.AbsoluteSize` | first child is a `UIPadding`, not a `GuiObject` |

Plus 15 more latent ones, all of the same shape: `emitter._part`,
`emitter._offset`, `emitter._torso`, `emitter._arm(s)`, `part._emitter`,
`bubblePart._emitter`. None of those members exist on a `ParticleEmitter` or a
`BasePart`; they were being used as if instances were ordinary Lua tables.

Fixes:

1. Per-line stroke objects live in a side table (`espCache[p].lineStrokes`).
2. Per-effect bookkeeping lives in `benchFxRef`, a weak-keyed table, reached
   through `fxMeta(inst)`. Instances stay untouched, as the engine requires.
3. The dead `_emitter` assignments were deleted outright — nothing read them.
4. The layout diagnostic picks the first child that is actually a `GuiObject`.

The important part is the test that catches this class of bug. `tests/run_strict.lua`
now runs `bench_ui.lua` against a mock that **rejects any read or write that
Roblox would reject**, using `tests/api_dump_props.lua` generated from Roblox's
official API dump (963 classes, inherited members resolved through the
superclass chain, read-only/`NotScriptable` flags included):

```bash
python3 tools/gen_api_props.py apidump.json > tests/api_dump_props.lua
luajit tests/run_strict.lua bench_ui.lua
```

Against the v3.5 build that test reports seven violations and exits non-zero:

```
STRICT: Frame.Stroke (no such member)      @ bench_ui.lua:4379
STRICT: ParticleEmitter._part (no such member)   @ bench_ui.lua:11644
...
RESULT: FAIL
```

Against the current build it reports `STRICT FAIL COUNT: 0` and `RESULT: CLEAN`.
`tests/_neg_control.lua` guards the guard: it asserts the checker still
catches a bad write, so a silently-disabled strict mode cannot pass.

Verify in game — the console must print exactly:

```
BENCH v3.7 self-check: AURA UI=125 | RENDER UI=206 | expansion errors=0
BENCH v3.7 layout[build]: AURA kids=125 ... visible=false
```

Then tap AURA and the console prints a second line, measured while the tab is
actually open:

```
BENCH v3.7 layout[tap]: AURA kids=125 ... visible=true
```

That second line is the useful one. If you report a problem, send both lines
plus anything starting with `BENCH EXPANSION ERROR` or `BENCH BUILD ERROR`.

If you see `v3.6` there, the old file is still cached; the URL needs `?v=38`.

### v3.5 — the initialiser that took everything down with it

Your screenshot showed the panel open on **AURA**, subtitle reading **· v3.4**,
so the right file was running — and the tab was *still* empty. There was no
rain, no aura, nothing in the world either. That combination is the clue.

The panel and the tab bar are built early. But **the AURA page contents and
every effect updater were installed inside `initCosmeticsAndMusic()`**, a
2,600-line function that builds the preview character, clones the player,
touches `WorldModel`/`ViewportFrame`, and wires the music hub. It was called as
a bare statement at the very end of the file:

```lua
initCosmeticsAndMusic()   -- if this throws, the chunk stops here
```

Roblox does not wrap a chunk in a pcall. So one throw anywhere inside that
function — an unsupported `ViewportFrame` on a mobile executor, a cloned
Humanoid, a `WorldModel` property — aborted the whole chunk *after* the panel
was drawn. Result: tabs visible, AURA blank, no effects. Exactly the screenshot.

Proof, with the failure simulated:

| build | chunk | AURA | FX parts |
|---|---|---|---|
| v3.4 | dies | `nil` | 20 (character only) |
| v3.5 | survives | 125 | 1411 |

Fixes:

1. **`benchRunExpansions()` is now its own function, called unconditionally**
   after the initialiser, so a cosmetics failure can never take the catalogue
   or the effects with it.
2. **The initialiser runs under `pcall`** and reports the phase it died in:
   `BENCH INIT ERROR at phase 'preview setup': ...`
3. **The two most engine-sensitive phases are individually guarded** — the 3D
   preview (`ViewportFrame`/`WorldModel`) and the card refresh. If the preview
   is unsupported you get cosmetics without a preview, not a dead panel.
4. **`updateCosmetics` always ticks the expansions**, so aura/weather/sky/fog
   keep animating even if the cosmetics half failed.

Verify in game — the console must print:

```
BENCH v3.5 self-check: AURA UI=125 | RENDER UI=206 | expansion errors=0
BENCH v3.5 layout: AURA kids=125 ...
```

If you instead see `BENCH INIT ERROR at phase '...'`, that line names the exact
feature the executor does not support, and everything else still works.

### v3.4 — three separate reasons a tab can look empty

The v3.3 `_G` fix was real, but it was not the only defect. Three independent
bugs each produce the same symptom: the panel opens, the tab is blank.

**1. The AURA category row could not fit five buttons.** The cosmetic category
row hard-coded `Size = UDim2.new(0.25, -3, 1, 0)` for each button. That is four
buttons across a parent; the fifth (`AURA`) was pushed past the right edge and
became unreachable. Width is now `1 / #COS_CATS`.

**2. A failed expansion emptied its tab silently.** AURA's UI is created inside
`initExpansion`, which was invoked through a bare `pcall`. Any error in those
1200 lines left the tab with zero children and no message anywhere — the exact
"the feature does not exist" symptom. Now:
- `benchPageError` prints the failure and draws a red **BUILD ERROR** banner
  directly inside the affected tab.
- If AURA somehow still ends up with fewer than 3 children, a minimal fallback
  (an enable toggle plus an explanation) is inserted, so the tab is never blank.

**3. One broken expansion broke others.** `Config.weather` and `Config.worldFog`
were created *inside* `initExpansion`. When that expansion died, `initExpansion4`
and `initExpansion17` then died on `Config.weather == nil` — one root cause,
three damaged tabs. Those defaults now live before any expansion runs.

Verify in game. The console must print:

```
BENCH v3.4 self-check: AURA UI=125 | RENDER UI=206 | expansion errors=0
BENCH v3.4 layout: AURA kids=125 pageAbs=... canvasY=... firstKidAbs=... visible=false
```

`visible=false` is expected until you open the tab. If `kids` is high but
`firstKidAbs` reports a zero height, the problem is layout, not data — and the
numbers now say which.

The header reads **BENCH v3.4** and the subtitle ends with **· v3.4**. If yours
shows `v3.3` or no version at all, an old file is cached.

### v3.36 — the empty AURA tab bug (critical)

**Symptom:** in a real Roblox client the script loaded and drew the header, but the AURA tab was empty, and there was no aura, no sky planet, no rain — "no such features at all".

**Cause:** `runExpansion(name)` looked every expansion up as `_G[name]`. In Roblox `_G` is a **shared table separate from the script's environment**, so `function initExpansion()` was never visible there. All 17 expansions reported `MISSING`, so every expansion-built feature silently disappeared. The local mock had `_G = env`, which hid the bug from every test.

**Fix:**
- `runExpansion` now receives each function directly (`runExpansion("initExpansion", initExpansion)`), so lookup happens in the correct scope.
- The studio sandbox now models `_G` as a separate shared table, like Roblox.
- `_G.BenchSelfCheck` publishes `{ aura, render, errors, version }`.
- `tests/run_studio.lua` asserts `errors == 0`, `AURA children >= 100`, `RENDER children >= 150`, and `_G ~= env`.

Verify in game — the console must print:

```
BENCH v3.3 self-check: AURA UI=125 | RENDER UI=206 | expansion errors=0
```

Any other numbers (especially `expansion errors=17` with a list of `MISSING` lines) means an old file is being executed.

### Fixed bugs that caused "still the same" (v3.3)

- **Obfuscated build died on line 1.** `bench_ui_obf.lua` started with `if type(game) ~= "userdata" then return end` and the XOR routine called an undefined `_bx`, so the obf file exited silently and built no UI. Both fixed; obf now builds 8 pages / 471 buttons.
- **`pcall` swallowed every expansion error.** All 17 `initExpansionN()` calls now report failures to the console (`BENCH EXPANSION ERROR in ...`), and a recovery pass rebuilds the AURA page if it ends up empty.
- **Saturn orb was floating next to the player.** It is now a true sky body: anchored ~140 studs out at ~60 studs up in camera space, with a white event-horizon disc and wide purple/pink vortex bands.
- **Mock runtime was too permissive.** `PivotTo` was a no-op and `game` was userdata, so these bugs passed tests. The mock now moves parts on `PivotTo`, and `tests/run_obf.lua` asserts the obf build creates 7+ pages and 50+ buttons.

## Rendered output

Both images below are produced by `studio/` from the committed `bench_ui.lua` — not artwork, not mockups. Regenerate them with the commands in the next section.

**Wide shot** — sky planet, Saturn orb, aurora, rain, aura rings (`docs/renders/wide.png`):

![wide](docs/renders/wide.png)

**Close-up** — R6 test character inside the aura, ground pool, orbiting sparks (`docs/renders/hero.png`):

![hero](docs/renders/hero.png)

## Mini 3D studio (`studio/`)

A self-contained software renderer used to **see** what `bench_ui.lua` builds outside Roblox. Pure Lua 5.1, no external dependencies, no GPU, no network: it runs `bench_ui.lua` in a Roblox-shaped sandbox, walks the resulting Instance tree, and rasterises it to a PNG.

Its purpose is proof, not decoration. Every visual change to the FX is checked by looking at a real rendered frame, so "it should look better now" is never taken on faith.

### Usage

```bash
# render bench_ui.lua's own FX (45 frames = aura fully spun up)
luajit studio/cli.lua render --script bench_ui.lua --frames 45 \
    --dist 15 --pitch 6 --yaw 24 --ty 4 --fov 62 --w 900 --h 560 --ss 2 --out hero.png

# wide sky shot (hides nothing; this is the default on-load composition)
luajit studio/cli.lua render --script bench_ui.lua --frames 45 \
    --dist 38 --pitch 14 --yaw 18 --ty 22 --fov 78 --w 1100 --h 620 --ss 2 --out wide.png

# only one FX model, everything else hidden (debugging)
luajit studio/cli.lua render --script bench_ui.lua --frames 45 --only GiantAuraRNGV2 ...

# what did the script actually create?
luajit studio/cli.lua probe --script bench_ui.lua      # ~1401 renderable parts
```

| Option | Meaning |
|---|---|
| `--script FILE` | run a Roblox-style script in the sandbox before rendering |
| `--scene FILE` | procedural scene instead of a script (`scenes/gallery.lua`) |
| `--w/--h` | output size in pixels |
| `--ss N` | supersample factor (2 = render 2x, box-downsample) |
| `--frames N`, `--t` | simulate N frames at 1/60 s first (FX need time to animate) |
| `--dist`, `--yaw`, `--pitch` | camera orbit in studs / degrees |
| `--tx/--ty/--tz` | camera target (use `--ty 22` for a sky shot) |
| `--fov` | vertical field of view |
| `--hide a,b` | hide parts whose name matches any of these (`,`) |
| `--only a,b` | inverse of `--hide`: render nothing but these |
| `--grid` / `--gridExtent` / `--gridSpacing` | draw the studio floor grid |
| `--noshadow` `--nochar` `--nohud` `--noparticles` | disable those layers |
| `--glowPool false` | disable the synthetic light pool under the character |
| `--nobloom` `--novignette` | post-processing toggles |
| `--out FILE` | destination PNG |
| `--force` | render even if the script errored |

### Architecture

```
studio/
  math3d.lua    Vector2/3, CFrame, Color3, ColorSequence, RNG
  runtime.lua   Roblox-like Instance tree, services, the script sandbox
  character.lua R6 rig (canonical Roblox sizes) + pose/hold-tool
  mesh.lua      procedural meshes + OBJ import + TriangleMesh parts
  renderer.lua  tessellation, material shading, bloom, vignette, particles
  raster.lua    near-plane clipping, perspective-correct triangles, soft discs
  png.lua       PNG writer (zlib-free, own deflate/CRC)
  cli.lua       `render` / `shot` / `probe`
```

Scripts run through `runtime.env(world)` via `setfenv`, so `Instance.new`, `Enum`, `game`, `workspace`, `CFrame`, `Vector3`, `Color3`, tweens/services all behave like Roblox. On top of that the sandbox exposes a small non-Roblox `Studio` API (`Studio.addMesh`, `Studio.mesh`, `Studio.world`) for procedural geometry.

R6 proportions follow the published Roblox R6 spec used by community rigs (Torso 2×2×1, Head 2×1×1, each limb 1×2×1), so poses, cosmetics and tool attachment land where they would in game.

### Why some things are drawn the way they are

Rendering a 3D scene made of ~1400 Roblox parts with no GPU forces explicit choices. These are all in `renderer.lua`/`raster.lua` with comments at the call site:

- **Thin wide lit parts** (`size.y <= 0.12`, both X/Z `>= 1.2`) are soft radial plates, not boxes: 4 rings × 24 segments, wobbling rim, per-vertex alpha fade to zero. A puddle or snow patch is a blob dissolved into the floor, not a coloured card lying on it.
- **Big translucent horizontal neon sheets** (aurora bands) use a 5-ring `plateTris` so they read as glow clouds instead of planks.
- **Rain streaks / light shafts / rune ticks** are drawn with `raster.line` + a small halo. Their box triangles are sub-pixel at any real distance, so the mesh path degenerated into a wireframe stamp and the rain rendered as a floating barcode.
- **Tiny neon balls** (`<= 1.2` studs) are glow sprites: at 3–5 px a faceted sphere is an axis-aligned square.
- **Huge faint balls** (`> 20` studs, alpha `< 0.35`) are billboard discs, because tessellating them showed the mesh's own seams as a wireframe.
- **Flat faint neon cylinders** (the aura's 13.8-stud ground disc) are light pools drawn by `raster.ellipse`, which raycasts the disc's own plane per pixel so the near half isn't clipped.
- **Transparent surfaces never write depth**; only `alpha >= 0.999` does. Additive blending is reserved for faint neon (`transparency > 0.6`), otherwise transparent FX stack to white.
- **The floor is unprojected per pixel** (`raster.groundPlane`): radial light pool → dark far colour → whatever backdrop is already drawn, so the horizon dissolves instead of ending in a bar. Grid lines split into 10 segments with a `(1 - d/extent)²` alpha for the same reason.

### Tests

```bash
luajit tests/run_studio.lua    # modules, PNG bytes, near-plane clip, meshes, R6,
                               # every special render path, and bench_ui.lua in the sandbox
```

`run_studio.lua` asserts pixels, not just "did not error": e.g. `flat neon disc paints a pool 9494 px`, `rain streak paints a line 60 px`. That is what catches a renderer regression that silently falls back to a wireframe.

## Validation

```bash
luac -p bench_ui.lua
luajit tests/run_all.lua                  # runs every suite below and prints one verdict

luajit tests/run_strict.lua bench_ui.lua  # API-dump mock: 0 invalid member reads/writes
luajit tests/_neg_control.lua             # negative control: the strict checker still bites
luajit tests/run_ui_check.lua             # 26/26 UI sections OK, 7 tabs
luajit tests/run_obf.lua                  # obfuscated build: chunk ok, frames ok, 8 pages / 471 buttons
luajit tests/verify_obf.lua bench_ui.lua bench_ui_obf.lua   # decoded obf payload == source, byte for byte
luajit tests/run_tab_sim.lua              # click all 7 tabs -> AURA 8/8, RENDER 9/9, COSMETIC 3/3 reachable
luajit tests/run_visual_objs.lua          # prove FX instances + geometry: aura 444 parts (384 blocks), orb 273, sky planet 435, 90 rain streaks, 20 puddles, 14 snow patches, 4 fog layers
luajit tests/run_studio.lua               # software-rendered proof: sandbox bench_ui.lua, 1411 parts, all render paths paint pixels
```

`tests/api_dump_props.lua` is generated from Roblox's official API dump and is
the authority for what a script may touch. Regenerate it when Roblox's API
moves:

```bash
python3 tools/gen_api_props.py apidump.json > tests/api_dump_props.lua
```

The strict mock checks every way a real client fails hard, all of which a
permissive mock happily accepts:

| check | message you would see in game |
|---|---|
| member exists | `Stroke is not a valid member of Frame` |
| member is writable | `Unable to assign property TextBounds` |
| value has the right type | `Unable to assign property Size. UDim2 expected, got Vector3` |
| enum item exists | `Banana is not a valid member of Enum.PartType` |
| class exists | `Partt is not a valid class` |
| service exists | `NoSuchService is not a valid Service name` |
| tween targets a real property | `TweenService:Create` rejects the key |

Enum names come from a sibling generated table:

```bash
python3 tools/gen_api_props.py enums apidump.json > tests/api_dump_enums.lua
```

Both harnesses drive the session with `tests/drive_session.lua`, which fires
the events a replay never produces: respawn (`CharacterAdded`, so `hookCharacter`
and the walk/cosmetic rebuild run), another player joining and leaving, a jump,
and a **touch drag** on all 2175 input handles — then clicks every button last,
because one control destroys the GUI. An error inside any of these handlers is
swallowed by the signal, so without firing them a broken respawn path looks
exactly like a clean run.

`tests/run_luau.luau` runs the same script on the **real Luau VM** (the
compiler Roblox uses, built from source) instead of luajit, because luajit
accepts a few constructs Luau rejects. It needs a `luau` binary on `PATH` or in
`LUAU`; `tests/run_all.lua` regenerates the source fixture and runs it
automatically when one is available:

```bash
luajit tests/run_all.lua                                  # every suite
LUAU=/path/to/luau luajit tests/run_all.lua                # ...plus the Luau pass
python3 tools/make_luau_fixture.py bench_ui.lua tests/_bench_src.lua
```

All 17 `initExpansionN()` calls return `true` with no errors under the mock runtime.

## Showcase defaults

For immediate visual proof these are **enabled by default** on first load: giant aura RNG V2, Saturn orb V3, sky planet, rain (Rain Ultra streaks), weather shader V3 (wet gloss) and Minecraft fog V3. Toggle them off in AURA / RENDER if desired.

## Notes

- All features are visual-only and designed for Roblox executors; real rendering must be verified in-game.
- Obfuscated build regenerated from source with `tools/obfuscate.py` (XOR + base64); `tests/verify_obf.lua` proves the payload decodes back to `bench_ui.lua` byte for byte.
- Lua 5.1 syntax verified: no `continue`, no compound assignment, no function exceeds 200 locals.
