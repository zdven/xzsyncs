# NAMXO — milestone 01 (0.1.0)

Status: implementation source with first gameplay slice, not a final release. Godot runtime and Android export are unverified.

## Delivered
- 13 actual locally generated GLB files, validated by reload with trimesh and GLB header/resource checks. Low-detail procedural proxies, not production character models.
- Godot 4.4.1 project, third-person player, joystick and keyboard, camera, village scene, collisions, a named NPC, four wolves, resource collection, simple directional melee/Qi damage and basic procedural limb movement.
- Name and three save slots; persistent generated roots, luck, talent, rarity, background, bloodline and seeds. Meditation advances day and elder age, restores health/Qi and grants cultivation. Twenty realm labels with three stages and seeded breakthrough outcome. Quest, sect admission, basic inventory and pill crafting.
- Save/load, periodic save, backup fallback and return to title. Interface adapted from boards 08/09, not pixel-identical.
- Android debug export preset and GitHub Actions workflow with import, smoke test and export; Windows preset only. Smoke test authored, not executed.

## Verification
- Reference ZIP integrity check passed. 11 original concept boards inspected; 36 crops are derived from those boards.
- Asset generator ran successfully and loaded all 13 GLBs. Static validation of GLB headers, mesh POSITION accessors and resource path existence passed. ZIP integrity checked after packaging.
- Godot, Blender and Android SDK unavailable in this runtime; external download blocked by DNS. No actual scene run, script parser, FPS, APK export, mobile device test or game screenshots. CI is unexecuted. Do not claim the build works until logs confirm it.

## Known gaps / next steps
1. Run CI first and resolve any import, GDScript or export issues. Exercise Android touch, camera, save, combat and UI on target hardware. Debug APK uses a newly generated test keystore per run; uninstall prior debug build if signatures differ (back up save first). Release signing not configured.
2. Replace visual proxies with production models matching board 04. Add female avatar, custom face/hair, skeletal rigs, animation trees, hair and cloth. Replace flat terrain with authentic terrain, layered foliage, water, villages and interiors. Current world is a bounded starter area, not a streamed open world.
3. Improve hit detection (current distance/arc test), attack motion, enemy navigation/animation, combat VFX, active meditation animation and UI. Resource depletion and enemy respawn currently reset when entering world. Add proper world-state persistence.
4. Add full fate variants, heritage, techniques, true NPC simulation, sect hierarchy, quest branches, relationships, world time/weather, tribulation, flight, professions, mounts, economy, AI backend/fallback and original audio. Most master prompt features remain unimplemented. No multiplayer or pay-to-win.
5. Add production UI with map/minimap, character creation and all other screens, accessibility, settings and localization. Add performance budgets, LOD, streaming, tests, desktop export, release signing and actual screenshots.

Continue from these files; do not restart from scratch. Preserve working features and replace placeholders with actual validated assets.

# Milestone 02 (0.2.0)

Continued the existing project without resetting save format. Original milestone 01 notes above are retained as historical context.

## Added / changed
- Three new female avatar GLBs; 16 total GLBs. Three robe presets for both avatar types, adjustable visual height, live SubViewport preview with rotation button. Saves include appearance, migration fills missing fields for older slots. Model quality remains low-detail procedural geometry; no production skeleton rig or garment physics.
- Delayed directional strike, three-step basic combo damage, line-of-sight check, 3D slash mesh effects, wolf attack windup/stagger/knockback, dash cooldown and forward dash without movement input. These are initial systems, not final animation or physics hitboxes.
- Persistent crystal depletion and defeated wolf respawn days. Meditation refreshes eligible resources and wolves. One-time seeded altar discovery with reward or technique; technique currently recorded, not a separate usable combat move. Added player age and 10/100-year meditation choices; full aging and death simulation not implemented.
- Local schematic map with actual player coordinates and landmarks, scrollable menus, hidden HUD while menus open.
- Extended CI smoke-test source for appearance save, world timers, one-time discovery and respawn. APK version bumped to 0.2.0.

