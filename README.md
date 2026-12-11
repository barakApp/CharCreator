# Character Creator (Godot 4.5 / Android)

Build a character from a base model: shape every body part, pick colors, then (later stages) pose it and save it.

## Stages
1. **Base model + sliders + colors** (done): Skinny Egg from Egg Head (`art/models/skinny_egg.glb`, rigged),
   24 shape sliders in 5 groups (Body, Torso, Head, Arms, Legs) that scale its bones, 4 color regions
   (skin, top, bottom, shoes), Reset / Random, orbit camera (drag to rotate, pinch or wheel to zoom).
2. **Swappable pieces** (done): Style tab with 8 slots. Clothing styles recolor body regions
   (top: none / tank / tee / long sleeves; bottom: none / briefs / shorts / pants; shoes: barefoot / shoes / boots).
   Props attach to the head or chest and follow the bones: hair (7 styles), facial hair (3), hats (4), glasses (3),
   extras (scarf, backpack, gold chain). New colors: hair, hat / extras.
3. **Posing** (done): Pose tab. Pick one of 18 joints from the list, with the arrows, or by tapping the body
   (a yellow dot marks it), then turn it on 3 named axes (spine: nod / turn / tilt, arms: raise / forward / twist,
   legs: forward / out / twist). Mirror left/right is on by default. 10 preset poses (Relaxed, T-pose, Wave, Cheer,
   Hands on hips, Thinker, Run, Bow, Kick, Sit). The lowest foot stays on the floor.
4. **Save, load, export** (done): Save tab. Name a character and save it on the device (shape, colors, styles
   and pose); load or delete saved ones. Export: **Picture** (1024x1024 PNG, transparent background, current camera
   angle), **3D model** (GLB of the posed character with colors and props, opens in Blender / Godot), **Character
   file** (JSON that loads back). Exports go to Downloads/CharCreator, or the app's own folder if the device refuses;
   the Save tab shows where.

## Code
- `scripts/character/character_data.gd` `CharacterData`: all values; emits `param_changed`, `color_changed`, `reset_done`. Slider list: `PARAMS`, colors: `COLORS`. `to_dict` / `from_dict` for saving.
- `scripts/character/character_base.gd` `CharacterBase` (abstract): reacts to data signals only.
- `scripts/character/rigged_character.gd` `RiggedCharacter` (abstract): loads a rigged glTF, turns it to face +Z,
  scales bones per slider (each bone's scale is kept out of its children), keeps the feet on the ground,
  and bakes body regions from bone weights into vertex colors for `shaders/region_tint.gdshader`.
- `scripts/character/skinny_egg_character.gd` `SkinnyEggCharacter`: bone regions, slider-to-bone map, arms-down stance.
- `scripts/pieces/`: `Piece` (abstract) -> `OutfitPiece` (which body regions a clothing color covers),
  `PropPiece` (shapes in anchor-box units). `PieceCatalog` lists every slot and choice; add a style there.
  `CharacterData.set_piece` emits `piece_changed`; `RiggedCharacter` bakes 8 body regions into vertex data
  and builds head/chest anchors measured from the mesh.
- `scripts/pose/pose_data.gd` `PoseData`: joint angles in user axes, presets; emits `joint_changed`, `pose_reset`.
  `CharacterBase.bind_pose` listens; `RiggedCharacter._apply_joint` turns the bone (`_joint_bones` maps joints to bones).
  `scripts/ui/pose_panel.gd` `PosePanel` is the Pose tab; `main.gd` handles tap-to-pick and the marker.
- `scripts/io/`: `CharacterStore` (named saves, `saved` / `deleted` events), `Exporter` (abstract) ->
  `PngExporter`, `GlbExporter` (CPU-skins the posed body and bakes region colors into vertex colors), `JsonExporter`.
- `scripts/ui/param_row.gd` `ParamRow` (abstract): `SliderRow`, `ColorRow`, `OptionRow`; `EditorPanel` builds the tabs.
- `scripts/orbit_camera.gd` `OrbitCamera`: input-event driven.

## Tests and screenshots
- `godot --headless res://tests/runner.tscn` (TEST_FILTER=<name> to pick).
- `CC_SHOT=/path.png [CC_RANDOM=<seed>] [CC_TAB=<n>] godot --path .` saves one frame and quits.
