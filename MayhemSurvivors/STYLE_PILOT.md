# Starter crew / scrapyard style pilot — Beta 15

This is a focused visual direction for Sparky, Bruiser and the scrapyard, not a complete redraw of all fifteen fighters or ten arenas. It does not claim human-made artwork or guarantee how viewers will perceive it.

## Shared construction rules

Nine editable SVG sources use the same dark ink, broad flat fills, limited shadows and metal/cloth palette. `tools/create_scrapyard_style.py` reconstructs them using explicit paths and repeated construction pieces, without embedded raster imagery or third-party samples. The sources cover two armless bodies, one glove, two weapons, three basic enemies and one complete arena surface.

Portraits and gameplay share the same body resources. Exactly two existing arm sockets attach the existing arm rig and matching gloves. Blaster and hammer share their resources between equipped weapons, HUD and shop. Existing cosmetic overlays and mastery tints remain supported. Other fighters retain their existing graphics.

The scrapyard has a quiet blue-grey concrete deck, sparse seams and broad wear marks. Repeated girders, crusher housings, cable channels and conveyor parts define its perimeter. The world rectangle, camera bounds and playable space stay unchanged. These are drawn scenery, not new obstacles or hazards. The existing ambient shader remains pause-safe and optional.

Grunt, runner and tank use three distinct vector silhouettes in the scrapyard: squat green jaw unit, narrow orange runner and wide purple armoured unit. Their death drawing uses the same source as their live drawing. Their actual attack state still drives anticipation poses. Elites, bosses and other arenas retain their existing art.

Sparky and Bruiser receive restrained flat combat controls instead of the purple glossy control artwork. Input targets, joystick geometry, handedness, opacity and button actions stay unchanged. Menu navigation and progression are unchanged.

## Validation

`starter_style_test.gd` checks texture/region compatibility, rig socket count, fallback art, editable vector content, palette, unchanged control geometry and untouched simulation values. `starter_style_capture.gd` renders both fighters in selection and combat, LOW, reduced motion, moving background, wide and tablet formats. Every capture compares combat state before and after rendering. See `tests/results/v0.39.0-beta15-*` for the executed checks.

Native captures are Linux OpenGL rendering, not a physical Android or FPS benchmark. The visual direction needs feedback at normal phone size, particularly silhouettes, face detail and whether the quieter floor feels too sparse. AAB upload and tester distribution remain manual.