## Verification / limitations
All 16 GLBs generated and loaded by trimesh. Static resource and GLB validation passed. Godot/Blender still unavailable locally; GDScript engine parsing, runtime, graphics, Android inputs, screenshots and APK build remain unverified. CI must run before deployment. Existing world remains a bounded starter region. No new original audio, full NPC lifecycle, advanced animation rig, production donghua art or full open-world streaming yet.

## Next priority
Run CI and resolve actual runtime errors; production character mesh/rig, hair and cloth, terrain and building detail; touch QA; then NPC simulation and branching quests. Do not claim a final release.

# Milestone 03 (0.3.0)

Replaced seven avatar bodies and two buildings with more detailed procedural geometry: layered robes, folded fabric silhouette, gold piping, jade pendant, eyes, nose, lips, hair locks, elder beard and female ornaments; roof tiles, curved eaves, lattice windows and column bases. Mesh parts are batched by material. Existing player controller, saves, quests and other gameplay files are retained. No production skeletal rig, texture painting, facial animation or cloth physics yet. Visual parity with reference is not reached. Godot runtime and APK still unverified.

# Milestone 04 (0.4.0) — environment and production asset integration

Continued M03, retained gameplay scripts and save schema. This is not the final visual target.
- Generated and imported 8 new GLBs: three high-detail fluted limestone peak variants (6,264 triangles each), three low-detail far variants (1,120 each), a pine and a blossom tree (5,808 triangles each). New 512px limestone, meadow and paving texture sets (albedo, normal and roughness), embedded rock PBR textures. Scene now uses two layers of mountain silhouettes, detailed vegetation and textured village paths. Distant peaks use cheaper variants; no runtime LOD or FPS measurement yet. The starter terrain is still bounded and mostly flat; reference waterfalls, floating islands, interiors and the complete landscape are not yet implemented.
- Kept the original seeded crystal placement sequence separate from the new visual randomization to retain layout compatibility with older saves.
- Added structural gate `tools/import_production.py` for externally authored textured GLBs, with triangle budgets, UV/normals checks, rig/animation requirements for avatars, explicit manual review and original-asset backup. Added AnimationPlayer-based avatar playback for approved models; existing procedural avatar fallback remains intact. This integration is not runtime-tested, does not perform rigging or retopology, and is not a quality guarantee. Existing attacks retain original gameplay hit timing.
- Included 16 isolated source crops and a coordinate/hash manifest from canonical board 04 under docs/model_inputs. These are original reference pixels, not model outputs; some views are small.
- Validation: all 24 GLBs passed static container/resource validation and were reloaded by trimesh. All 9 texture PNGs verified, new peaks passed the structural import gate, old hero rejected. Godot/Blender/Android SDK and GPU unavailable; no APK, engine runtime, screenshots or visual parity verified. External high-quality 3D service unavailable in the connected Runway workspace; no new production character mesh was obtained. No external service required to run the current project.

Next: obtain original high-quality character meshes with matching wardrobe, retopology, rigged animation and PBR textures; review actual front/side/back renders against board 04, integrate and test using Godot; then complete environment, lighting and gameplay visuals. Do not label procedural assets as final or remove existing gameplay.

# Milestone 05 (0.5.0) — skeletal asset and scene rendering pass

