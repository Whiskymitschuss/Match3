"""Encode a native 3D encounter and mix original cues at their simulation times."""
from pathlib import Path
import json,subprocess,wave
import numpy as np
R=Path(__file__).resolve().parents[1];D=Path('/tmp/mayhem-3d-content-video');O=R.parent/'Downloads';rate=48000;seconds=8
O.mkdir(exist_ok=True)
capture=json.loads((D/'capture.json').read_text());assert capture['frames']==240 and capture['steps']==480
mix=np.zeros((rate*seconds,2),dtype=np.float32)
def decode(path):return np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-t','8','-f','f32le','-ac','1','-ar',str(rate),'-']),dtype='<f4').copy()
music=decode(R/'assets/audio/combat_theme.ogg');mix[:len(music)]+=.10*music[:,None];cache={}
for event in capture['events']:
 path=R/'assets/audio'/(event['id']+'.wav')
 if not path.exists():continue
 if path not in cache:cache[path]=decode(path)
 clip=cache[path];start=round(event['time']*rate)
 if start>=len(mix):continue
 length=min(len(clip),len(mix)-start);gain=.24 if event['id'] in ['sparky_blaster_fire','coin'] else .38
 mix[start:start+length]+=clip[:length,None]*gain
peak=float(np.abs(mix).max())
if peak>.9:mix*=.9/peak
fade=np.minimum(1,np.arange(rate*seconds)/(.01*rate));fade*=np.minimum(1,np.arange(rate*seconds)[::-1]/(.06*rate));mix*=fade[:,None]
with wave.open('/tmp/mayhem-3d-audio.wav','wb') as f:f.setparams((2,2,rate,0,'NONE','not compressed'));f.writeframes((np.clip(mix,-.95,.95)*32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg','-v','error','-y','-framerate','30','-i',str(D/'%04d.jpg'),'-i','/tmp/mayhem-3d-audio.wav','-t','8','-c:v','libx264','-preset','fast','-crf','18','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-color_range','tv','-c:a','aac','-b:a','160k','-af','loudnorm=I=-16:TP=-3:LRA=9','-movflags','+faststart',str(O/'MayhemSurvivors-3D-Beta-Gameplay.mp4')],check=True)
report={'frames':240,'physics_steps':480,'duration_seconds':8,'capture':'Native Godot Node3D/CharacterBody3D encounter on Linux OpenGL llvmpipe. Controlled final-wave fixture. Not physical Android footage.','audio':'Original game cues mixed at actual requested simulation event times; Dummy capture audio driver.','hp':capture['hp'],'kills':capture['kills']}
(O/'MAYHEM_3D_BETA_VIDEO_QA.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
