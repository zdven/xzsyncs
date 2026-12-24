# NAMXO 0.6.0 QA

## Executed locally

- `python tools/validate.py`: checks resource paths and 24 GLB containers/mesh metadata. Passed.
- `python tools/verify_rigs.py`: 7 rigged character files, 22 joints, 8 animation clips each, 280 sampled CPU poses. Passed.
- `python tools/validate_release.py`: Python AST, duplicate GDScript function and bracket/empty-block checks (not full syntax), PNG decode, four WAV PCM headers/duration/signal. Passed.
- Clean-room source-only asset regeneration using `python tools/bootstrap_assets.py`: passed all three checks. The local environment is Python 3.13.5, NumPy 2.3.5, trimesh 4.11.1, Pillow 12.3.0.

## Not executed

Godot editor import, GDScript parsing and execution, rendered gameplay, Android or Windows export, APK install/startup, frame rate, touch controls, and end-to-end quest tests. Godot and Blender are not installed; GitHub release download fails DNS in the local container. No claim of visual parity with reference. The runtime smoke test has been extended but is still pending CI.

## Quality and scope

The three areas and additional gameplay systems are development implementations. Generated art is procedural and below the supplied donghua concept reference. The original prompt's complete world, characters, content, advanced gameplay and professional animation are not finished. No fabricated gameplay screenshots, APK or test pass.
