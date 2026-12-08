# Sparky / blaster presentation review

This change starts from the restored Beta 14 art. Original fighters, weapons, arenas and enemies remain byte-identical. No flat-vector replacement art is used. It is an isolated review branch, not a new Android release.

## Changes

- Sparky's primary blaster has a 180 ms mechanical recoil/recovery envelope. Its existing two grips are computed from the same recoiling weapon pose; no new arms or body sprites are introduced.
- Reduced motion removes the barrel tilt and reduces recoil travel to 2.5 world units.
- A single 50 ms flash starts at the actual barrel tip. The old additional star and speed flare are suppressed for this shot. Its short flash remains present in LOW/MEDIUM/HIGH.
- During the first 60 ms, a bounded cosmetic handoff draws friendly shots from the muzzle into their existing trajectory. Logical spawn, collision, damage, speed and lifetime remain unchanged. Identical pool values use identity-based slots; reused hostile slots lose the offset immediately.
- A short original electromechanical sound replaces only Sparky's blaster cue. Other fighters retain their original cues. The audio observer signal is used to align review-video sounds to actual requested events.

## Review videos

`Downloads/Sparky-Blaster-Gameplay.mp4` is an eight-second, 1280×720, 30 FPS view using the regular game camera. `Sparky-Blaster-Vergleich.mp4` shows the first four seconds of the old presentation followed by the same four seconds with the new presentation, cropped 2× and labelled. The sound follows the corresponding event times.

These are native Linux OpenGL captures of a controlled encounter with six normally simulated enemies and scripted movement. They are not human gameplay recordings or an Android FPS/device test. No campaign-completion claim is made. The soundtracks are mixed from game audio resources using recorded cue timestamps; the capture driver itself uses Dummy audio.

Both runs use 480 genuine fixed 60 Hz physics steps. The complete per-step traces of HP, RNG, position, enemies, logical projectiles, damage, XP and coins must compare exactly before the encoder writes the clips. This verifies that presentation does not alter this controlled encounter; it is not a general balance proof.

## Verification

The new shot suite covers actual firing, sound selection, flash uniqueness, grip movement, pause, recovery, low quality, reduced motion, 16 aim angles, equal projectile values, hostile pool reuse, RNG invariance and cleanup. Targeted integration, effects, specialization, input and resume checks plus both historical traces are recorded under `tests/results/sparky-polish-*`.

No new app bundle or public upload is produced. Review the short clips before widening the presentation change or building another app release.
