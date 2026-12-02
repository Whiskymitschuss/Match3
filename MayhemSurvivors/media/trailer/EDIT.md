# Mayhem Survivors — gameplay trailer

Standalone 28-second landscape trailer. Game rules, saved player data and the released
Android build are unchanged. Only the filming process uses tighter camera composition
and hides the HUD. World simulation is updated using its normal camera, 60 Hz combat
steps and the legal automated pilot. Checkpoints originate from complete normal runs.

Authoring drafts were not accepted because their process clock was not fixed. The
verified full run uses --fixed-fps 60: seed 370013, 429.733 s / 459 kills / level 16,
1487 earned run-coins and Victory in wave 10. Only its saved states are used in the
final video. Earlier draft attempts remain marked in their JSON files for audit.
The QA pilot is not a human Android playthrough and this is not an Android FPS
benchmark. The capture script executes the real 60 Hz physics callback separately
from 24 FPS image capture; the pilot asserts the correct simulation delta.

Edit: RF Worlds sting → Sparky, wave 1 → Blaster, wave 7 → boss wave 4 →
Breaker Axel, wave 6 → Overlord, wave 10 → wave 9 pressure → animated wordmark.
Captions name the source wave; cuts are an editorial montage, not one continuous shot.
No health inflation, invulnerability, forced kills or fake attack effects.

Music: original procedural 144 BPM composition in score.py, with own studio game SFX.
No stock music, external images, imitated voices or external copyright assets.

Render: Godot 4.6.3 GL Compatibility, 1920×1080 at 24 FPS; use render.gd with Movie Maker.
Temporarily use window_width_override=1920, window_height_override=1080 and MJPEG
quality 0.65, then restore project.godot. Those temporary settings are not committed.
Run score.py after capture to mix actual shot/impact timestamps from capture_events.json.
Final MP4 uses H.264 / yuv420p, AAC stereo, fast-start. A smaller 720p copy is provided
for sharing. Verify the final media with ffprobe, full decoder checks, frame inspection
and audio loudness/true-peak measurements. Final encode converts JPEG full-range/601 to
TV-range BT.709, H.264 yuv420p. Use loudnorm I=-15:TP=-3.5:LRA=8 before AAC,
then verify the encoded true peak. The extra headroom handles AAC overshoot.

## Portrait adaptation

`portrait.py` creates the 1080 × 1920, 24 FPS, 28-second portrait trailer. The full landscape composition is preserved inside a branded purple layout with a blurred moving background. AAC audio is copied unchanged. Output: `Downloads/MayhemSurvivors-Trailer-1080x1920.mp4`. No Android game build is changed.
