"""Encode the eight-second native combat fixture, using its actual SFX request times.
Audio is reconstructed from original game samples (Dummy capture driver).
"""
from pathlib import Path
import argparse,json,subprocess,wave
import numpy as np
p=argparse.ArgumentParser();p.add_argument('--capture-dir',type=Path,default=Path('/tmp/animated-attack-video'));p.add_argument('--output-name',default='Mayhem-Angriffe-Update.mp4');p.add_argument('--qa-name',default='ANIMATED_ATTACKS_VIDEO_QA.json');p.add_argument('--ability-count',type=int,default=1);args=p.parse_args()
R=Path(__file__).resolve().parents[1];O=R.parent/'Downloads';D=args.capture_dir;rate=48000;seconds=8
capture=json.loads((D/'capture.json').read_text());assert capture['frames']==240 and capture['steps']==480
mix=np.zeros((rate*seconds,2),dtype=np.float32)
def decode(path):
 return np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-t','8','-f','f32le','-ac','1','-ar',str(rate),'-']),dtype='<f4').copy()
music=decode(R/'assets/audio/combat_theme.ogg');mix[:len(music)]+=.10*music[:,None]
cache={}
for event in capture['events']:
 path=R/'assets/audio'/(event['id']+'.wav')
 if not path.exists():continue
 if path not in cache:cache[path]=decode(path)
 clip=cache[path];start=round(event['time']*rate)
 if start>=len(mix):continue
 length=min(len(clip),len(mix)-start);gain=.27 if event['id'] in ['coin','xp','death','fx_splat'] else .4
 mix[start:start+length]+=clip[:length,None]*gain
peak=float(np.abs(mix).max())
if peak>.9:mix*=.9/peak
fade=np.minimum(1,np.arange(rate*seconds)/(.01*rate));fade*=np.minimum(1,np.arange(rate*seconds)[::-1]/(.06*rate));mix*=fade[:,None]
with wave.open('/tmp/animated-attacks.wav','wb') as f:
 f.setparams((2,2,rate,0,'NONE','not compressed'));f.writeframes((np.clip(mix,-.95,.95)*32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg','-v','error','-y','-framerate','30','-i',str(D/'%04d.jpg'),'-i','/tmp/animated-attacks.wav','-t','8','-c:v','libx264','-preset','fast','-crf','19','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-color_range','tv','-c:a','aac','-b:a','160k','-af','loudnorm=I=-16:TP=-3:LRA=9','-movflags','+faststart',str(O/args.output_name)],check=True)
report={'frames':240,'physics_steps':480,'duration_seconds':8,'capture':'Controlled native Linux OpenGL encounter, actual physics at 60 Hz. Not Android footage.','audio':'Original game cues mixed at actual requested event times; Dummy capture audio driver.','ability_requests':sum(e['id']=='ability_impulse' for e in capture['events']),'kills':capture['trace'][-1]['kills'],'hp':capture['trace'][-1]['hp']}
assert report['ability_requests']==args.ability_count
(O/args.qa_name).write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
