"""Export the isolated, debug-only filming app with the Video Studio preset.

Requires Godot4.6.3 Android debug export template,Android SDK,JDK and configured
Godot debug keystore. Never uses or packages the private Google Play upload key.
"""
from pathlib import Path
import argparse,subprocess,re
p=argparse.ArgumentParser();p.add_argument('--godot',default='godot');args=p.parse_args()
root=Path(__file__).resolve().parents[1]
out=root/'builds/android/MayhemSurvivors-v0.36.2-integrated-video-debug.apk';out.parent.mkdir(parents=True,exist_ok=True)
r=subprocess.run([args.godot,'--headless','--path',str(root),'--export-debug','Video Studio',str(out)],capture_output=True,text=True)
log=r.stdout+r.stderr;(root/'tests/results/v0.36.2-beta12b-video-build.log').write_text(log)
if r.returncode or re.search(r'SCRIPT ERROR|\bERROR:',log) or not out.is_file():print(log);raise SystemExit(r.returncode or 1)
print(out)
