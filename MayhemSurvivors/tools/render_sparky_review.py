"""Encode a controlled before/after game capture with event-timed original SFX.
Requires FFmpeg and NumPy. Captures come from tests/sparky_shot_capture.gd.
"""
from pathlib import Path
import hashlib,json,subprocess,wave
import numpy as np
R=Path(__file__).resolve().parents[1];O=R.parent/'Downloads';rate=48000;seconds=8
old=json.loads(Path('/tmp/sparky-shot-old/capture.json').read_text())
new=json.loads(Path('/tmp/sparky-shot-new/capture.json').read_text())
assert old['frames']==new['frames']==240 and old['steps']==new['steps']==480
assert old['trace']==new['trace'],'Presentation must not change the combat timeline'
assert abs(new['seconds']-8)<.001
cache={}
def decode(path):
 if path not in cache:
  data=subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-t','8','-f','f32le','-ac','1','-ar',str(rate),'-'])
  cache[path]=np.frombuffer(data,dtype='<f4').copy()
 return cache[path]
def audio(data):
 mix=np.zeros((rate*seconds,2),dtype=np.float32)
 music=decode(R/'assets/audio/combat_theme.ogg')[:len(mix)]
 mix[:len(music)]+=.10*music[:,None]
 for event in data['events']:
  path=R/'assets/audio'/(event['id']+'.wav')
  if not path.exists():continue
  clip=decode(path);start=round(float(event['time'])*rate)
  if start>=len(mix):continue
  length=min(len(clip),len(mix)-start)
  gain=.29 if event['id'] in ['coin','xp','death','fx_splat'] else .40
  mix[start:start+length]+=clip[:length,None]*gain
 peak=float(np.abs(mix).max())
 if peak>.90:mix*=.90/peak
 fade=np.minimum(1,np.arange(rate*seconds)/(.01*rate));fade*=np.minimum(1,np.arange(rate*seconds)[::-1]/(.06*rate))
 return mix*fade[:,None]
def wav(path,data):
 with wave.open(str(path),'wb') as f:f.setparams((2,2,rate,0,'NONE','not compressed'));f.writeframes((np.clip(data,-.95,.95)*32767).astype('<i2').tobytes())
a=audio(old);b=audio(new)
wav(Path('/tmp/sparky-old.wav'),a);wav(Path('/tmp/sparky-new.wav'),b)
wav(Path('/tmp/sparky-comparison.wav'),np.concatenate([a[:rate*4],b[:rate*4]]))
def ff(args):
 result=subprocess.run(['ffmpeg','-hide_banner','-loglevel','warning','-nostats','-y',*map(str,args)],capture_output=True,text=True)
 if result.returncode:raise SystemExit(result.stderr)
codec=['-c:v','libx264','-preset','fast','-crf','19','-pix_fmt','yuv420p','-color_range','tv','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:a','aac','-b:a','160k','-af','loudnorm=I=-16:TP=-3:LRA=9','-movflags','+faststart']
ff(['-framerate','30','-i','/tmp/sparky-shot-new/%04d.jpg','-i','/tmp/sparky-new.wav','-t','8',*codec,O/'Sparky-Blaster-Gameplay.mp4'])
font=R/'assets/ui/fonts/BarlowCondensed-Bold.ttf'
filters=f"[0:v]trim=duration=4,setpts=PTS-STARTPTS,crop=640:360:320:180,scale=1280:720,drawtext=fontfile='{font}':text='VORHER  |  DETAIL':x=28:y=24:fontsize=38:fontcolor=white:borderw=3:bordercolor=black[a];[1:v]trim=duration=4,setpts=PTS-STARTPTS,crop=640:360:320:180,scale=1280:720,drawtext=fontfile='{font}':text='NACHHER  |  DETAIL':x=28:y=24:fontsize=38:fontcolor=white:borderw=3:bordercolor=black[b];[a][b]concat=n=2:v=1:a=0[v]"
ff(['-framerate','30','-i','/tmp/sparky-shot-old/%04d.jpg','-framerate','30','-i','/tmp/sparky-shot-new/%04d.jpg','-i','/tmp/sparky-comparison.wav','-filter_complex',filters,'-map','[v]','-map','2:a','-t','8',*codec,O/'Sparky-Blaster-Vergleich.mp4'])
ff(['-ss','0','-i',O/'Sparky-Blaster-Gameplay.mp4','-frames:v','1',O/'Sparky-Blaster-Vorschau.jpg'])
shots=[e for e in new['events'] if e['id']=='sparky_blaster_fire']
report={'duration_seconds':8,'fps':30,'frames':240,'physics_hz':60,'physics_steps':480,'combat_traces_identical':True,'trace_sha256':hashlib.sha256(json.dumps(new['trace'],sort_keys=True).encode()).hexdigest(),'actual_shot_cues':len(shots),'first_shot_seconds':shots[0]['time'],'final_hp':new['trace'][-1]['hp'],'kills':new['trace'][-1]['kills'],'audio':'Original game cues mixed at actual requested event times; captured with Dummy audio driver','capture':'Controlled native Linux OpenGL encounter; regular camera for gameplay, 2x crop for labelled comparison; not Android device footage'}
(O/'SPARKY_BLASTER_QA.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report,indent=2))