- Converted seven existing avatar bodies into complete skinned GLBs with a 22-joint skeleton, inverse bind matrices, normalized weights and UV-mapped embedded textures. Added eight animation clips (idle, walk, run, jump, three attacks, meditation) per model. Hair and robe have keyed secondary-bone movement, not simulated physics. Weapon is a separate skinned mesh (elder is unarmed). Existing appearance and save data are retained.
- Avatar controller selects run/jump/meditate clips and looping locomotion, with a fallback retained for legacy unskinned models. Added animated lotus pool, distant waterfall shaders, and cool fill lighting. Water is decorative, not a swimming system.
- Actual CPU GLB preview in docs/RIG_PREVIEW.jpg, clearly labeled as a development mesh render rather than gameplay. The preview reveals simplistic facial anatomy, sleeves, boots, silhouettes and pose quality; no claim of visual parity with the reference.
- Verification: 7 x 8 x 5 = 280 sampled poses passed finite-deformation and bounds checks, plus normalized weights, joint indices, quaternion norms, animation timestamps, UVs, textures, and bind matrices. Static resource/GLB checks passed. Added CPU checks and engine animation-import assertions to CI. No Godot/Blender/Android SDK available locally, no runtime or shader compilation, no APK or device FPS tests. Existing Git direct connection fails DNS.
- Next visual priority remains professionally modeled/AI-assisted high-quality character anatomy, hair, cloth and face texture with manual inspection against reference; current procedural assets are not final. Integrate approved replacement models, verify animations and run actual Godot Android CI.

# Milestone 06 (0.6.0) — playable-world and release engineering expansion

This remains a development milestone, not final. The master prompt requires substantially more work and higher quality art.

- Added two connected terrain regions at x=-160 and +160 (nominal 480 x 160 m across three zones). Regional terrain is generated from an elevation function and collision mesh, with resources and wolves. The side regions load and unload by distance; starter village remains resident. There are still bounds and no complete immortal realm or infinite world. All old resource IDs and starting coordinates retained.
- Three interactive local NPCs (merchant, scout and healer), simple schedules, seeded seasonal prices, gift relations, aging and successor generations, capped event journal, bounty contracts, ore and sword upgrades, sect/free-cultivator branching. These are limited systems, not fully autonomous NPC/sect simulation. Added seeded physique, soul, karma, Dao affinity, potential and baseline lifespan, plus a small chance for new characters to have no spiritual roots.
- Added flight unlock, altitude control, first regional exploration reward, a three-wave dodgeable tribulation gate, and region-specific music. Flight is Qi locomotion, not a fully animated flying-sword combat system. Tribulation is an initial challenge with a visible ring, not a cinematic storm. Three original synthesized music loops and a slash sound were generated and verified as actual PCM files. Added day/night lighting and local compass, HP/Qi bars. No device performance data.
- Save schema remains version 1 with additive defaults and stable old seeds. Improved validation, preservation of a valid backup if the current file is corrupt, and temporary-file recovery. New source-only asset bootstrap regenerates all existing GLBs, texture sets and audio locally without external media/API calls. Independently rebuilt source in a clean directory and ran the same asset/rig/static checks successfully.
- Updated Godot smoke test for world streaming, migration, trade/forge, aging, exploration and tribulation gate. Smoke test is authored, not executed. The local environment still has no Godot/Blender/Android SDK and GitHub download DNS fails; no verified engine render, Android APK, mobile startup, FPS or game screenshot. Static checks are not a GDScript parser or engine test.
- Main unresolved art target: all characters remain procedural models, substantially below the donghua concept art. High-quality original models, facial rig, professional textures, cloth/hair physics, terrain art, cinematic UI/VFX and QA remain required. Remaining gameplay gaps include full narrative chapters, complete cultivation mechanics and realm progression, advanced sect diplomacy, all professions, mounts/beasts, advanced combat, quest chains, AI backend, and a complete world. Do not claim final release.

# Visual composition and Android export pass

Build #5 confirmed Godot import and NAMXO_SMOKE_OK. APK export failed on configuration; Godot 4.4.1 default target is API 34, so the workflow now explicitly installs API 34 build tools and passes debug signing variables. New CI capture runs the actual game in a graphical Xvfb session and uploads gameplay and cultivation PNGs independently of APK export. The scene now uses wider stone paving, batched stone rails, lanterns, bronze courtyard inlay, distant scenic temple peaks, closer camera and circular icon-based combat buttons. All new visual and export changes require CI verification. Distant temple peaks are scenic, not playable regions. Existing procedural character anatomy remains below the reference. No final visual approval or APK claim.
