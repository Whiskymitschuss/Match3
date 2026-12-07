# Mayhem art restored — 2026-12-07

The active project is based on accepted Beta 14, commit 243d02e. The rejected Beta 15 vector style remains only on its separate local branch; it was not published. Runtime scripts, assets, data, project settings and export presets match Beta 14 byte for byte.

Four paired screenshots in Downloads show the original artwork and a subtle floor-only colour experiment. Both versions use the original characters, weapons and enemies in the same frozen scene. The experimental shader exists only inside tests/art_review_capture.gd, which is excluded from app exports. It has not been installed in the product renderer.

Targeted restored-project checks passed: combat visuals 28, art direction 46, tester feedback 98. Native capture compared combat state before and after each of four frames; all comparisons passed. These checks are Linux rendering and do not represent physical Android playtesting.

The next visual change should be reviewed as a single scene before any new app build or broader art changes.
