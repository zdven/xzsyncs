# NAMXO by XZSYNC — 3D art reference pack

Original concept: open-world Xianxia cultivation RPG, semi-realistic 3D donghua aesthetic, Android and PC. All PNGs are concept art, not actual gameplay screenshots or production meshes. Crops are approximate panel crops; use the original boards if a divider cuts through an object. The different boards are visual alternatives, not a locked character design. Choose one canonical design before modeling.

## Production sequence
1. Lock visual direction: ivory, ink blue, jade, muted gold; avoid excessive glow. Establish a single scale in meters and consistent front/side/back sheets.
2. Build base male and female meshes, UVs, facial expressions, skeleton and modular hair/clothing. Use A-pose for rigging; separate cloth and accessories.
3. Build reusable village and sect kits: roof, walls, columns, stairs, railings, bridge, windows, doors, lanterns, furniture. Block out interiors and terrain before detailing.
4. Build weapons, pills, plants, talismans, books, storage rings, crafting stations and loot containers.
5. Build animal and monster rigs; separate wings, tails, jaws and horns as needed. Create collision proxies and LODs.
6. Animate locomotion, combat, interactions and cultivation; export GLB/glTF with named clips. Test scale, skinning, texture channels and collisions in Godot before mass export.
7. Implement world streaming, navigation, camera, combat, save system, UI and audio. Test on target Android hardware.

## Suggested asset inventory (additional production targets, not supplied meshes)
- Characters: civilian male/female, novice, inner disciple, elder, master, merchant, blacksmith, alchemist, guard, rival, wandering cultivator, antagonist; each needs front/back/side, face and material reference.
- Costume: mortal, novice, disciple, core cultivator, elder, immortal; separate hair, boots, robes, belts, ornaments, armor and cape.
- World: starter village, bamboo forest, lake, sect mountain, marketplace, snowy peaks, desert, demon valley, ancient ruins, hidden caves, floating islands, immortal realm.
- Interiors: residence, inn, shop, sect hall, library, meditation chamber, alchemy lab, forge, formation chamber, prison, treasure vault.
- Creatures: fox, crane, wolf, deer, turtle, dragon, stone guardian, demonic beast; juvenile/adult variants, friendly/hostile variants.
- Props: sword, sheath, spear, bow, fan, staff, cauldron, scroll, jade token, spirit stone, herb, pill, chest, lantern, bed, table, chair, gate, boat.
- Animation clips: idle, walk, run, sprint, jump, fall, land, dodge, dash, climb, swim, fly, mount, dismount, draw sword, attack combo, block, parry, hit, defeat, meditate, breakthrough, gather, craft, talk, bow, sit, sleep. Hair and robe secondary motion.
- VFX: five elements, sword trails, shield, healing, formations, lightning tribulation, teleport, breakthrough, fog, waterfall, wind, rain, snow, fire, dust.
- UI: title, character creation, fate reveal, HUD, map, quest log, inventory, equipment, cultivation, techniques, sect, reputation, relationships, companions, crafting, alchemy, settings, pause, save/load, dialogue, defeat.

## Game design proposal
Each new character rolls spiritual roots, physique, bloodline, luck, talent and hidden inheritance. No outcome should make progress impossible. Start as a mortal, discover cultivation, enter or reject a sect, find techniques, meditate, undertake quests, survive breakthroughs, explore secret realms and ascend. Realm progression: Mortal > Qi Refining > Foundation > Core Formation > Nascent Soul > Soul Transformation > Void > Tribulation > Immortal. NPC relationships and faction reputation change with choices. Time passes during seclusion; NPCs may advance too. Allow free exploration and non-combat activities. This is a proposed original setting, not an adaptation of a specific donghua.

## Blender / Godot handoff
Use consistent units (1 Blender unit = 1 meter), applied scale, named meshes and materials. Export glTF 2.0/GLB, PBR base color, normal, roughness and metallic textures. Use shared skeletons where possible. Suggested starting mobile budgets, subject to profiling: hero 15–35k triangles, ordinary NPC 5–15k, small creature 3–10k, ordinary texture 512–1024, hero 1024–2048. Generate lower LODs, use instancing and texture atlases, bake lighting where appropriate. Keep source .blend files, textures and exported GLB separately. No actual 3D files are included.
