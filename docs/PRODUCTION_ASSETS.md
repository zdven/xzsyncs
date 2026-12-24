# Production asset replacement contract

Visual target: original semi-realistic Xianxia/donghua character and environment reference board 04, retaining navy/ivory, jade and gold, with board 08/09 gameplay UI. This contract is an engineering gate, not a claim of parity. No generator, including image-to-3D, guarantees matching visuals without manual review.

## Source inputs
`model_inputs/manifest.json` records exact original crop coordinates and SHA-256. For the hero and heroine, use the corresponding front, left, right and back images to guide reconstruction. Source pixels are small; high-resolution consistent turnarounds and manual sculpting may still be required. Do not feed a multi-character sheet to a single-object reconstruction model and expect a clean mesh. Keep reference images out of the game world.

## Character model export contract
- GLB 2.0, self-contained embedded resources. Feet at local Y=0, upright +Y, face toward -Z, nominal human height 1.65–1.9 m. Review actual imported scale and orientation.
- Original high-poly sculpt / image-to-3D draft, retopologize for deforming shoulders, elbows, knees, face and robe. Use actual skinning, weights and joint hierarchy. No separate baked-in duplicate limbs. Keep face, hair and costume materials visually consistent; use bone-driven secondary movement for hair and cloth where practical.
- Triangle budget <=90,000 for the player model; preferably 25k–50k on Android. Add separate LODs during authoring. Atlas base color, normal and roughness/metallic maps; check actual texture budgets and mipmaps in Godot.
- Include in-place animations named exactly `idle`, `walk`, `attack_1`, `attack_2`, `attack_3`; optional `meditate`. Set idle/walk/meditate loop modes during Godot import if necessary. Author each attack so its impact matches the game hit timing (currently 0.13 sec for basic attack, 0.20 sec for Qi). Full locomotion blend tree, weapon sockets, facial and garment rig integration still need implementation. If weapon is part of the model, ensure it is bound to the correct hand.
- Inspect front/side/back actual renders, face and textile closeups, crouch, walk and attack deformation. A file passing the validator is not sufficient proof of visual quality or runtime readiness.

## Import
From the project root:

```
python tools/import_production.py hero /path/to/hero.glb
python tools/import_production.py hero /path/to/hero.glb --apply --reviewed
python tools/validate.py
```

First command is read-only. Second replaces the same asset slot only after structural validation and manual review acknowledgement; the original is saved under `asset_backups/` (ignored by git). The corresponding hero preview and gameplay reuse the same asset slot. Repeat for other roles. Supported environment slots require UVs, normals and textures and <=160k triangles each. No credentials, paid services or cloud requests are built into these scripts.

## Acceptance test
Import in Godot 4.4.1, run the scene, confirm animation names, foot grounding, correct facing, attack timing and camera, validate touch and save compatibility. Render actual screenshots at reference-comparable angles. Run a real Android device test and collect FPS, memory and thermal behavior; choose LOD and texture settings from measurements. Reject any asset with major reference mismatch or broken deformation. No model should be called production-ready until these tests pass.
