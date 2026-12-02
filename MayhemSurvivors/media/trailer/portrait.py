"""Portrait social layout preserving every pixel of the accepted landscape footage."""
from pathlib import Path
import subprocess
repo=Path(__file__).resolve().parents[3];project=repo/'MayhemSurvivors';output=repo/'Downloads/MayhemSurvivors-Trailer-1080x1920.mp4'
font=project/'assets/ui/fonts/BarlowCondensed-Bold.ttf'
active="between(t,1.6,23.5)"
filters=("[0:v]split=2[background][footage];"
 "[background]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,gblur=sigma=30,eq=brightness=-0.10:saturation=0.65,drawbox=color=0x100921@0.64:t=fill[back];"
 "[footage]scale=1080:608,setsar=1[scene];"
 "[back][scene]overlay=0:656[placed];"
 "[1:v]scale=900:-1[logo];"
 f"[placed][logo]overlay=90:120:enable='{active}'[branded];"
 f"[branded]drawbox=x=0:y=652:w=1080:h=3:color=0xA55EEA@0.65:t=fill:enable='{active}',"
 f"drawbox=x=0:y=1266:w=1080:h=3:color=0xFFD166@0.65:t=fill:enable='{active}',"
 f"drawtext=fontfile='{font}':text='ANDROID / BETA':fontsize=46:fontcolor=0xFFD166:x=(w-text_w)/2:y=1450:enable='{active}',"
 f"drawtext=fontfile='{font}':text='RF WORLDS':fontsize=40:fontcolor=white:x=(w-text_w)/2:y=1540:enable='{active}',format=yuv420p[out]")
command=['ffmpeg','-hide_banner','-loglevel','warning','-nostats','-y','-i',str(repo/'Downloads/MayhemSurvivors-Gameplay-Trailer-1080p.mp4'),'-loop','1','-framerate','24','-i',str(project/'assets/branding/mayhem_wordmark.png'),'-filter_complex',filters,'-map','[out]','-map','0:a:0','-t','28','-c:v','libx264','-preset','fast','-crf','20','-pix_fmt','yuv420p','-color_range','tv','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:a','copy','-movflags','+faststart',str(output)]
r=subprocess.run(command,capture_output=True,text=True);(project/'tests/results/trailer-portrait-encode.log').write_text(r.stdout+r.stderr);assert r.returncode==0,r.stderr
print(output)
