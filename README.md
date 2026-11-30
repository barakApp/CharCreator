# Character Creator (Godot 4.5 / Android)

Build a character from a base model: shape every body part, pick colors, then (later stages) pose it and save it.

## Stages
1. **Base model + sliders + colors** (done): generic jointed humanoid, 27 shape sliders in 5 groups
   (Body, Torso, Head, Arms, Legs), 6 color slots, Reset / Random, orbit camera (drag to rotate, pinch or wheel to zoom).
2. Detailed parts and swappable pieces (face features, hair styles, clothes, accessories).
3. Posing (pick a joint and rotate it, preset poses).
4. Save / load / export.

## Code
- `scripts/character/character_data.gd` `CharacterData`: all values; emits `param_changed`, `color_changed`, `reset_done`. Slider list: `PARAMS`, colors: `COLORS`. `to_dict` / `from_dict` for saving.
- `scripts/character/character_base.gd` `CharacterBase` (abstract): joints + parts, reacts to data signals only.
  `HumanoidCharacter` builds the joint tree (pelvis > spine > chest > neck > head, shoulders/elbows/wrists, hips/knees/ankles) and maps data to sizes.
- `scripts/character/body_part.gd` `BodyPart` (abstract): `LimbPart` (capsule), `BlobPart` (ellipsoid), `CapPart` (dome, hair).
- `scripts/ui/param_row.gd` `ParamRow` (abstract): `SliderRow`, `ColorRow`; `EditorPanel` builds the tabs.
- `scripts/orbit_camera.gd` `OrbitCamera`: input-event driven.

## Tests and screenshots
- `godot --headless res://tests/runner.tscn` (TEST_FILTER=<name> to pick).
- `CC_SHOT=/path.png [CC_RANDOM=<seed>] [CC_TAB=<n>] godot --path .` saves one frame and quits.
