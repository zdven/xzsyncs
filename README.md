# NAMXO by XZSYNC
Developer concept: zaidev & reyy. Native Godot 4.4.1 3D project; milestone 05, NOT a final game or confirmed APK.

## GitHub build via Android
Extract the ZIP. Upload the contents (including hidden `.github/workflows/build.yml`) to your repository root, then open Actions > NAMXO validation and APK > Run workflow. A push to main also triggers CI. Download `NAMXO-Android-debug` only if the job succeeds. If it fails, use the `NAMXO-build-logs` artifact or action log for diagnosis. No credentials are bundled. Use a stable debug signing key for upgrades or uninstall the previous debug version after backing up data.

## Local development
Open project.godot in Godot 4.4.1 and import. Run F6/F5 on main scene (F5 recommended). WASD movement, right mouse drag camera, Shift sprint, Space jump, F interact, J attack, K Qi, Q dash, M map, Escape menu. Android uses joystick, right-screen drag and action buttons. Start by talking to Tetua Shen to the north, then head east to fight wolves and gather crystals. The northwest altar contains a one-time seeded discovery. Choose avatar, robe and height in the 3D creation menu. Crystals regenerate after 3 game days, wolves after 2. Cultivation menu allows seclusion and breakthrough. The built-in GLB proxies are real mesh geometry but not polished art.

`python tools/validate.py` validates static paths and GLB containers. Optional regeneration: `pip install -r tools/requirements.txt`, then `python tools/generate_assets.py`. Godot headless import and test are in CI. Original references are separately supplied; see docs/ASSET_INVENTORY.md and DEVELOPMENT_STATE.md. All code and generated mesh assets in this package are created for this project; no external music or third-party mesh assets included.

## Milestone 03 visual pass
Run `python tools/generate_assets.py` then `python tools/visual_upgrade.py` to regenerate the full asset set. The second pass replaces seven avatar bodies and two buildings. Committed GLBs in this ZIP already include the pass. The art remains procedural and is not production-quality donghua.

## Milestone 04
This ZIP adds textured environment geometry and a production GLB import contract; it does not achieve full donghua reference parity. See `docs/PRODUCTION_ASSETS.md`. To regenerate all procedural assets, use `pip install -r tools/requirements.txt`, then run `python tools/generate_assets.py`, `python tools/visual_upgrade.py` and `python tools/environment_upgrade.py` in that order. Do not regenerate over manually approved replacement assets. `tools/import_production.py` checks the GLB structure and preserves an original backup on apply. The `docs/model_inputs` folder is reference-only and excluded from game exports. Godot runtime and APK remain untested.

## Milestone 05
Seven skinned character GLBs, eight skeletal animation clips each, textured material UVs, hair/robe secondary bones with keyed motion, animated lotus pool and distant waterfall shaders. Existing gameplay and save schema retained. The `tools/rig_source` folder contains the previous unskinned bodies used by `python tools/rig_upgrade.py` (run after the environment pass if rebuilding). `python tools/verify_rigs.py` validates skinning math, animation keyframes and 280 sampled poses. `python tools/render_asset_preview.py` produces a CPU mesh preview, not an in-engine screenshot. These are still procedural development assets, visibly below the reference quality; real-time cloth physics and a professional character sculpt are not included. Godot import, shaders, APK and Android performance remain unverified.

## Version 0.6.0 — development build

Three connected regions, a distance-streamed side terrain system, NPC generations and schedules, economy, bounty/forge, simple flight, playable tribulation, day/night lighting, compass, expanded fate and original synthesized audio. Save data remains additive-compatible with M05. PC controls: WASD, right mouse drag, J/K attack, F interact, Q dash, B toggle flight (realm 3+), Space ascend, C descend, M map, Escape menu. Android touch buttons include flight and descent. The project is not a final release or verified APK.

### Rebuild from source only

With Python 3.12+ installed, run `python -m pip install -r tools/requirements.txt`, then `python tools/bootstrap_assets.py`. This generates procedural geometry, textures, rigs and PCM audio. It replaces existing generated assets; back up custom production assets before running. The included full ZIP already contains generated assets. Open `project.godot` with Godot 4.4.1 after asset generation. CI will rebuild if assets are missing, run import and smoke checks, then try Android export. The GitHub workflow has not yet been verified by a real runner. `docs/QA_REPORT.md` describes local validation and blockers.
